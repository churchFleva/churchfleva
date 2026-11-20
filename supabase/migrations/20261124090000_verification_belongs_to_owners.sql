-- Who decides what (docs/modules.md, "Admin tools"):
--   * A church joining a denomination, or a branch of a verified independent
--     church or ministry, is decided by that organisation's own admins. In a
--     dedicated app that is the app's own organisation.
--   * ChurchFleva decides only brand-new independent churches and ministries
--     (an organisation nobody has verified yet), and appoints the first admin
--     of an organisation that has none.
--   * The ChurchFleva team stands outside every church and organisation: a
--     system role no longer makes someone an admin of any denomination or
--     church.

-- ─── Who is who ─────────────────────────────────────────────────────────────

-- Admins of one organisation only (no platform roles).
create or replace function public.fn_is_domain_admin(p_domain uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.org_unit_roles r
      join public.org_units u on u.id = r.unit_id
     where r.user_id = public.current_person_id() and r.is_active
       and (r.expires_at is null or r.expires_at > now())
       and r.role_category_id in (1, 2) and u.domain_id = p_domain);
$$;

-- Anyone with an active ChurchFleva (system) role.
create or replace function public.fn_is_staff()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.system_role_assignments a
      join public.system_roles s on s.id = a.system_role_id and s.is_active
     where a.user_id = public.current_person_id() and a.is_active
       and (a.expires_at is null or a.expires_at > now()));
$$;

-- ChurchFleva staff who verify new organisations.
create or replace function public.fn_is_platform_verifier()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.system_role_assignments a
      join public.system_roles s on s.id = a.system_role_id and s.is_active
     where a.user_id = public.current_person_id() and a.is_active
       and (a.expires_at is null or a.expires_at > now())
       and (s.can_verify_churches or s.can_manage_churches));
$$;

-- An independent church or ministry that nobody has verified yet.
create or replace function public.fn_is_new_organisation(p_domain uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.domains d
                  where d.id = p_domain and d.kind <> 'denomination' and not d.is_verified);
$$;

-- Whether the caller may verify or decline a church of this organisation.
create or replace function public.fn_may_decide_church(p_domain uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select case when public.fn_is_new_organisation(p_domain)
              then public.fn_is_platform_verifier()
              else public.fn_is_domain_admin(p_domain) end;
$$;

-- ─── Deciding a church ──────────────────────────────────────────────────────
create or replace function public.decide_church(p_request uuid, p_approve boolean, p_reason text default null)
returns void language plpgsql security definer set search_path = public as $$
declare
  r public.church_creation_requests%rowtype;
  v_domain uuid;
  d public.domains%rowtype;
  v_top_unit uuid;
begin
  select * into r from public.church_creation_requests where id = p_request for update;
  if not found or r.status <> 'pending' then
    raise exception 'not_pending' using errcode = '22023';
  end if;
  select domain_id into v_domain from public.churches where id = r.church_id;
  if not public.fn_may_decide_church(v_domain) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;

  update public.church_creation_requests
     set status = case when p_approve then 'approved' else 'rejected' end,
         reviewed_by = public.current_person_id(), reviewed_at = now(), reason = p_reason
   where id = r.id;
  update public.churches
     set is_verified = p_approve, pending_verification = false, updated_at = now()
   where id = r.church_id;
  update public.org_units set is_active = p_approve, updated_at = now()
   where id = (select unit_id from public.churches where id = r.church_id);
  update public.memberships
     set status = case when p_approve then 'verified' else 'declined' end,
         decline_reason = case when p_approve then null else p_reason end,
         approved_at = case when p_approve then now() end, updated_at = now()
   where church_id = r.church_id and user_id = r.applicant_id;
  update public.users
     set church_membership_status = case when p_approve then 'approved' else 'rejected' end
   where id = r.applicant_id;

  select * into d from public.domains where id = v_domain;
  if d.kind <> 'denomination' and not d.is_verified and d.created_by = r.applicant_id then
    if p_approve then
      update public.domains set is_verified = true, updated_at = now() where id = v_domain;
      select u.id into v_top_unit from public.org_units u
        join public.org_levels l on l.id = u.level_id
       where u.domain_id = v_domain order by l.level_num, u.created_at limit 1;
      insert into public.org_unit_roles (user_id, unit_id, role_category_id, granted_by, notes)
      values (r.applicant_id, v_top_unit, 2, public.current_person_id(), 'Registered the organisation')
      on conflict do nothing;
    else
      update public.domains set is_active = false, updated_at = now() where id = v_domain;
    end if;
  end if;

  perform public.fn_audit(case when p_approve then 'church_verified' else 'church_rejected' end,
                          'churches', r.church_id, jsonb_build_object('reason', p_reason));
end;
$$;

-- Churches the caller may decide: their organisation's, or (ChurchFleva)
-- new organisations' first churches.
create or replace function public.pending_church_requests()
returns jsonb language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(jsonb_build_object(
           'id', r.id,
           'church_id', c.id,
           'church_name', u.name,
           'city', coalesce(c.city, ''),
           'organisation', coalesce(d.short_name, upper(d.slug)),
           'organisation_kind', d.kind,
           'new_organisation', d.kind <> 'denomination' and not d.is_verified,
           'applicant', coalesce(p.official_full_name, ''),
           'applicant_phone', coalesce(p.phone, ''),
           'is_senior_pastor', r.is_senior_pastor,
           'applicant_position', coalesce(r.applicant_position, ''),
           'pastor_name', btrim(concat_ws(' ', r.pastor_first_name, r.pastor_surname)),
           'pastor_phone', coalesce(r.pastor_phone, ''),
           'created_at', r.created_at) order by r.created_at), '[]'::jsonb)
    from public.church_creation_requests r
    join public.churches c on c.id = r.church_id
    join public.org_units u on u.id = c.unit_id
    join public.domains d on d.id = c.domain_id
    left join public.users p on p.id = r.applicant_id
   where r.status = 'pending' and public.fn_may_decide_church(c.domain_id);
$$;

-- What the signed-in person administers. staff: on the ChurchFleva team
-- (outside every church); verifies_new: verifies new organisations;
-- platform: manages modules and organisations' admins.
create or replace function public.my_admin_roles()
returns jsonb language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'staff', public.fn_is_staff(),
    'platform', public.fn_is_platform_admin(),
    'verifies_new', public.fn_is_platform_verifier(),
    'church_ids', coalesce((
      select jsonb_agg(m.church_id) from public.memberships m
       where m.user_id = public.current_person_id() and m.is_admin
         and m.status in ('unverified', 'verified')), '[]'::jsonb),
    'domains', coalesce((
      select jsonb_agg(jsonb_build_object('id', d.id, 'short_name', coalesce(d.short_name, upper(d.slug)),
                                          'kind', d.kind) order by d.name)
        from public.domains d
       where d.is_active and public.fn_is_domain_admin(d.id)), '[]'::jsonb));
$$;

-- ─── Organisations and their admins (ChurchFleva team) ──────────────────────

-- Every verified organisation and denomination: its admins and how many of
-- its churches are waiting (which only its admins can decide).
create or replace function public.organisations_overview()
returns jsonb language plpgsql stable security definer set search_path = public as $$
begin
  if not public.fn_is_platform_admin() then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  return coalesce((
    select jsonb_agg(o order by jsonb_array_length(o -> 'admins') > 0, o ->> 'short_name')
      from (
        select jsonb_build_object(
                 'id', d.id,
                 'name', d.name,
                 'short_name', coalesce(d.short_name, upper(d.slug)),
                 'kind', d.kind,
                 'admins', coalesce((
                   select jsonb_agg(distinct coalesce(nullif(btrim(p.official_full_name), ''),
                                                      btrim(concat_ws(' ', p.first_name, p.surname))))
                     from public.org_unit_roles r
                     join public.org_units u on u.id = r.unit_id
                     join public.users p on p.id = r.user_id
                    where u.domain_id = d.id and r.is_active and r.role_category_id in (1, 2)
                      and (r.expires_at is null or r.expires_at > now())), '[]'::jsonb),
                 'waiting', (
                   select count(*) from public.church_creation_requests r
                     join public.churches c on c.id = r.church_id
                    where c.domain_id = d.id and r.status = 'pending')) as o
          from public.domains d
         where d.is_active and (d.kind = 'denomination' or d.is_verified)) x), '[]'::jsonb);
end;
$$;

-- Makes someone an admin of an organisation, found by the email or phone
-- they signed in with. They must have opened the app and saved their name.
create or replace function public.appoint_organisation_admin(p_domain uuid, p_contact text)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  v_contact text := lower(btrim(coalesce(p_contact, '')));
  v_digits text := regexp_replace(coalesce(p_contact, ''), '\D', '', 'g');
  v_people uuid[];
  v_person uuid;
  v_top_unit uuid;
  v_name text;
begin
  if not public.fn_is_platform_admin() then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if not exists (select 1 from public.domains where id = p_domain and is_active) then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if v_contact = '' then
    raise exception 'contact_required' using errcode = '22023';
  end if;

  select array_agg(distinct u.id) into v_people
    from public.users u
    join auth.users au on au.id = u.auth_user_id
   where (position('@' in v_contact) > 0
          and v_contact in (lower(coalesce(u.email, '')), lower(coalesce(au.email, ''))))
      or (position('@' in v_contact) = 0 and length(v_digits) >= 9
          and right(v_digits, 9) in (
            right(regexp_replace(coalesce(u.phone, ''), '\D', '', 'g'), 9),
            right(regexp_replace(coalesce(au.phone, ''), '\D', '', 'g'), 9)));
  if v_people is null then
    raise exception 'person_not_found' using errcode = '22023';
  elsif array_length(v_people, 1) > 1 then
    raise exception 'person_ambiguous' using errcode = '22023';
  end if;
  v_person := v_people[1];

  select u.id into v_top_unit from public.org_units u
    join public.org_levels l on l.id = u.level_id
   where u.domain_id = p_domain order by l.level_num, u.created_at limit 1;
  if v_top_unit is null then
    raise exception 'organisation_not_set_up' using errcode = '22023';
  end if;
  if exists (select 1 from public.org_unit_roles r join public.org_units u on u.id = r.unit_id
              where r.user_id = v_person and u.domain_id = p_domain and r.is_active
                and r.role_category_id in (1, 2)
                and (r.expires_at is null or r.expires_at > now())) then
    raise exception 'already_admin' using errcode = '22023';
  end if;

  insert into public.org_unit_roles (user_id, unit_id, role_category_id, granted_by, notes)
  values (v_person, v_top_unit, 2, public.current_person_id(), 'Appointed by ChurchFleva')
  on conflict (user_id, unit_id, role_category_id, department_id, group_id, cell_id, zone_id)
  do update set is_active = true, expires_at = null, granted_by = excluded.granted_by,
                notes = excluded.notes, updated_at = now();

  select coalesce(nullif(btrim(official_full_name), ''), btrim(concat_ws(' ', first_name, surname)))
    into v_name from public.users where id = v_person;
  perform public.fn_audit('organisation_admin_appointed', 'domains', p_domain,
                          jsonb_build_object('person', v_person));
  return jsonb_build_object('name', v_name);
end;
$$;

-- ─── Onboarding: ChurchFleva staff are outside every church ─────────────────
-- The existing state, plus 'staff', so the app sends staff to the Admin hub
-- instead of "Find your church".
alter function public.my_onboarding_state() rename to fn_onboarding_state_base;
revoke execute on function public.fn_onboarding_state_base() from public, anon, authenticated;

create or replace function public.my_onboarding_state()
returns jsonb language sql stable security definer set search_path = public as $$
  select public.fn_onboarding_state_base()
         || jsonb_build_object('staff', public.fn_is_staff());
$$;

-- ─── Grants ─────────────────────────────────────────────────────────────────
revoke execute on function public.fn_is_staff(), public.fn_is_platform_verifier(),
  public.fn_is_new_organisation(uuid), public.fn_may_decide_church(uuid)
  from public, anon;
revoke execute on function public.organisations_overview(),
  public.appoint_organisation_admin(uuid, text), public.my_onboarding_state()
  from public, anon;
grant execute on function public.organisations_overview(),
  public.appoint_organisation_admin(uuid, text), public.my_onboarding_state()
  to authenticated;

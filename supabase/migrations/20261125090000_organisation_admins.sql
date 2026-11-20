-- An organisation manages its own admins (docs/modules.md, "Admin tools").
-- ChurchFleva appoints an organisation's first admin; after that its admins
-- add and remove each other. ChurchFleva (platform admins) can still do
-- both, for example to replace an admin appointed by mistake.
--
-- An organisation's own admins can't remove its last admin, so it is never
-- left without someone to verify its churches. ChurchFleva can, and the
-- organisation then shows "No admin yet" on the Organisations screen.

-- Whether the caller may add or remove this organisation's admins.
create or replace function public.fn_may_manage_org_admins(p_domain uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select public.fn_is_platform_admin() or public.fn_is_domain_admin(p_domain);
$$;

-- An organisation's admins, with the email or phone they sign in with.
create or replace function public.organisation_admins(p_domain uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
begin
  if not public.fn_may_manage_org_admins(p_domain) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  return coalesce((
    select jsonb_agg(a order by a ->> 'name')
      from (
        select distinct jsonb_build_object(
                 'id', p.id,
                 'name', coalesce(nullif(btrim(p.official_full_name), ''),
                                  btrim(concat_ws(' ', p.first_name, p.surname))),
                 'contact', coalesce(nullif(au.email, ''), nullif(p.email, ''),
                                     nullif(au.phone, ''), nullif(p.phone, ''), ''),
                 'is_me', p.id = public.current_person_id()) as a
          from public.org_unit_roles r
          join public.org_units u on u.id = r.unit_id
          join public.users p on p.id = r.user_id
          left join auth.users au on au.id = p.auth_user_id
         where u.domain_id = p_domain and r.is_active and r.role_category_id in (1, 2)
           and (r.expires_at is null or r.expires_at > now())) x), '[]'::jsonb);
end;
$$;

-- Stops someone being an admin of the organisation. They keep their account
-- and their church.
create or replace function public.remove_organisation_admin(p_domain uuid, p_person uuid)
returns void language plpgsql security definer set search_path = public as $$
declare
  v_admins int;
begin
  if not public.fn_may_manage_org_admins(p_domain) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;

  -- One at a time per organisation, so two admins can't remove each other
  -- at once and leave it with none.
  perform 1 from public.domains where id = p_domain for update;

  select count(distinct r.user_id) into v_admins
    from public.org_unit_roles r join public.org_units u on u.id = r.unit_id
   where u.domain_id = p_domain and r.is_active and r.role_category_id in (1, 2)
     and (r.expires_at is null or r.expires_at > now());

  if not exists (select 1 from public.org_unit_roles r join public.org_units u on u.id = r.unit_id
                  where r.user_id = p_person and u.domain_id = p_domain and r.is_active
                    and r.role_category_id in (1, 2)
                    and (r.expires_at is null or r.expires_at > now())) then
    raise exception 'not_admin' using errcode = '22023';
  end if;
  if v_admins <= 1 and not public.fn_is_platform_admin() then
    raise exception 'last_admin' using errcode = '22023';
  end if;

  update public.org_unit_roles r
     set is_active = false, updated_at = now()
    from public.org_units u
   where u.id = r.unit_id and u.domain_id = p_domain and r.user_id = p_person
     and r.is_active and r.role_category_id in (1, 2);

  perform public.fn_audit('organisation_admin_removed', 'domains', p_domain,
                          jsonb_build_object('person', p_person));
end;
$$;

-- Appointing: ChurchFleva, or now also the organisation's own admins.
-- Otherwise as in 20261124090000.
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
  if not public.fn_may_manage_org_admins(p_domain) then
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
  values (v_person, v_top_unit, 2, public.current_person_id(),
          case when public.fn_is_domain_admin(p_domain) then 'Appointed by an organisation admin'
               else 'Appointed by ChurchFleva' end)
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

revoke execute on function public.fn_may_manage_org_admins(uuid) from public, anon;
revoke execute on function public.organisation_admins(uuid),
  public.remove_organisation_admin(uuid, uuid) from public, anon;
grant execute on function public.organisation_admins(uuid),
  public.remove_organisation_admin(uuid, uuid) to authenticated;

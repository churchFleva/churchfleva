-- Organisations of every shape (docs/org-structure.md):
--   * three kinds of organisation: a denomination, an independent church
--     (one location or many branches) or a ministry;
--   * each level keeps the organisation's own name but has a fixed meaning
--     (headquarters, regional, local church, fellowship), so "Province",
--     "Region" and "Diocese" are known to be the same kind of level;
--   * each organisation's own words for things like cells and the Senior
--     Pastor ("Zone", "Jumuiya", "Bishop"), in English and Kiswahili, which
--     a church can override;
--   * registering an independent church or ministry from the app.

-- ─── Kinds of organisation ──────────────────────────────────────────────────
alter table public.domains
  add column if not exists kind text not null default 'denomination',
  add column if not exists created_by uuid references public.users (id) on delete set null;
alter table public.domains drop constraint if exists domains_kind_check;
alter table public.domains add constraint domains_kind_check
  check (kind in ('denomination', 'independent_church', 'ministry'));

-- ─── What each level means ──────────────────────────────────────────────────
alter table public.org_levels add column if not exists level_type text;
alter table public.org_levels drop constraint if exists org_levels_level_type_check;
alter table public.org_levels add constraint org_levels_level_type_check
  check (level_type in ('headquarters', 'regional', 'local_church', 'fellowship'));

-- Fills in a meaning for levels added without one, from what is already
-- marked: the local church level, the levels below it (fellowship), the top
-- level (headquarters) and the levels in between (regional).
create or replace function public.fn_apply_level_types()
returns void language sql security definer set search_path = public as $$
  update public.org_levels l
     set level_type = case
           when l.is_local_church_level then 'local_church'
           when l.level_num > coalesce(loc.level_num, 32767) then 'fellowship'
           when l.level_num = top.level_num then 'headquarters'
           else 'regional' end
    from (select domain_id, min(level_num) as level_num from public.org_levels group by domain_id) top
    left join lateral (select min(level_num) as level_num from public.org_levels x
                        where x.domain_id = top.domain_id and x.is_local_church_level) loc on true
   where l.level_type is null and top.domain_id = l.domain_id;
$$;

create or replace function public.fn_fill_level_types()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  perform public.fn_apply_level_types();
  return null;
end;
$$;
drop trigger if exists trg_org_levels_fill_type on public.org_levels;
create trigger trg_org_levels_fill_type after insert or update of is_local_church_level, level_num
  on public.org_levels for each statement execute function public.fn_fill_level_types();

-- Existing levels.
select public.fn_apply_level_types();

-- ─── Each organisation's own words ──────────────────────────────────────────
-- A row overrides the app's default word for one term. church_id null is
-- the organisation's word; a church's row overrides its organisation's.
-- sw_your is the Kiswahili "your …" form, which agrees with the noun
-- (seli yako, kikundi chako).
create table if not exists public.org_terms (
  id uuid primary key default gen_random_uuid(),
  domain_id uuid not null references public.domains (id) on delete cascade,
  church_id uuid references public.churches (id) on delete cascade,
  term text not null check (term in ('church', 'branch', 'cell', 'group', 'department',
                                     'member', 'senior_pastor', 'pastor', 'elder')),
  en_one text not null check (btrim(en_one) <> ''),
  en_many text,
  sw_one text,
  sw_many text,
  sw_your text,
  updated_at timestamptz not null default now(),
  unique nulls not distinct (domain_id, church_id, term)
);
alter table public.org_terms enable row level security;
revoke all on public.org_terms from anon, authenticated;
grant select on public.org_terms to anon, authenticated;
drop policy if exists "Anyone can read" on public.org_terms;
create policy "Anyone can read" on public.org_terms for select to anon, authenticated using (true);

-- The words for an organisation (and a church in it): its own rows, then the
-- church's, plus words taken from its level names when no row sets them:
-- the fellowship level names the cell ("Zone"), the local church level
-- names the church ("Parish", "Assembly").
create or replace function public.fn_terms(p_domain uuid, p_church uuid default null)
returns jsonb language sql stable security definer set search_path = public as $$
  with from_levels as (
    select 'cell' as term, l.label as en_one, null::text as en_many, l.label_sw as sw_one,
           null::text as sw_many, null::text as sw_your, 0 as rank
      from public.org_levels l
     where l.domain_id = p_domain and l.level_type = 'fellowship'
       and l.level_num = (select min(level_num) from public.org_levels
                           where domain_id = p_domain and level_type = 'fellowship')
    union all
    select 'church', l.label, null, l.label_sw, null, null, 0
      from public.org_levels l
     where l.domain_id = p_domain and l.level_type = 'local_church'
       and lower(l.label) not in ('church', 'local church')
  ), rows as (
    select * from from_levels
    union all
    select t.term, t.en_one, t.en_many, t.sw_one, t.sw_many, t.sw_your, 1
      from public.org_terms t where t.domain_id = p_domain and t.church_id is null
    union all
    select t.term, t.en_one, t.en_many, t.sw_one, t.sw_many, t.sw_your, 2
      from public.org_terms t where p_church is not null and t.church_id = p_church
  )
  select coalesce(jsonb_object_agg(term, jsonb_strip_nulls(jsonb_build_object(
           'en_one', en_one, 'en_many', en_many, 'sw_one', sw_one,
           'sw_many', sw_many, 'sw_your', sw_your))), '{}'::jsonb)
    from (select distinct on (term) * from rows order by term, rank desc) best;
$$;

-- ─── What the app reads ─────────────────────────────────────────────────────
create or replace function public.list_domains(p_guest_only boolean default false)
returns jsonb language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(jsonb_build_object(
    'id', d.id,
    'slug', d.slug,
    'kind', d.kind,
    'name', d.name,
    'short_name', coalesce(d.short_name, upper(d.slug)),
    'description', coalesce(d.description, ''),
    'is_verified', d.is_verified,
    'has_filter_level', fl.id is not null,
    'filter_level_label', coalesce(fl.label, 'Region'),
    'filter_level_label_sw', coalesce(fl.label_sw, fl.label, 'Mkoa'),
    'church_level_label', coalesce(cl.label, 'Church'),
    'church_level_label_sw', coalesce(cl.label_sw, cl.label, 'Kanisa'),
    'allow_guest', d.allow_guest,
    'uses_parent_church', coalesce(cfg.use_parent_church, false),
    'parent_church_label', coalesce(ps.label, 'Main church'),
    'parent_church_label_sw', coalesce(ps.label_sw, 'Kanisa mama'),
    'branch_label', coalesce(bs.label, 'Branch'),
    'branch_label_sw', coalesce(bs.label_sw, 'Tawi'),
    'terms', public.fn_terms(d.id)
  ) order by d.name), '[]'::jsonb)
  from public.domains d
  left join public.domain_church_config cfg on cfg.domain_id = d.id
  left join public.org_levels fl on fl.domain_id = d.id and fl.level_num = cfg.filter_level_num
  left join lateral (select label, label_sw from public.org_levels
                      where domain_id = d.id and is_local_church_level
                      order by level_num limit 1) cl on true
  left join lateral (select label, label_sw from public.church_statuses
                      where domain_id = d.id and not parent_required
                      order by sort_order limit 1) ps on true
  left join lateral (select label, label_sw from public.church_statuses
                      where domain_id = d.id and parent_required
                      order by sort_order limit 1) bs on true
  where d.is_active and (not p_guest_only or d.allow_guest);
$$;

-- Churches also say what kind of organisation they belong to, and (with
-- options, for the member's own church) the words it uses.
create or replace function public.fn_church_json(p_church uuid, p_with_options boolean default false)
returns jsonb language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'id', c.id,
    'domain_id', c.domain_id,
    'domain_kind', d.kind,
    'domain_short_name', coalesce(d.short_name, upper(d.slug)),
    'unit_id', fu.id,
    'unit_name', coalesce(fu.name, ''),
    'name', u.name,
    'code', coalesce(u.code, ''),
    'city', coalesce(c.city, ''),
    'address', coalesce(c.address, u.location, ''),
    'latitude', u.latitude,
    'longitude', u.longitude,
    'country_code', c.country,
    'senior_pastor', coalesce(c.senior_pastor_name, ''),
    'member_count', c.member_count,
    'service_times', to_jsonb(c.service_times),
    'parent_name', pu.name,
    'phone', c.phone,
    'is_verified', c.is_verified,
    'allow_guest', u.allow_guest and d.allow_guest,
    'photo_url', coalesce(nullif(u.cover_image ->> 'url', ''), nullif(u.logo ->> 'url', '')),
    'terms', case when p_with_options then public.fn_terms(c.domain_id, c.id) end,
    'cells', case when p_with_options then coalesce((
      select jsonb_agg(jsonb_build_object('id', x.id, 'name', x.name) order by x.name)
        from public.cells x where x.church_id = c.id and x.is_active), '[]') end,
    'groups', case when p_with_options then coalesce((
      select jsonb_agg(jsonb_build_object('id', x.id, 'name', x.name) order by x.name)
        from public.groups x where x.unit_id = c.unit_id and x.is_active), '[]') end,
    'departments', case when p_with_options then coalesce((
      select jsonb_agg(jsonb_build_object('id', x.id, 'name', x.name) order by x.name)
        from public.departments x where x.unit_id = c.unit_id and x.is_active), '[]') end
  )
  from public.churches c
  join public.org_units u on u.id = c.unit_id
  join public.domains d on d.id = c.domain_id
  left join public.domain_church_config cfg on cfg.domain_id = c.domain_id
  left join public.org_units fu
    on fu.id = public.fn_unit_at_level(u.parent_unit_id, cfg.filter_level_num)
  left join public.churches pc on pc.id = c.parent_church_id
  left join public.org_units pu on pu.id = pc.unit_id
  where c.id = p_church;
$$;

-- ─── Registering a church, an independent church or a ministry ─────────────
-- New in p:
--   organisation: {"kind": "independent_church" | "ministry",
--                  "has_branches": bool}
--     Instead of domain_id: creates the organisation with a starting set of
--     levels, then its first church. Verified by the platform team.
--   unit_id may be empty when the organisation has no level to pick (no
--   regional level); the church then sits under the headquarters.
create or replace function public.fn_create_organisation(p_name text, p_kind text, p_has_branches boolean)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  v_domain uuid;
  v_initials text;
  v_slug text;
  v_hq_level uuid;
begin
  if p_kind not in ('independent_church', 'ministry') then
    raise exception 'unknown_organisation_kind' using errcode = '22023';
  end if;
  -- "Victory Christian Centre" -> VCC
  select upper(string_agg(left(w, 1), '' order by n)) into v_initials
    from regexp_split_to_table(public.fn_norm_name(p_name), '\s+') with ordinality as t(w, n)
   where w not in ('the', 'of', 'and', 'la', 'ya', 'wa', 'na', 'kwa') and w ~ '^[a-z]';
  v_initials := left(coalesce(nullif(v_initials, ''), 'ORG'), 5);
  v_slug := lower(v_initials);
  while exists (select 1 from public.domains where slug = v_slug) loop
    v_slug := lower(v_initials) || substr(md5(gen_random_uuid()::text), 1, 3);
  end loop;

  insert into public.domains (slug, name, short_name, kind, is_verified, is_active, allow_guest, created_by)
  values (v_slug, btrim(p_name), v_initials, p_kind, false, true, true, public.current_person_id())
  returning id into v_domain;

  -- Starting levels; the organisation can rename, add or remove them later.
  if p_has_branches or p_kind = 'ministry' then
    insert into public.org_levels (domain_id, level_num, label, label_sw, is_local_church_level,
                                   is_lowest_level, level_type)
    values (v_domain, 0,
            case p_kind when 'ministry' then 'Ministry' else 'Headquarters' end,
            case p_kind when 'ministry' then 'Huduma' else 'Makao makuu' end,
            false, false, 'headquarters')
    returning id into v_hq_level;
    insert into public.org_levels (domain_id, level_num, label, label_sw, is_local_church_level,
                                   is_lowest_level, parent_level_num, level_type)
    values (v_domain, 1,
            case p_kind when 'ministry' then 'Centre' else 'Church' end,
            case p_kind when 'ministry' then 'Kituo' else 'Kanisa' end,
            true, true, 0, 'local_church');
    insert into public.org_units (domain_id, level_id, name, code, allow_guest)
    values (v_domain, v_hq_level, btrim(p_name), upper(v_slug) || '-HQ', true);
  else
    insert into public.org_levels (domain_id, level_num, label, label_sw, is_local_church_level,
                                   is_lowest_level, level_type)
    values (v_domain, 0, 'Church', 'Kanisa', true, true, 'local_church');
  end if;

  insert into public.domain_church_config (domain_id, use_church_status, use_parent_church)
  values (v_domain, p_has_branches, p_has_branches);
  if p_has_branches then
    insert into public.church_statuses (domain_id, label, label_sw, parent_required, sort_order)
    values (v_domain, 'Main church', 'Kanisa mama', false, 0),
           (v_domain, 'Branch', 'Tawi', true, 1);
  end if;
  return v_domain;
end;
$$;

create or replace function public.submit_church(p jsonb)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  v_person uuid := public.current_person_id();
  v_domain uuid := nullif(p ->> 'domain_id', '')::uuid;
  v_parent_unit uuid := nullif(p ->> 'unit_id', '')::uuid;
  v_kind text := nullif(p -> 'organisation' ->> 'kind', '');
  v_level uuid;
  v_level_num smallint;
  v_slug text;
  v_code text;
  v_unit uuid;
  v_church uuid;
  v_status uuid;
  v_parent_church uuid;
  v_name text := btrim(coalesce(p ->> 'name', ''));
  v_is_pastor boolean := coalesce((p ->> 'is_senior_pastor')::boolean, true);
  v_is_branch boolean := coalesce((p ->> 'is_branch')::boolean, false);
  v_pastor text;
begin
  if v_person is null then
    raise exception 'no_profile' using errcode = '22023';
  end if;
  if v_name = '' or (v_domain is null and v_kind is null) then
    raise exception 'name_and_domain_required' using errcode = '22023';
  end if;
  if (select count(*) from public.church_creation_requests
       where applicant_id = v_person and status = 'pending') >= 3 then
    raise exception 'too_many_requests' using errcode = '54000';
  end if;

  -- An independent church or ministry: its organisation comes first.
  if v_domain is null then
    v_domain := public.fn_create_organisation(
      v_name, v_kind, coalesce((p -> 'organisation' ->> 'has_branches')::boolean, false));
    v_is_branch := false;
  end if;

  select id, level_num into v_level, v_level_num from public.org_levels
   where domain_id = v_domain and is_local_church_level order by level_num limit 1;
  if v_level is null then
    raise exception 'domain_has_no_church_level' using errcode = '22023';
  end if;
  if v_parent_unit is not null and not exists (
       select 1 from public.org_units where id = v_parent_unit and domain_id = v_domain) then
    raise exception 'unit_not_in_domain' using errcode = '22023';
  end if;
  -- No level to pick (no regional level): sit under the headquarters.
  if v_parent_unit is null then
    select u.id into v_parent_unit from public.org_units u
      join public.org_levels l on l.id = u.level_id
     where u.domain_id = v_domain and l.level_num < v_level_num and u.is_active
     order by l.level_num desc, u.created_at limit 1;
  end if;

  select slug into v_slug from public.domains where id = v_domain;
  -- "KLPT Tegeta" -> KLPT-TEGE: skip the denomination's own name.
  v_code := upper(v_slug) || '-' || upper(left(regexp_replace(
              regexp_replace(public.fn_norm_name(v_name), '^' || lower(v_slug) || '\s+', ''),
              '[^a-z]', '', 'g') || 'XXXX', 4));
  if exists (select 1 from public.org_units where upper(code) = v_code) then
    v_code := v_code || upper(substr(md5(gen_random_uuid()::text), 1, 3));
  end if;

  insert into public.org_units (domain_id, level_id, parent_unit_id, name, code, location, latitude, longitude, allow_guest)
  values (v_domain, v_level, v_parent_unit, v_name, v_code,
          nullif(btrim(concat_ws(', ', nullif(p ->> 'address', ''), nullif(p ->> 'area', ''), nullif(p ->> 'city', ''))), ''),
          nullif(p ->> 'latitude', '')::double precision, nullif(p ->> 'longitude', '')::double precision, true)
  returning id into v_unit;

  select id into v_status from public.church_statuses
   where domain_id = v_domain and parent_required = v_is_branch
   order by sort_order limit 1;

  -- A branch of an independent church belongs to its main church.
  if v_is_branch then
    select c.id into v_parent_church from public.churches c
      join public.church_statuses s on s.id = c.church_status_id
      join public.domains d on d.id = c.domain_id
     where c.domain_id = v_domain and not s.parent_required and d.kind <> 'denomination'
     order by c.created_at limit 1;
  end if;

  v_pastor := case when v_is_pastor
                   then (select official_full_name from public.users where id = v_person)
                   else btrim(regexp_replace(concat_ws(' ', p ->> 'pastor_first_name', p ->> 'pastor_middle_name',
                                                       p ->> 'pastor_surname'), '\s+', ' ', 'g')) end;

  insert into public.churches (unit_id, domain_id, church_status_id, parent_church_id, address, city, country,
                               phone, email, area, region, service_times, senior_pastor_name, created_by,
                               is_verified, pending_verification)
  values (v_unit, v_domain, v_status, v_parent_church, nullif(p ->> 'address', ''), nullif(p ->> 'city', ''),
          coalesce(nullif(p ->> 'country_code', ''), 'TZ'), nullif(p ->> 'phone', ''), nullif(p ->> 'email', ''),
          nullif(p ->> 'area', ''), nullif(p ->> 'region', ''),
          coalesce(array(select jsonb_array_elements_text(p -> 'service_times')), '{}'),
          nullif(v_pastor, ''), v_person, false, true)
  returning id into v_church;

  insert into public.church_creation_requests (church_id, applicant_id, is_senior_pastor, applicant_position,
         pastor_first_name, pastor_middle_name, pastor_surname, pastor_phone, parent_church_name, draft)
  values (v_church, v_person, v_is_pastor, nullif(p ->> 'applicant_position', ''),
          nullif(p ->> 'pastor_first_name', ''), nullif(p ->> 'pastor_middle_name', ''),
          nullif(p ->> 'pastor_surname', ''), nullif(p ->> 'pastor_phone', ''),
          nullif(p ->> 'parent_name', ''), p);

  -- The creator is the church's first admin, pending like the church.
  delete from public.memberships
   where user_id = v_person and status in ('pending', 'unverified', 'declined');
  insert into public.memberships (user_id, church_id, domain_id, status, is_admin, role_type_id)
  values (v_person, v_church, v_domain, 'unverified', true, (select id from public.role_types where code = 'church_admin'));

  update public.users set church_id = v_church, domain_id = v_domain,
         church_membership_status = 'pending', updated_at = now()
   where id = v_person;

  perform public.fn_audit('church_submitted', 'churches', v_church,
                          jsonb_build_object('name', v_name, 'organisation_kind', v_kind));
  return v_church;
end;
$$;

-- Approving the first church of a new independent church or ministry also
-- verifies the organisation and makes its applicant the organisation's admin.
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
  if not public.fn_is_domain_admin(v_domain) then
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
      values (r.applicant_id, v_top_unit, 2, public.current_person_id(), 'Registered the organisation');
    else
      update public.domains set is_active = false, updated_at = now() where id = v_domain;
    end if;
  end if;

  perform public.fn_audit(case when p_approve then 'church_verified' else 'church_rejected' end,
                          'churches', r.church_id, jsonb_build_object('reason', p_reason));
end;
$$;

-- Grants: the new helpers are internal; fn_terms is safe to read.
revoke execute on function public.fn_fill_level_types() from public, anon, authenticated;
revoke execute on function public.fn_apply_level_types() from public, anon, authenticated;
revoke execute on function public.fn_create_organisation(text, text, boolean) from public, anon, authenticated;
revoke execute on function public.fn_church_json(uuid, boolean) from public, anon, authenticated;
revoke execute on function public.fn_terms(uuid, uuid) from public;
grant execute on function public.fn_terms(uuid, uuid) to anon, authenticated;

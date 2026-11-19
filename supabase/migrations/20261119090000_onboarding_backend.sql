-- Onboarding backend (docs/onboarding.md, "Database changes needed").
--
-- 1. A person record no longer needs a login: users.id is its own key and
--    users.auth_user_id is the (optional, unique) link to auth.users.
-- 2. Records created by a church or a guardian, guardians, family members
--    as person records, account link requests, church creation requests.
-- 3. The functions the app calls during onboarding (all security definer,
--    each checks who is calling).
-- 4. Row level security on every public table. Until now most tables had
--    none, so the public anon key could read and change them.

create extension if not exists unaccent with schema extensions;

-- ─── 1. Person records ──────────────────────────────────────────────────────

alter table public.users drop constraint if exists users_id_fkey;
alter table public.users alter column id set default gen_random_uuid();

-- Rows made by the old sign-up trigger used the login id as the record id.
update public.users u
   set auth_user_id = u.id
 where u.auth_user_id is null
   and u.is_manual_member = false
   and exists (select 1 from auth.users a where a.id = u.id);

alter table public.users
  add column if not exists record_source text not null default 'self',
  add column if not exists created_by uuid references public.users(id) on delete set null;

alter table public.users drop constraint if exists users_record_source_check;
alter table public.users add constraint users_record_source_check
  check (record_source in ('self', 'church', 'guardian'));

-- The trigger no longer creates rows: the app creates the record after the
-- record check (create_my_profile), or a login is attached to a claimed
-- record (decide_link).
create or replace function public.fn_on_auth_user_created()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  return new;
end;
$$;

-- Names are matched ignoring case, accents and extra spaces.
create or replace function public.fn_norm_name(p text)
returns text language sql immutable parallel safe set search_path = public, extensions as $$
  select btrim(regexp_replace(lower(extensions.unaccent('extensions.unaccent'::regdictionary, coalesce(p, ''))), '\s+', ' ', 'g'));
$$;

create index if not exists users_unlinked_names_idx
  on public.users (public.fn_norm_name(first_name), public.fn_norm_name(surname))
  where auth_user_id is null;

-- The signed-in person's record.
create or replace function public.current_person_id()
returns uuid language sql stable security definer set search_path = public as $$
  select id from public.users where auth_user_id = auth.uid();
$$;

create or replace function public.fn_new_public_id()
returns text language plpgsql volatile set search_path = public as $$
declare
  v text;
begin
  loop
    v := 'CF-' || upper(substr(md5(gen_random_uuid()::text), 1, 6));
    exit when not exists (select 1 from public.users where public_id = v);
  end loop;
  return v;
end;
$$;

-- A guardian (parent) and the dependant they manage.
create table if not exists public.guardians (
  guardian_id uuid not null references public.users(id) on delete cascade,
  dependant_id uuid not null references public.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (guardian_id, dependant_id),
  constraint guardians_not_self check (guardian_id <> dependant_id)
);

-- Every family member is a person record.
alter table public.family_members drop constraint if exists family_members_pkey;
alter table public.family_members
  add column if not exists id uuid not null default gen_random_uuid(),
  add column if not exists is_guardian boolean not null default false,
  add column if not exists is_head boolean not null default false;
alter table public.family_members add constraint family_members_pkey primary key (id);
alter table public.family_members alter column full_name drop not null;
alter table public.family_members drop constraint if exists family_members_relationship_type_check;
alter table public.family_members add constraint family_members_relationship_type_check
  check (relationship_type in ('head', 'spouse', 'child', 'parent', 'other',
    'father', 'mother', 'son', 'daughter', 'husband', 'wife', 'brother',
    'sister', 'guardian', 'grandparent', 'grandchild'));
alter table public.family_members add constraint family_members_user_required
  check (user_id is not null) not valid;
create unique index if not exists family_members_family_user_key
  on public.family_members (family_id, user_id);

alter table public.family_units add column if not exists description text;

-- A login asking to be attached to an existing record (Scenario 5).
create table if not exists public.account_link_requests (
  id uuid primary key default gen_random_uuid(),
  record_id uuid not null references public.users(id) on delete cascade,
  auth_user_id uuid not null references auth.users(id) on delete cascade,
  church_id uuid references public.churches(id) on delete set null,
  -- What the claimant typed on the basic profile; used if the link is
  -- rejected and they continue as a new member.
  claimant_profile jsonb not null default '{}'::jsonb,
  check_used text not null check (check_used in ('date_of_birth', 'phone_last4', 'none')),
  matched jsonb not null default '{}'::jsonb,
  status text not null default 'pending'
    check (status in ('pending', 'approved', 'rejected', 'cancelled')),
  decided_by uuid references public.users(id) on delete set null,
  decided_at timestamptz,
  reason text,
  created_at timestamptz not null default now()
);
create unique index if not exists account_link_requests_one_pending
  on public.account_link_requests (auth_user_id) where status = 'pending';

-- Searches and claim attempts, for rate limits (a match reveals that a
-- record exists).
create table if not exists public.record_match_log (
  id bigint generated always as identity primary key,
  auth_user_id uuid not null references auth.users(id) on delete cascade,
  kind text not null check (kind in ('search', 'claim')),
  record_id uuid,
  success boolean,
  created_at timestamptz not null default now()
);
create index if not exists record_match_log_user_idx
  on public.record_match_log (auth_user_id, kind, created_at desc);

-- ─── 2. Churches and domains ────────────────────────────────────────────────

alter table public.churches
  add column if not exists about text,
  add column if not exists service_times text[] not null default '{}',
  add column if not exists area text,
  add column if not exists region text,
  add column if not exists senior_pastor_name text,
  add column if not exists created_by uuid references public.users(id) on delete set null;

create unique index if not exists org_units_code_key
  on public.org_units (upper(code)) where code is not null;

alter table public.domains add column if not exists short_name text;

-- The level members filter churches by, e.g. KLPT provinces.
alter table public.domain_church_config
  add column if not exists filter_level_num smallint;

alter table public.church_statuses add column if not exists label_sw text;

-- Names a new church can start from (Church setup).
create table if not exists public.domain_setup_suggestions (
  id uuid primary key default gen_random_uuid(),
  domain_id uuid not null references public.domains(id) on delete cascade,
  kind text not null check (kind in ('department', 'group')),
  name text not null,
  name_sw text,
  sort_order smallint not null default 0
);

-- A church someone asked to create (Scenario 3).
create table if not exists public.church_creation_requests (
  id uuid primary key default gen_random_uuid(),
  church_id uuid not null references public.churches(id) on delete cascade,
  applicant_id uuid not null references public.users(id) on delete cascade,
  is_senior_pastor boolean not null,
  applicant_position text,
  pastor_first_name text,
  pastor_middle_name text,
  pastor_surname text,
  pastor_phone text,
  parent_church_name text,
  draft jsonb not null default '{}'::jsonb,
  status text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
  reviewed_by uuid references public.users(id) on delete set null,
  reviewed_at timestamptz,
  reason text,
  created_at timestamptz not null default now()
);

insert into public.privacy_fields (id, code)
select 13, 'anniversary'
where not exists (select 1 from public.privacy_fields where code = 'anniversary');

-- ─── 3. Helpers ─────────────────────────────────────────────────────────────

create or replace function public.fn_audit(p_action text, p_table text, p_id uuid, p_data jsonb default null)
returns void language sql security definer set search_path = public as $$
  insert into public.audit_logs (actor_id, action, target_table, target_id, new_data)
  values (public.current_person_id(), p_action, p_table, p_id, p_data);
$$;

-- The ancestor of [p_unit] at [p_level_num] (or the unit itself).
create or replace function public.fn_unit_at_level(p_unit uuid, p_level_num smallint)
returns uuid language sql stable set search_path = public as $$
  with recursive up as (
    select u.id, u.parent_unit_id, l.level_num, 0 as depth
      from public.org_units u join public.org_levels l on l.id = u.level_id
     where u.id = p_unit
    union all
    select u.id, u.parent_unit_id, l.level_num, up.depth + 1
      from up join public.org_units u on u.id = up.parent_unit_id
      join public.org_levels l on l.id = u.level_id
     where up.depth < 12
  )
  select id from up where level_num = p_level_num order by depth limit 1;
$$;

create or replace function public.fn_is_domain_admin(p_domain uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.org_unit_roles r
      join public.org_units u on u.id = r.unit_id
     where r.user_id = public.current_person_id() and r.is_active
       and (r.expires_at is null or r.expires_at > now())
       and r.role_category_id in (1, 2) and u.domain_id = p_domain)
  or exists (
    select 1 from public.system_role_assignments a
      join public.system_roles s on s.id = a.system_role_id
     where a.user_id = public.current_person_id() and a.is_active
       and (a.expires_at is null or a.expires_at > now())
       and (s.can_verify_churches or s.can_manage_churches));
$$;

-- Church admins (verified) of a church, domain admins and platform
-- operators who can verify churches.
create or replace function public.fn_is_church_admin(p_church uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.memberships m
     where m.church_id = p_church and m.user_id = public.current_person_id()
       and m.is_admin and m.status = 'verified')
  or public.fn_is_domain_admin((select domain_id from public.churches where id = p_church));
$$;

create or replace function public.fn_age_group_id(p_code text)
returns smallint language sql stable set search_path = public as $$
  select id from public.age_groups where code = case p_code
    when 'teen' then 'youth' when 'young-adult' then 'youth'
    when 'senior' then 'elder' else p_code end;
$$;

-- A church as the app shows it (lib/onboarding/models.dart Church).
create or replace function public.fn_church_json(p_church uuid, p_with_options boolean default false)
returns jsonb language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'id', c.id,
    'domain_id', c.domain_id,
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

-- ─── 4. Reading: domains and churches ───────────────────────────────────────

create or replace function public.list_domains(p_guest_only boolean default false)
returns jsonb language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(jsonb_build_object(
    'id', d.id,
    'slug', d.slug,
    'name', d.name,
    'short_name', coalesce(d.short_name, upper(d.slug)),
    'description', coalesce(d.description, ''),
    'filter_level_label', coalesce(fl.label, 'Region'),
    'filter_level_label_sw', coalesce(fl.label_sw, fl.label, 'Mkoa'),
    'church_level_label', coalesce(cl.label, 'Church'),
    'church_level_label_sw', coalesce(cl.label_sw, cl.label, 'Kanisa'),
    'allow_guest', d.allow_guest,
    'uses_parent_church', coalesce(cfg.use_parent_church, false),
    'parent_church_label', coalesce(ps.label, 'Main church'),
    'parent_church_label_sw', coalesce(ps.label_sw, 'Kanisa mama'),
    'branch_label', coalesce(bs.label, 'Branch'),
    'branch_label_sw', coalesce(bs.label_sw, 'Tawi')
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

create or replace function public.list_filter_units(p_domain uuid)
returns jsonb language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(jsonb_build_object('id', u.id, 'domain_id', u.domain_id, 'name', u.name)
                            order by u.name), '[]'::jsonb)
    from public.org_units u
    join public.org_levels l on l.id = u.level_id
    join public.domain_church_config cfg on cfg.domain_id = u.domain_id
   where u.domain_id = p_domain and u.is_active and l.level_num = cfg.filter_level_num;
$$;

create or replace function public.search_churches(
  p_domain uuid default null,
  p_query text default '',
  p_unit uuid default null,
  p_lat double precision default null,
  p_lng double precision default null,
  p_radius_km double precision default null,
  p_guest_only boolean default false,
  p_limit int default 60
) returns jsonb language sql stable security definer set search_path = public as $$
  with base as (
    select c.id,
           u.name,
           case when p_lat is null or p_lng is null or u.latitude is null then null
                else 6371 * 2 * asin(sqrt(
                  power(sin(radians(u.latitude - p_lat) / 2), 2) +
                  cos(radians(p_lat)) * cos(radians(u.latitude)) *
                  power(sin(radians(u.longitude - p_lng) / 2), 2))) end as km
      from public.churches c
      join public.org_units u on u.id = c.unit_id
      join public.domains d on d.id = c.domain_id
      left join public.domain_church_config cfg on cfg.domain_id = c.domain_id
     where u.is_active and d.is_active
       and (p_domain is null or c.domain_id = p_domain)
       and (not p_guest_only or (c.is_verified and u.allow_guest and d.allow_guest))
       and (coalesce(p_query, '') = ''
            or public.fn_norm_name(u.name) like '%' || public.fn_norm_name(p_query) || '%'
            or public.fn_norm_name(coalesce(c.city, '')) like '%' || public.fn_norm_name(p_query) || '%'
            or upper(coalesce(u.code, '')) = upper(btrim(p_query)))
       and (p_unit is null or public.fn_unit_at_level(u.parent_unit_id, cfg.filter_level_num) = p_unit)
  )
  select coalesce(jsonb_agg(public.fn_church_json(b.id) || jsonb_build_object('distance_km', b.km)
                            order by b.km nulls last, b.name), '[]'::jsonb)
    from (select * from base
           where p_radius_km is null or km is null or km <= p_radius_km
           order by km nulls last, name
           limit greatest(1, least(p_limit, 200))) b;
$$;

create or replace function public.get_church(p_church uuid default null, p_code text default null)
returns jsonb language sql stable security definer set search_path = public as $$
  select public.fn_church_json(c.id, true)
    from public.churches c join public.org_units u on u.id = c.unit_id
   where (p_church is not null and c.id = p_church)
      or (p_church is null and p_code is not null and upper(u.code) = upper(btrim(p_code)))
   limit 1;
$$;

create or replace function public.setup_suggestions(p_domain uuid)
returns jsonb language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'departments', coalesce((select jsonb_agg(name order by sort_order, name)
      from public.domain_setup_suggestions where domain_id = p_domain and kind = 'department'), '[]'),
    'groups', coalesce((select jsonb_agg(name order by sort_order, name)
      from public.domain_setup_suggestions where domain_id = p_domain and kind = 'group'), '[]'));
$$;

-- Families of the caller's church, for "join an existing family".
create or replace function public.church_families(p_church uuid)
returns jsonb language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(jsonb_build_object('id', f.id, 'name', f.family_name) order by f.family_name), '[]'::jsonb)
    from public.family_units f
   where f.church_id = p_church
     and exists (select 1 from public.memberships m
                  where m.church_id = p_church and m.user_id = public.current_person_id()
                    and m.status in ('unverified', 'verified'));
$$;

-- ─── 5. Where the signed-in person is in onboarding ─────────────────────────

create or replace function public.my_onboarding_state()
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_person uuid := public.current_person_id();
  v jsonb := '{}'::jsonb;
  v_part jsonb;
begin
  if auth.uid() is null then
    return null;
  end if;

  if v_person is not null then
    select jsonb_build_object('person', jsonb_build_object(
             'id', u.id,
             'public_id', u.public_id,
             'first_name', coalesce(u.first_name, ''),
             'middle_name', coalesce(u.middle_name, ''),
             'surname', coalesce(u.surname, u.last_name, ''),
             'gender', g.code,
             'date_of_birth', u.date_of_birth,
             'date_of_birth_privacy', coalesce((
               select pl.code from public.user_privacy_settings s
                 join public.privacy_fields f on f.id = s.field_id and f.code = 'date_of_birth'
                 join public.privacy_levels pl on pl.id = s.privacy_level_id
                where s.user_id = u.id), 'private'),
             'age_group', a.code,
             'avatar_url', u.avatar ->> 'url',
             'email', u.email,
             'phone', u.phone,
             'profile_complete', u.profile_complete))
      into v_part
      from public.users u
      left join public.genders g on g.id = u.gender_id
      left join public.age_groups a on a.id = u.age_group_id
     where u.id = v_person;
    v := v || coalesce(v_part, '{}'::jsonb);

    select jsonb_build_object('membership', jsonb_build_object(
             'id', m.id,
             'church_id', m.church_id,
             'status', m.status,
             'is_admin', m.is_admin,
             'decline_reason', m.decline_reason,
             'church', public.fn_church_json(m.church_id, true)))
      into v_part
      from public.memberships m
     where m.user_id = v_person and m.status in ('pending', 'unverified', 'verified', 'declined')
     order by (m.status = 'verified') desc, m.updated_at desc
     limit 1;
    v := v || coalesce(v_part, '{}'::jsonb);

    select jsonb_build_object('church_request', jsonb_build_object(
             'id', r.id,
             'church_id', r.church_id,
             'status', r.status,
             'reason', r.reason,
             'church', public.fn_church_json(r.church_id, true)))
      into v_part
      from public.church_creation_requests r
     where r.applicant_id = v_person
       -- Only while it is still their church (not after joining another).
       and (v -> 'membership' is null or (v -> 'membership' ->> 'church_id')::uuid = r.church_id)
     order by r.created_at desc
     limit 1;
    v := v || coalesce(v_part, '{}'::jsonb);
  end if;

  select jsonb_build_object('link', jsonb_build_object(
           'id', r.id,
           'record_id', r.record_id,
           'status', r.status,
           'reason', r.reason,
           'church_id', r.church_id,
           'church_name', cu.name,
           'masked_name', coalesce(u.first_name, '') || ' ' || upper(left(coalesce(u.surname, u.last_name, ''), 1)) || '.',
           'claimant_profile', r.claimant_profile))
    into v_part
    from public.account_link_requests r
    join public.users u on u.id = r.record_id
    left join public.churches c on c.id = r.church_id
    left join public.org_units cu on cu.id = c.unit_id
   where r.auth_user_id = auth.uid()
     and (r.status = 'pending'
          or (r.status = 'rejected' and v_person is null)
          or (r.status = 'approved' and r.record_id = v_person))
   order by r.created_at desc
   limit 1;
  v := v || coalesce(v_part, '{}'::jsonb);

  return v;
end;
$$;

-- ─── 6. Basic profile, record check and linking ─────────────────────────────

-- Creates (or updates) the caller's own person record from the basic
-- profile. p: first_name, middle_name, surname, gender, date_of_birth,
-- date_of_birth_privacy, age_group, avatar_url, domain_id.
create or replace function public.create_my_profile(p jsonb)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_auth auth.users%rowtype;
  v_id uuid;
  v_first text := btrim(coalesce(p ->> 'first_name', ''));
  v_middle text := btrim(coalesce(p ->> 'middle_name', ''));
  v_surname text := btrim(coalesce(p ->> 'surname', ''));
  v_official text;
  v_privacy smallint;
begin
  if v_uid is null then
    raise exception 'not_signed_in' using errcode = '28000';
  end if;
  if v_first = '' or v_surname = '' then
    raise exception 'names_required' using errcode = '22023';
  end if;
  select * into v_auth from auth.users where id = v_uid;
  v_official := btrim(regexp_replace(v_first || ' ' || v_middle || ' ' || v_surname, '\s+', ' ', 'g'));

  select id into v_id from public.users where auth_user_id = v_uid;
  if v_id is null then
    insert into public.users (auth_user_id, record_source, public_id, email, email_verified,
                              phone, phone_verified, auth_provider)
    values (v_uid, 'self', public.fn_new_public_id(), v_auth.email,
            v_auth.email_confirmed_at is not null, nullif(v_auth.phone, ''),
            v_auth.phone_confirmed_at is not null,
            coalesce(v_auth.raw_app_meta_data ->> 'provider', 'email'))
    returning id into v_id;
  end if;

  update public.users set
    first_name = v_first,
    middle_name = nullif(v_middle, ''),
    surname = v_surname,
    last_name = v_surname,
    official_full_name = v_official,
    display_name = coalesce(display_name, v_official),
    gender_id = coalesce((select id from public.genders where code = p ->> 'gender'), gender_id),
    date_of_birth = nullif(p ->> 'date_of_birth', '')::date,
    age_group_id = case when nullif(p ->> 'date_of_birth', '') is null
                        then public.fn_age_group_id(p ->> 'age_group') end,
    avatar = case when nullif(p ->> 'avatar_url', '') is null then avatar
                  else jsonb_build_object('url', p ->> 'avatar_url') end,
    domain_id = coalesce(nullif(p ->> 'domain_id', '')::uuid, domain_id),
    updated_at = now()
  where id = v_id;

  select id into v_privacy from public.privacy_levels
   where code = coalesce(p ->> 'date_of_birth_privacy', 'private');
  if v_privacy is not null then
    insert into public.user_privacy_settings (user_id, field_id, privacy_level_id)
    select v_id, f.id, v_privacy from public.privacy_fields f where f.code = 'date_of_birth'
    on conflict (user_id, field_id) do update set privacy_level_id = excluded.privacy_level_id;
  end if;

  -- Continuing as a new member ends any claim still waiting.
  update public.account_link_requests set status = 'cancelled'
   where auth_user_id = v_uid and status = 'pending';

  return v_id;
end;
$$;

-- Records with no login whose three official names match. Masked.
create or replace function public.find_record_candidates(p_first text, p_middle text, p_surname text)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_phone text;
  v_result jsonb;
begin
  if v_uid is null then
    raise exception 'not_signed_in' using errcode = '28000';
  end if;
  if (select count(*) from public.record_match_log
       where auth_user_id = v_uid and kind = 'search'
         and created_at > now() - interval '1 hour') >= 20 then
    raise exception 'rate_limited' using errcode = '54000';
  end if;
  insert into public.record_match_log (auth_user_id, kind) values (v_uid, 'search');

  -- Someone whose login is already attached to a record has nothing to claim.
  if public.current_person_id() is not null then
    return '[]'::jsonb;
  end if;

  select nullif(regexp_replace(coalesce(phone, ''), '\D', '', 'g'), '')
    into v_phone from auth.users where id = v_uid and phone_confirmed_at is not null;

  select coalesce(jsonb_agg(x order by x ->> 'rank', x ->> 'masked_name'), '[]'::jsonb)
    into v_result
    from (
      select jsonb_build_object(
               'record_id', u.id,
               'masked_name', u.first_name || ' ' || upper(left(coalesce(u.surname, u.last_name), 1)) || '.',
               'church_id', m.church_id,
               'church_name', coalesce(cu.name, ''),
               'added_by', u.record_source,
               'check', case when u.date_of_birth is not null then 'date_of_birth'
                             when length(regexp_replace(coalesce(u.phone, ''), '\D', '', 'g')) >= 4 then 'phone_last4'
                             else 'none' end,
               'is_child', exists (select 1 from public.guardians gd where gd.dependant_id = u.id),
               'rank', case when v_phone is not null
                             and right(regexp_replace(coalesce(u.phone, ''), '\D', '', 'g'), 9) = right(v_phone, 9)
                            then '0' else '1' end) as x
        from public.users u
        left join lateral (select church_id from public.memberships mm
                            where mm.user_id = u.id
                              and mm.status in ('verified', 'unverified', 'pending')
                            order by mm.updated_at desc limit 1) m on true
        left join public.churches c on c.id = m.church_id
        left join public.org_units cu on cu.id = c.unit_id
       where u.auth_user_id is null
         and (u.record_source in ('church', 'guardian') or u.is_manual_member)
         and public.fn_norm_name(u.first_name) = public.fn_norm_name(p_first)
         and public.fn_norm_name(coalesce(u.surname, u.last_name)) = public.fn_norm_name(p_surname)
         -- A record often has no middle name (e.g. added by a parent).
         and (public.fn_norm_name(u.middle_name) = public.fn_norm_name(p_middle)
              or public.fn_norm_name(u.middle_name) = ''
              or public.fn_norm_name(p_middle) = '')
       limit 10
    ) s;

  return v_result;
end;
$$;

-- "This is me": answers the record's check and creates a partial link.
-- Returns partial_link, wrong_answer or too_many_attempts.
create or replace function public.claim_record(
  p_record uuid,
  p_date_of_birth date default null,
  p_phone_last4 text default null,
  p_profile jsonb default '{}'::jsonb
) returns text language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := auth.uid();
  v_rec public.users%rowtype;
  v_check text;
  v_ok boolean;
  v_church uuid;
  v_phone text;
begin
  if v_uid is null then
    raise exception 'not_signed_in' using errcode = '28000';
  end if;
  if public.current_person_id() is not null then
    raise exception 'already_linked' using errcode = '23505';
  end if;
  if (select count(*) from public.record_match_log
       where auth_user_id = v_uid and kind = 'claim' and success = false
         and created_at > now() - interval '24 hours') >= 5 then
    return 'too_many_attempts';
  end if;

  select * into v_rec from public.users where id = p_record;
  if not found or v_rec.auth_user_id is not null
     or not (v_rec.record_source in ('church', 'guardian') or v_rec.is_manual_member) then
    insert into public.record_match_log (auth_user_id, kind, record_id, success)
    values (v_uid, 'claim', p_record, false);
    return 'wrong_answer';
  end if;

  v_phone := regexp_replace(coalesce(v_rec.phone, ''), '\D', '', 'g');
  if v_rec.date_of_birth is not null then
    v_check := 'date_of_birth';
    v_ok := p_date_of_birth = v_rec.date_of_birth;
  elsif length(v_phone) >= 4 then
    v_check := 'phone_last4';
    v_ok := right(v_phone, 4) = regexp_replace(coalesce(p_phone_last4, ''), '\D', '', 'g');
  else
    v_check := 'none';
    v_ok := true;
  end if;

  insert into public.record_match_log (auth_user_id, kind, record_id, success)
  values (v_uid, 'claim', p_record, v_ok);
  if not v_ok then
    return 'wrong_answer';
  end if;

  select church_id into v_church from public.memberships
   where user_id = p_record and status in ('verified', 'unverified', 'pending')
   order by updated_at desc limit 1;

  update public.account_link_requests set status = 'cancelled'
   where auth_user_id = v_uid and status = 'pending';

  insert into public.account_link_requests
    (record_id, auth_user_id, church_id, claimant_profile, check_used, matched)
  values (p_record, v_uid, v_church, coalesce(p_profile, '{}'::jsonb), v_check,
          jsonb_build_object(
            'names', true,
            'check', v_check,
            'gender', (select g.code from public.genders g where g.id = v_rec.gender_id) = p_profile ->> 'gender',
            'verified_phone', exists (
              select 1 from auth.users a
               where a.id = v_uid and a.phone_confirmed_at is not null and length(v_phone) >= 9
                 and right(regexp_replace(a.phone, '\D', '', 'g'), 9) = right(v_phone, 9))));

  perform public.fn_audit('link_requested', 'users', p_record, jsonb_build_object('check', v_check));
  return 'partial_link';
end;
$$;

-- Approves or rejects a link: the church admin, or a guardian of a
-- dependant's record.
create or replace function public.decide_link(p_request uuid, p_approve boolean, p_reason text default null)
returns void language plpgsql security definer set search_path = public as $$
declare
  r public.account_link_requests%rowtype;
begin
  select * into r from public.account_link_requests where id = p_request for update;
  if not found or r.status <> 'pending' then
    raise exception 'not_pending' using errcode = '22023';
  end if;
  if not (public.fn_is_church_admin(r.church_id)
          or exists (select 1 from public.guardians g
                      where g.dependant_id = r.record_id
                        and g.guardian_id = public.current_person_id())) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;

  if p_approve then
    if exists (select 1 from public.users where auth_user_id = r.auth_user_id) then
      raise exception 'login_already_linked' using errcode = '23505';
    end if;
    update public.users
       set auth_user_id = r.auth_user_id, is_manual_member = false, updated_at = now(),
           email = coalesce(email, (select email from auth.users where id = r.auth_user_id)),
           phone = coalesce(phone, (select nullif(phone, '') from auth.users where id = r.auth_user_id))
     where id = r.record_id and auth_user_id is null;
    if not found then
      raise exception 'record_already_linked' using errcode = '23505';
    end if;
    update public.account_link_requests set status = 'rejected', reason = 'Linked to another login',
           decided_at = now()
     where record_id = r.record_id and status = 'pending' and id <> r.id;
  end if;

  update public.account_link_requests
     set status = case when p_approve then 'approved' else 'rejected' end,
         decided_by = public.current_person_id(), decided_at = now(), reason = p_reason
   where id = r.id;
  perform public.fn_audit(case when p_approve then 'link_approved' else 'link_rejected' end,
                          'users', r.record_id, jsonb_build_object('request', r.id, 'reason', p_reason));
end;
$$;

-- ─── 7. Joining a church ────────────────────────────────────────────────────

create or replace function public.request_to_join(p_church uuid)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  v_person uuid := public.current_person_id();
  v_domain uuid;
  v_id uuid;
begin
  if v_person is null then
    raise exception 'no_profile' using errcode = '22023';
  end if;
  select domain_id into v_domain from public.churches where id = p_church;
  if v_domain is null then
    raise exception 'church_not_found' using errcode = '22023';
  end if;
  if exists (select 1 from public.memberships where user_id = v_person and status = 'verified'
                and church_id <> p_church) then
    raise exception 'already_member' using errcode = '23505';
  end if;

  -- One open request at a time.
  delete from public.memberships
   where user_id = v_person and church_id <> p_church and status in ('pending', 'unverified', 'declined');

  insert into public.memberships (user_id, church_id, domain_id, status, role_type_id)
  values (v_person, p_church, v_domain, 'unverified', (select id from public.role_types where code = 'member'))
  on conflict (user_id, church_id) do update
     set status = case when public.memberships.status = 'verified' then 'verified' else 'unverified' end,
         decline_reason = null, declined_by = null, updated_at = now()
  returning id into v_id;

  update public.users
     set church_id = p_church, domain_id = v_domain,
         church_membership_status = case when church_membership_status = 'approved' then 'approved' else 'pending' end,
         updated_at = now()
   where id = v_person;
  return v_id;
end;
$$;

-- Approves or declines a join request. Dependants the member added wait
-- for the same decision.
create or replace function public.decide_membership(p_membership uuid, p_approve boolean, p_reason text default null)
returns void language plpgsql security definer set search_path = public as $$
declare
  m public.memberships%rowtype;
begin
  select * into m from public.memberships where id = p_membership for update;
  if not found then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if not public.fn_is_church_admin(m.church_id) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;

  update public.memberships
     set status = case when p_approve then 'verified' else 'declined' end,
         approved_by = case when p_approve then public.current_person_id() end,
         approved_at = case when p_approve then now() end,
         declined_by = case when p_approve then null else public.current_person_id() end,
         decline_reason = case when p_approve then null else p_reason end,
         joined_at = case when p_approve then current_date else joined_at end,
         updated_at = now()
   where id = m.id;

  update public.users
     set church_membership_status = case when p_approve then 'approved' else 'rejected' end,
         updated_at = now()
   where id = m.user_id;

  update public.memberships d
     set status = case when p_approve then 'verified' else 'declined' end, updated_at = now()
    from public.guardians g
   where g.guardian_id = m.user_id and d.user_id = g.dependant_id
     and d.church_id = m.church_id and d.status = 'unverified';

  if p_approve then
    update public.churches set member_count = (
      select count(*) from public.memberships where church_id = m.church_id and status = 'verified')
     where id = m.church_id;
  end if;

  perform public.fn_audit(case when p_approve then 'membership_approved' else 'membership_declined' end,
                          'memberships', m.id, jsonb_build_object('reason', p_reason));
end;
$$;

-- ─── 8. Registering a church ────────────────────────────────────────────────

-- p: see ChurchDraft in lib/onboarding/models.dart.
create or replace function public.submit_church(p jsonb)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  v_person uuid := public.current_person_id();
  v_domain uuid := nullif(p ->> 'domain_id', '')::uuid;
  v_parent_unit uuid := nullif(p ->> 'unit_id', '')::uuid;
  v_level uuid;
  v_slug text;
  v_code text;
  v_unit uuid;
  v_church uuid;
  v_status uuid;
  v_name text := btrim(coalesce(p ->> 'name', ''));
  v_is_pastor boolean := coalesce((p ->> 'is_senior_pastor')::boolean, true);
  v_pastor text;
begin
  if v_person is null then
    raise exception 'no_profile' using errcode = '22023';
  end if;
  if v_name = '' or v_domain is null then
    raise exception 'name_and_domain_required' using errcode = '22023';
  end if;
  if (select count(*) from public.church_creation_requests
       where applicant_id = v_person and status = 'pending') >= 3 then
    raise exception 'too_many_requests' using errcode = '54000';
  end if;

  select id into v_level from public.org_levels
   where domain_id = v_domain and is_local_church_level order by level_num limit 1;
  if v_level is null then
    raise exception 'domain_has_no_church_level' using errcode = '22023';
  end if;
  if v_parent_unit is not null and not exists (
       select 1 from public.org_units where id = v_parent_unit and domain_id = v_domain) then
    raise exception 'unit_not_in_domain' using errcode = '22023';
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
   where domain_id = v_domain
     and parent_required = coalesce((p ->> 'is_branch')::boolean, false)
   order by sort_order limit 1;

  v_pastor := case when v_is_pastor
                   then (select official_full_name from public.users where id = v_person)
                   else btrim(regexp_replace(concat_ws(' ', p ->> 'pastor_first_name', p ->> 'pastor_middle_name',
                                                       p ->> 'pastor_surname'), '\s+', ' ', 'g')) end;

  insert into public.churches (unit_id, domain_id, church_status_id, address, city, country, phone, email,
                               area, region, service_times, senior_pastor_name, created_by,
                               is_verified, pending_verification)
  values (v_unit, v_domain, v_status, nullif(p ->> 'address', ''), nullif(p ->> 'city', ''),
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

  perform public.fn_audit('church_submitted', 'churches', v_church, jsonb_build_object('name', v_name));
  return v_church;
end;
$$;

-- Church setup while pending (or later): the creator or a church admin.
create or replace function public.save_church_setup(p_church uuid, p jsonb)
returns void language plpgsql security definer set search_path = public as $$
declare
  v_unit uuid;
  v_name text;
begin
  if not (public.fn_is_church_admin(p_church) or exists (
            select 1 from public.memberships
             where church_id = p_church and user_id = public.current_person_id() and is_admin
               and status in ('unverified', 'verified'))) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  select unit_id into v_unit from public.churches where id = p_church;

  update public.churches set
    address = coalesce(nullif(p ->> 'address', ''), address),
    city = coalesce(nullif(p ->> 'city', ''), city),
    area = coalesce(nullif(p ->> 'area', ''), area),
    region = coalesce(nullif(p ->> 'region', ''), region),
    country = coalesce(nullif(p ->> 'country_code', ''), country),
    phone = coalesce(nullif(p ->> 'phone', ''), phone),
    email = coalesce(nullif(p ->> 'email', ''), email),
    about = coalesce(nullif(p ->> 'about', ''), about),
    service_times = case when p ? 'service_times'
                         then coalesce(array(select jsonb_array_elements_text(p -> 'service_times')), '{}')
                         else service_times end,
    updated_at = now()
  where id = p_church;

  update public.org_units set
    latitude = coalesce(nullif(p ->> 'latitude', '')::double precision, latitude),
    longitude = coalesce(nullif(p ->> 'longitude', '')::double precision, longitude),
    location = coalesce(nullif(btrim(concat_ws(', ', nullif(p ->> 'address', ''), nullif(p ->> 'area', ''),
                                               nullif(p ->> 'city', ''))), ''), location),
    updated_at = now()
  where id = v_unit;

  for v_name in select btrim(x) from jsonb_array_elements_text(coalesce(p -> 'cells', '[]')) x loop
    if v_name <> '' and not exists (select 1 from public.cells where church_id = p_church
                                     and public.fn_norm_name(name) = public.fn_norm_name(v_name)) then
      insert into public.cells (church_id, name) values (p_church, v_name);
    end if;
  end loop;
  for v_name in select btrim(x) from jsonb_array_elements_text(coalesce(p -> 'departments', '[]')) x loop
    if v_name <> '' and not exists (select 1 from public.departments where unit_id = v_unit
                                     and public.fn_norm_name(name) = public.fn_norm_name(v_name)) then
      insert into public.departments (unit_id, name) values (v_unit, v_name);
    end if;
  end loop;
  for v_name in select btrim(x) from jsonb_array_elements_text(coalesce(p -> 'groups', '[]')) x loop
    if v_name <> '' and not exists (select 1 from public.groups where unit_id = v_unit
                                     and public.fn_norm_name(name) = public.fn_norm_name(v_name)) then
      insert into public.groups (unit_id, name) values (v_unit, v_name);
    end if;
  end loop;
end;
$$;

-- Verifies or rejects a new church: the domain admin or anyone they grant
-- the verify churches permission; the platform operator otherwise.
create or replace function public.decide_church(p_request uuid, p_approve boolean, p_reason text default null)
returns void language plpgsql security definer set search_path = public as $$
declare
  r public.church_creation_requests%rowtype;
  v_domain uuid;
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

  perform public.fn_audit(case when p_approve then 'church_verified' else 'church_rejected' end,
                          'churches', r.church_id, jsonb_build_object('reason', p_reason));
end;
$$;

-- ─── 9. Complete profile ────────────────────────────────────────────────────

-- Saves the full profile (lib/widgets/complete_profile.dart _finish).
create or replace function public.save_my_profile(p jsonb)
returns void language plpgsql security definer set search_path = public as $$
declare
  v_person uuid := public.current_person_id();
  v_church uuid;
  v_unit uuid;
  v_verified boolean;
  v_domain uuid;
  v_username text := nullif(lower(btrim(coalesce(p ->> 'preferred_username', ''))), '');
  v_first text := btrim(coalesce(p ->> 'first_name', ''));
  v_middle text := btrim(coalesce(p ->> 'middle_name', ''));
  v_last text := btrim(coalesce(p ->> 'last_name', ''));
  fam jsonb;
  mem jsonb;
  v_family uuid;
  v_member uuid;
  v_parts text[];
  v_rel text;
  x text;
  v_social jsonb := coalesce(p -> 'social_accounts', '{}'::jsonb);
begin
  if v_person is null then
    raise exception 'no_profile' using errcode = '22023';
  end if;
  if v_username is not null and exists (
       select 1 from public.users where lower(preferred_username) = v_username and id <> v_person) then
    raise exception 'username_taken' using errcode = '23505';
  end if;

  select m.church_id, c.unit_id, m.status = 'verified', m.domain_id
    into v_church, v_unit, v_verified, v_domain
    from public.memberships m join public.churches c on c.id = m.church_id
   where m.user_id = v_person and m.status in ('unverified', 'verified')
   order by (m.status = 'verified') desc, m.updated_at desc limit 1;

  update public.users set
    first_name = coalesce(nullif(v_first, ''), first_name),
    middle_name = case when p ? 'middle_name' then nullif(v_middle, '') else middle_name end,
    surname = coalesce(nullif(v_last, ''), surname),
    last_name = coalesce(nullif(v_last, ''), last_name),
    official_full_name = btrim(regexp_replace(concat_ws(' ', coalesce(nullif(v_first, ''), first_name),
                          case when p ? 'middle_name' then nullif(v_middle, '') else middle_name end,
                          coalesce(nullif(v_last, ''), surname)), '\s+', ' ', 'g')),
    preferred_username = coalesce(v_username, preferred_username),
    username = coalesce(v_username, username),
    bio = nullif(btrim(coalesce(p ->> 'bio', '')), ''),
    email = coalesce(email, nullif(btrim(coalesce(p ->> 'email', '')), '')),
    phone = coalesce(phone, nullif(btrim(coalesce(p ->> 'phone_number', '')), '')),
    home_address = nullif(btrim(coalesce(p ->> 'address', '')), ''),
    date_of_birth = coalesce(nullif(p ->> 'date_of_birth', '')::date, date_of_birth),
    age_group_id = case when coalesce(nullif(p ->> 'date_of_birth', '')::date, date_of_birth) is not null then null
                        else coalesce(public.fn_age_group_id(p ->> 'age_group'), age_group_id) end,
    marriage_anniversary = nullif(p ->> 'marriage_anniversary', '')::date,
    gender_id = coalesce((select id from public.genders where code = p ->> 'gender'), gender_id),
    marital_status_id = (select id from public.marital_statuses where code = p ->> 'marital_status'),
    avatar = case when nullif(p ->> 'profile_image_url', '') is null then avatar
                  else jsonb_build_object('url', p ->> 'profile_image_url') end,
    social_facebook = nullif(btrim(coalesce(v_social ->> 'facebook', '')), ''),
    social_instagram = nullif(btrim(coalesce(v_social ->> 'instagram', '')), ''),
    social_x = nullif(btrim(coalesce(v_social ->> 'twitter', '')), ''),
    social_youtube = nullif(btrim(coalesce(v_social ->> 'youtube', '')), ''),
    social_tiktok = nullif(btrim(coalesce(v_social ->> 'tiktok', '')), ''),
    whatsapp = nullif(btrim(coalesce(v_social ->> 'whatsapp', '')), ''),
    profile_complete = true,
    profile_completed_at = coalesce(profile_completed_at, now()),
    updated_at = now()
  where id = v_person;

  -- Privacy per field.
  insert into public.user_privacy_settings (user_id, field_id, privacy_level_id)
  select v_person, f.id, l.id
    from jsonb_each_text(coalesce(p -> 'visibility_by_field', '{}'::jsonb)) e
    join public.privacy_fields f on f.code = case e.key when 'employment_status' then 'employment' else e.key end
    join public.privacy_levels l on l.code = e.value
  on conflict (user_id, field_id) do update set privacy_level_id = excluded.privacy_level_id;

  -- Church: cell, groups and departments of the member's own church.
  if v_church is not null then
    delete from public.cell_members cm using public.cells c
     where cm.cell_id = c.id and c.church_id = v_church and cm.user_id = v_person;
    insert into public.cell_members (cell_id, user_id)
    select c.id, v_person from public.cells c
     where c.church_id = v_church and c.id::text = p ->> 'cell_id'
    on conflict do nothing;

    delete from public.group_members gm using public.groups g
     where gm.group_id = g.id and g.unit_id = v_unit and gm.user_id = v_person;
    insert into public.group_members (group_id, user_id)
    select g.id, v_person from public.groups g
     where g.unit_id = v_unit
       and g.id::text in (select jsonb_array_elements_text(coalesce(p -> 'groups', '[]')))
    on conflict do nothing;

    delete from public.department_members dm using public.departments d
     where dm.department_id = d.id and d.unit_id = v_unit and dm.user_id = v_person;
    insert into public.department_members (department_id, user_id)
    select d.id, v_person from public.departments d
     where d.unit_id = v_unit
       and d.id::text in (select jsonb_array_elements_text(coalesce(p -> 'departments', '[]')))
    on conflict do nothing;
  end if;

  -- Families: each member becomes a person record (Scenario 6).
  if v_church is not null then
    for fam in select * from jsonb_array_elements(coalesce(p -> 'linked_families', '[]')) loop
      v_family := null;
      if nullif(fam ->> 'family_id', '') is not null then
        select id into v_family from public.family_units
         where id::text = fam ->> 'family_id' and church_id = v_church;
      end if;
      if v_family is null then
        select f.id into v_family from public.family_units f
          join public.family_members fm on fm.family_id = f.id and fm.user_id = v_person
         where f.church_id = v_church
           and public.fn_norm_name(f.family_name) = public.fn_norm_name(fam ->> 'family_name')
         limit 1;
      end if;
      if v_family is null then
        continue when btrim(coalesce(fam ->> 'family_name', '')) = '';
        insert into public.family_units (church_id, family_name, description, head_id)
        values (v_church, btrim(fam ->> 'family_name'), nullif(btrim(coalesce(fam ->> 'family_description', '')), ''),
                case when (fam ->> 'is_head')::boolean then v_person end)
        returning id into v_family;
      elsif (fam ->> 'is_head')::boolean then
        update public.family_units set head_id = v_person where id = v_family;
      end if;

      v_rel := case when (fam ->> 'is_head')::boolean then 'head'
                    else coalesce(nullif(fam ->> 'relationship', ''), 'other') end;
      if v_rel not in ('head', 'spouse', 'child', 'parent', 'other', 'father', 'mother', 'son', 'daughter',
                       'husband', 'wife', 'brother', 'sister', 'guardian', 'grandparent', 'grandchild') then
        v_rel := 'other';
      end if;
      insert into public.family_members (family_id, user_id, full_name, relationship_type, is_head)
      values (v_family, v_person, (select official_full_name from public.users where id = v_person),
              v_rel, coalesce((fam ->> 'is_head')::boolean, false))
      on conflict (family_id, user_id) do update
        set relationship_type = excluded.relationship_type, is_head = excluded.is_head;

      for mem in select * from jsonb_array_elements(coalesce(fam -> 'members', '[]')) loop
        continue when btrim(coalesce(mem ->> 'full_name', '')) = '';
        v_rel := coalesce(nullif(mem ->> 'relationship', ''), 'other');
        if v_rel not in ('spouse', 'child', 'parent', 'other', 'father', 'mother', 'son', 'daughter',
                         'husband', 'wife', 'brother', 'sister', 'guardian', 'grandparent', 'grandchild') then
          v_rel := 'other';
        end if;

        -- Reuse the same person when the profile is saved again.
        select fm.user_id into v_member from public.family_members fm
          join public.users u on u.id = fm.user_id
         where fm.family_id = v_family
           and public.fn_norm_name(u.official_full_name) = public.fn_norm_name(mem ->> 'full_name')
         limit 1;

        if v_member is null then
          v_parts := regexp_split_to_array(btrim(mem ->> 'full_name'), '\s+');
          insert into public.users (record_source, created_by, public_id, first_name, middle_name, surname,
                                    last_name, official_full_name, display_name, phone, is_manual_member,
                                    domain_id, church_id, church_membership_status)
          values ('guardian', v_person, public.fn_new_public_id(), v_parts[1],
                  case when array_length(v_parts, 1) > 2
                       then array_to_string(v_parts[2:array_length(v_parts, 1) - 1], ' ') end,
                  case when array_length(v_parts, 1) > 1 then v_parts[array_length(v_parts, 1)] end,
                  case when array_length(v_parts, 1) > 1 then v_parts[array_length(v_parts, 1)] end,
                  btrim(regexp_replace(mem ->> 'full_name', '\s+', ' ', 'g')),
                  btrim(regexp_replace(mem ->> 'full_name', '\s+', ' ', 'g')),
                  nullif(btrim(coalesce(mem ->> 'contact', '')), ''), true, v_domain, v_church,
                  case when v_verified then 'approved' else 'pending' end)
          returning id into v_member;

          insert into public.memberships (user_id, church_id, domain_id, status, role_type_id)
          values (v_member, v_church, v_domain, case when v_verified then 'verified' else 'unverified' end,
                  (select id from public.role_types where code = 'member'))
          on conflict (user_id, church_id) do nothing;
        end if;

        insert into public.family_members (family_id, user_id, full_name, relationship_type)
        values (v_family, v_member, btrim(mem ->> 'full_name'), v_rel)
        on conflict (family_id, user_id) do update set relationship_type = excluded.relationship_type;

        if v_rel in ('son', 'daughter', 'child', 'grandchild') then
          insert into public.guardians (guardian_id, dependant_id) values (v_person, v_member)
          on conflict do nothing;
          update public.family_members set is_guardian = true
           where family_id = v_family and user_id = v_person;
        end if;
        v_member := null;
      end loop;
    end loop;
  end if;

  -- Gifts, skills, talents, hobbies.
  delete from public.user_spiritual_gifts where user_id = v_person;
  delete from public.user_custom_gifts where user_id = v_person;
  for x in select btrim(e) from jsonb_array_elements_text(coalesce(p -> 'spiritual_gifts', '[]')) e loop
    continue when x = '';
    if exists (select 1 from public.spiritual_gifts where lower(name) = lower(x)) then
      insert into public.user_spiritual_gifts (user_id, gift_id)
      select v_person, id from public.spiritual_gifts where lower(name) = lower(x)
      on conflict do nothing;
    else
      insert into public.user_custom_gifts (user_id, name) values (v_person, x);
    end if;
  end loop;

  delete from public.user_skills where user_id = v_person;
  insert into public.user_skills (user_id, skill)
  select distinct v_person, btrim(e) from jsonb_array_elements_text(coalesce(p -> 'skills', '[]')) e where btrim(e) <> '';
  delete from public.user_talents where user_id = v_person;
  insert into public.user_talents (user_id, talent)
  select distinct v_person, btrim(e) from jsonb_array_elements_text(coalesce(p -> 'talents', '[]')) e where btrim(e) <> '';
  delete from public.user_hobbies where user_id = v_person;
  insert into public.user_hobbies (user_id, hobby)
  select distinct v_person, btrim(e) from jsonb_array_elements_text(coalesce(p -> 'hobbies', '[]')) e where btrim(e) <> '';

  -- Education and work.
  delete from public.user_education where user_id = v_person;
  insert into public.user_education (user_id, education_level_id, institution, field_of_study, completed_year, is_current)
  select v_person, l.id, nullif(btrim(coalesce(e ->> 'institution', '')), ''),
         nullif(btrim(coalesce(e ->> 'field_of_study', '')), ''),
         case when coalesce(e ->> 'completion_year', '') ~ '^\d{4}$' then (e ->> 'completion_year')::smallint end,
         coalesce((e ->> 'in_progress')::boolean, false)
    from jsonb_array_elements(coalesce(p -> 'education_records', '[]')) e
    left join public.education_levels l on l.code = e ->> 'level';

  delete from public.user_employment where user_id = v_person;
  insert into public.user_employment (user_id, employment_status_id, occupation, employer, is_current)
  select v_person,
         (select id from public.employment_statuses
           where code = case p ->> 'employment_status' when 'self-employed' then 'self' else p ->> 'employment_status' end),
         nullif(btrim(coalesce(j ->> 'title', '')), ''), nullif(btrim(coalesce(j ->> 'employer', '')), ''),
         coalesce((j ->> 'is_primary')::boolean, false)
    from jsonb_array_elements(coalesce(p -> 'jobs', '[]')) j;
  if jsonb_array_length(coalesce(p -> 'jobs', '[]')) = 0 and nullif(p ->> 'employment_status', '') is not null then
    insert into public.user_employment (user_id, employment_status_id, is_current)
    select v_person, id, true from public.employment_statuses
     where code = case p ->> 'employment_status' when 'self-employed' then 'self' else p ->> 'employment_status' end;
  end if;
end;
$$;

-- ─── 10. Storage: profile photos ────────────────────────────────────────────

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('profiles', 'profiles', true, 5242880, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do nothing;

drop policy if exists "Profile photos: own folder insert" on storage.objects;
create policy "Profile photos: own folder insert" on storage.objects for insert to authenticated
  with check (bucket_id = 'profiles' and (storage.foldername(name))[1] = auth.uid()::text);
drop policy if exists "Profile photos: own folder update" on storage.objects;
create policy "Profile photos: own folder update" on storage.objects for update to authenticated
  using (bucket_id = 'profiles' and (storage.foldername(name))[1] = auth.uid()::text);
drop policy if exists "Profile photos: own folder delete" on storage.objects;
create policy "Profile photos: own folder delete" on storage.objects for delete to authenticated
  using (bucket_id = 'profiles' and (storage.foldername(name))[1] = auth.uid()::text);

-- ─── 11. Row level security everywhere ──────────────────────────────────────

do $$
declare
  t record;
begin
  for t in select tablename from pg_tables where schemaname = 'public' loop
    execute format('alter table public.%I enable row level security', t.tablename);
  end loop;
  -- Views read with the caller's rights, not the owner's.
  for t in select viewname from pg_views where schemaname = 'public' loop
    execute format('alter view public.%I set (security_invoker = true)', t.viewname);
  end loop;
end;
$$;

-- Reference data anyone (including guests) may read.
do $$
declare
  t text;
begin
  foreach t in array array['age_groups', 'genders', 'marital_statuses', 'education_levels',
    'employment_statuses', 'spiritual_gifts', 'privacy_fields', 'privacy_levels', 'role_types',
    'platform_role_categories', 'domains', 'org_levels', 'org_units', 'domain_church_config',
    'church_statuses', 'domain_setup_suggestions', 'domain_themes', 'churches', 'cells',
    'groups', 'departments', 'app_versions']
  loop
    if to_regclass('public.' || t) is not null then
      execute format('drop policy if exists "Anyone can read" on public.%I', t);
      execute format('create policy "Anyone can read" on public.%I for select to anon, authenticated using (true)', t);
    end if;
  end loop;
end;
$$;

-- Own rows. Writes go through the functions above.
drop policy if exists "Users can create own user row" on public.users;
drop policy if exists "Users can read own user row" on public.users;
drop policy if exists "Users can update own user row" on public.users;
create policy "Read own record" on public.users for select to authenticated
  using (auth_user_id = auth.uid());

do $$
declare
  t text;
begin
  foreach t in array array['memberships', 'cell_members', 'group_members', 'department_members',
    'user_education', 'user_employment', 'user_skills', 'user_talents', 'user_hobbies',
    'user_spiritual_gifts', 'user_custom_gifts', 'user_privacy_settings']
  loop
    execute format('drop policy if exists "Read own rows" on public.%I', t);
    execute format('create policy "Read own rows" on public.%I for select to authenticated using (user_id = public.current_person_id())', t);
  end loop;
end;
$$;

create policy "Read own requests" on public.account_link_requests for select to authenticated
  using (auth_user_id = auth.uid());
create policy "Read own requests" on public.church_creation_requests for select to authenticated
  using (applicant_id = public.current_person_id());
create policy "Read own guardianships" on public.guardians for select to authenticated
  using (guardian_id = public.current_person_id() or dependant_id = public.current_person_id());

-- Functions the app calls.
revoke execute on all functions in schema public from public, anon;
grant execute on function
  public.list_domains(boolean), public.list_filter_units(uuid),
  public.search_churches(uuid, text, uuid, double precision, double precision, double precision, boolean, int),
  public.get_church(uuid, text), public.setup_suggestions(uuid)
to anon, authenticated;
grant execute on function
  public.current_person_id(), public.my_onboarding_state(), public.create_my_profile(jsonb),
  public.find_record_candidates(text, text, text), public.claim_record(uuid, date, text, jsonb),
  public.decide_link(uuid, boolean, text), public.request_to_join(uuid),
  public.decide_membership(uuid, boolean, text), public.submit_church(jsonb),
  public.save_church_setup(uuid, jsonb), public.decide_church(uuid, boolean, text),
  public.save_my_profile(jsonb), public.church_families(uuid), public.record_church_guest_visit(uuid, text, jsonb)
to authenticated;
-- Used inside policies, indexes and the functions above.
grant execute on function public.fn_norm_name(text) to anon, authenticated;
-- Internal only.
revoke execute on function public.fn_audit(text, text, uuid, jsonb) from authenticated;
revoke execute on function public.fn_church_json(uuid, boolean) from authenticated;

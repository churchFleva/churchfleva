-- Modules and church freedom (docs/modules.md):
--   * one catalogue of optional modules (core ones, like sign-in and the
--     profile, are never switched off and are not listed);
--   * special modules made for one organisation or church, usable only
--     where the ChurchFleva team grants access;
--   * layered settings: the organisation sets a default and, per module,
--     whether its churches decide, it is always on, or it is off for all;
--     a church switches modules where it is allowed to;
--   * requests: a church asks its organisation to unlock a module, or for a
--     special module (its denomination first, then ChurchFleva; an
--     independent church goes straight to ChurchFleva);
--   * what an organisation's churches may change for themselves.

-- ─── Catalogue ──────────────────────────────────────────────────────────────
create table if not exists public.features (
  key text primary key check (key ~ '^[a-z][a-z0-9_]*$'),
  name_en text not null,
  name_sw text not null,
  description_en text not null default '',
  description_sw text not null default '',
  icon text not null default 'extension',
  category text not null default 'standard' check (category in ('standard', 'special')),
  editions text[] not null default '{shared,dedicated}',
  default_on boolean not null default true,
  -- A special module made for one organisation or church.
  owner_domain_id uuid references public.domains (id) on delete set null,
  owner_church_id uuid references public.churches (id) on delete set null,
  -- Whether other organisations can see a special module and ask for it.
  is_listed boolean not null default false,
  sort_order smallint not null default 100,
  created_at timestamptz not null default now()
);

insert into public.features (key, name_en, name_sw, description_en, description_sw, icon, default_on, sort_order) values
  ('word_of_day', 'Word of the Day', 'Neno la Siku', 'A daily devotional on Home', 'Ibada fupi ya kila siku', 'auto_stories', true, 10),
  ('sermons', 'Sermons', 'Mahubiri', 'Audio, video and notes from services', 'Sauti, video na maandiko ya ibada', 'menu_book', true, 20),
  ('announcements', 'Announcements', 'Matangazo', 'Notices for the church', 'Matangazo ya kanisa', 'campaign', true, 30),
  ('news', 'News', 'Habari', 'Articles and stories', 'Makala na habari', 'article', true, 40),
  ('events', 'Events', 'Matukio', 'Events, RSVP and check-in', 'Matukio, kuthibitisha kuhudhuria na kuingia', 'event_available', true, 50),
  ('schedules', 'Schedules', 'Ratiba', 'Weekly programme and service roster', 'Ratiba ya wiki na zamu za huduma', 'calendar_month', true, 60),
  ('attendance', 'Attendance', 'Mahudhurio', 'Attendance for services, meetings and cells', 'Mahudhurio ya ibada, mikutano na seli', 'how_to_reg', true, 70),
  ('directory', 'Member directory', 'Orodha ya washirika', 'Members find each other, within their privacy settings', 'Washirika kuonana, kwa mipangilio yao ya faragha', 'account_tree', true, 80),
  ('birthdays', 'Celebrations', 'Sherehe', 'Birthdays and anniversaries', 'Siku za kuzaliwa na kumbukumbu', 'celebration', true, 90),
  ('prayer_requests', 'Prayer requests', 'Maombi', 'Members share and pray for requests', 'Washirika kushiriki na kuombea mahitaji', 'self_improvement', true, 100),
  ('evangelism', 'Evangelism', 'Uinjilisti', 'Programmes, visitors and follow-up', 'Programu, wageni na ufuatiliaji', 'volunteer_activism', true, 110),
  ('social_feed', 'Community feed', 'Jumuiya', 'Posts and statuses from members', 'Machapisho na hali za washirika', 'groups', true, 120),
  ('chat', 'Chat', 'Mazungumzo', 'Private and group chats', 'Mazungumzo binafsi na ya vikundi', 'chat', true, 130),
  ('forum', 'Forum', 'Jukwaa', 'Open discussions', 'Majadiliano ya wazi', 'forum', true, 140),
  ('library', 'Library', 'Maktaba', 'Books and study materials', 'Vitabu na vifaa vya kujifunza', 'library_books', true, 150),
  ('quiz', 'Bible quiz', 'Maswali ya Biblia', 'Quizzes and challenges', 'Maswali na mashindano', 'quiz', true, 160),
  ('giving', 'Giving', 'Sadaka', 'Tithes and offerings by mobile money', 'Zaka na sadaka kwa pesa ya simu', 'payments', false, 170)
on conflict (key) do nothing;

-- Who may use a special module. Both ids null: everyone on the platform.
create table if not exists public.feature_access (
  id uuid primary key default gen_random_uuid(),
  feature_key text not null references public.features (key) on delete cascade,
  domain_id uuid references public.domains (id) on delete cascade,
  church_id uuid references public.churches (id) on delete cascade,
  granted_by uuid references public.users (id) on delete set null,
  note text,
  created_at timestamptz not null default now(),
  unique nulls not distinct (feature_key, domain_id, church_id)
);

-- Settings. A row with church_id null is the organisation's: its default
-- (enabled) and its policy for its churches. A church row is the church's
-- own choice; domain_exception means the organisation unlocked it for this
-- church only.
create table if not exists public.feature_settings (
  id uuid primary key default gen_random_uuid(),
  feature_key text not null references public.features (key) on delete cascade,
  domain_id uuid not null references public.domains (id) on delete cascade,
  church_id uuid references public.churches (id) on delete cascade,
  enabled boolean not null,
  policy text check (policy in ('church_decides', 'always_on', 'always_off')),
  domain_exception boolean not null default false,
  updated_by uuid references public.users (id) on delete set null,
  updated_at timestamptz not null default now(),
  unique nulls not distinct (feature_key, domain_id, church_id),
  check ((church_id is null) or policy is null)
);

create table if not exists public.feature_requests (
  id uuid primary key default gen_random_uuid(),
  feature_key text references public.features (key) on delete cascade,
  kind text not null check (kind in ('unlock', 'access', 'new')),
  title text,
  details text,
  domain_id uuid not null references public.domains (id) on delete cascade,
  church_id uuid references public.churches (id) on delete cascade,
  requested_by uuid references public.users (id) on delete set null,
  stage text not null check (stage in ('domain', 'platform')),
  status text not null default 'pending' check (status in ('pending', 'approved', 'declined')),
  forwarded_by uuid references public.users (id) on delete set null,
  decided_by uuid references public.users (id) on delete set null,
  decided_at timestamptz,
  reason text,
  created_at timestamptz not null default now()
);
create unique index if not exists feature_requests_one_pending
  on public.feature_requests (coalesce(feature_key, ''), domain_id, coalesce(church_id, '00000000-0000-0000-0000-000000000000'::uuid), coalesce(lower(title), ''))
  where status = 'pending';

-- What an organisation's churches may change for themselves.
alter table public.domain_church_config
  add column if not exists church_freedoms jsonb not null
    default '{"own_words": true, "guest_access": true, "branding": true}'::jsonb;

alter table public.features enable row level security;
alter table public.feature_access enable row level security;
alter table public.feature_settings enable row level security;
alter table public.feature_requests enable row level security;
revoke all on public.features, public.feature_access, public.feature_settings, public.feature_requests
  from anon, authenticated;
grant select on public.features to anon, authenticated;
drop policy if exists "Anyone can read the catalogue" on public.features;
create policy "Anyone can read the catalogue" on public.features for select to anon, authenticated
  using (category = 'standard' or is_listed);

-- ─── Who is who ─────────────────────────────────────────────────────────────
-- The ChurchFleva team: a platform role that can manage churches or domains.
create or replace function public.fn_is_platform_admin()
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.system_role_assignments a
      join public.system_roles s on s.id = a.system_role_id
     where a.user_id = public.current_person_id() and a.is_active
       and (a.expires_at is null or a.expires_at > now())
       and (s.can_manage_churches or s.can_manage_domains));
$$;

-- ─── Resolving a church's modules ───────────────────────────────────────────
-- For each module: whether this church can have it (available), whether it
-- is on, and who controls it, with the reason.
create or replace function public.fn_church_features(p_church uuid)
returns jsonb language sql stable security definer set search_path = public as $$
  with ch as (
    select c.id, c.domain_id from public.churches c where c.id = p_church
  ), rows as (
    select f.*,
           -- coalesce: a module with no owner must read as false, not null.
           coalesce(f.category = 'standard'
            or f.owner_domain_id = ch.domain_id or f.owner_church_id = ch.id
            or exists (select 1 from public.feature_access a
                        where a.feature_key = f.key
                          and ((a.domain_id is null and a.church_id is null)
                               or a.domain_id = ch.domain_id or a.church_id = ch.id)), false) as available,
           d.enabled as d_enabled,
           coalesce(d.policy, 'church_decides') as policy,
           c.enabled as c_enabled,
           coalesce(c.domain_exception, false) as exception,
           exists (select 1 from public.feature_requests r
                    where r.feature_key = f.key and r.church_id = ch.id and r.status = 'pending') as requested
      from public.features f
      cross join ch
      left join public.feature_settings d
        on d.feature_key = f.key and d.domain_id = ch.domain_id and d.church_id is null
      left join public.feature_settings c
        on c.feature_key = f.key and c.church_id = ch.id
     where f.category = 'standard' or f.is_listed
        or f.owner_domain_id = ch.domain_id or f.owner_church_id = ch.id
        or exists (select 1 from public.feature_access a
                    where a.feature_key = f.key
                      and ((a.domain_id is null and a.church_id is null)
                           or a.domain_id = ch.domain_id or a.church_id = ch.id))
  )
  select coalesce(jsonb_agg(jsonb_build_object(
           'key', key, 'name_en', name_en, 'name_sw', name_sw,
           'description_en', description_en, 'description_sw', description_sw,
           'icon', icon, 'category', category, 'editions', to_jsonb(editions),
           'available', available,
           'policy', policy,
           'enabled', case
               when not available then false
               when policy = 'always_on' and not exception then true
               when policy = 'always_off' and not exception then false
               else coalesce(c_enabled, d_enabled, default_on) end,
           'controlled_by', case
               when not available then 'platform'
               when policy <> 'church_decides' and not exception then 'organisation'
               else 'church' end,
           'requested', requested
         ) order by sort_order, key), '[]'::jsonb)
    from rows;
$$;

-- ─── What the app reads ─────────────────────────────────────────────────────
-- A church's modules, plus what the caller may do: change them (church
-- admin) and the church's own requests.
create or replace function public.church_features(p_church uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_admin boolean := public.fn_is_church_admin(p_church) or exists (
    select 1 from public.memberships where church_id = p_church
       and user_id = public.current_person_id() and is_admin and status in ('unverified', 'verified'));
begin
  if not exists (select 1 from public.churches where id = p_church) then
    raise exception 'church_not_found' using errcode = '22023';
  end if;
  return jsonb_build_object(
    'can_manage', v_admin,
    'features', public.fn_church_features(p_church),
    'requests', case when v_admin then coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', r.id, 'feature_key', r.feature_key, 'kind', r.kind, 'title', r.title,
               'stage', r.stage, 'status', r.status, 'reason', r.reason, 'created_at', r.created_at)
             order by r.created_at desc)
        from public.feature_requests r where r.church_id = p_church), '[]'::jsonb)
      else '[]'::jsonb end);
end;
$$;

-- An organisation's defaults and policies, what its churches may change,
-- and requests waiting for it. Organisation admins only.
create or replace function public.domain_features(p_domain uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
begin
  if not public.fn_is_domain_admin(p_domain) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  return jsonb_build_object(
    'freedoms', coalesce((select church_freedoms from public.domain_church_config where domain_id = p_domain),
                         '{"own_words": true, "guest_access": true, "branding": true}'::jsonb),
    'features', coalesce((
      select jsonb_agg(jsonb_build_object(
               'key', f.key, 'name_en', f.name_en, 'name_sw', f.name_sw,
               'description_en', f.description_en, 'description_sw', f.description_sw,
               'icon', f.icon, 'category', f.category, 'editions', to_jsonb(f.editions),
               'available', coalesce(f.category = 'standard' or f.owner_domain_id = p_domain
                 or exists (select 1 from public.feature_access a where a.feature_key = f.key
                             and a.church_id is null and (a.domain_id is null or a.domain_id = p_domain)), false),
               'enabled', coalesce(s.enabled, f.default_on),
               'policy', coalesce(s.policy, 'church_decides'))
             order by f.sort_order, f.key)
        from public.features f
        left join public.feature_settings s
          on s.feature_key = f.key and s.domain_id = p_domain and s.church_id is null
       where f.category = 'standard' or f.is_listed or f.owner_domain_id = p_domain
          or exists (select 1 from public.feature_access a where a.feature_key = f.key
                      and a.church_id is null and (a.domain_id is null or a.domain_id = p_domain))),
      '[]'::jsonb),
    'requests', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', r.id, 'feature_key', r.feature_key, 'kind', r.kind, 'title', r.title,
               'details', r.details, 'stage', r.stage, 'status', r.status, 'reason', r.reason,
               'church_id', r.church_id, 'church_name', u.name, 'created_at', r.created_at)
             order by (r.status = 'pending') desc, r.created_at desc)
        from public.feature_requests r
        left join public.churches c on c.id = r.church_id
        left join public.org_units u on u.id = c.unit_id
       where r.domain_id = p_domain), '[]'::jsonb));
end;
$$;

-- ─── Changing settings ──────────────────────────────────────────────────────
create or replace function public.set_church_feature(p_church uuid, p_feature text, p_enabled boolean)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  v_domain uuid;
  f jsonb;
begin
  if not (public.fn_is_church_admin(p_church) or exists (
            select 1 from public.memberships where church_id = p_church
               and user_id = public.current_person_id() and is_admin and status in ('unverified', 'verified'))) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  select domain_id into v_domain from public.churches where id = p_church;
  select x into f from jsonb_array_elements(public.fn_church_features(p_church)) x where x ->> 'key' = p_feature;
  if f is null or not (f ->> 'available')::boolean then
    raise exception 'feature_not_available' using errcode = '22023';
  end if;
  if f ->> 'controlled_by' <> 'church' then
    raise exception 'feature_locked' using errcode = '42501';
  end if;
  insert into public.feature_settings (feature_key, domain_id, church_id, enabled, updated_by)
  values (p_feature, v_domain, p_church, p_enabled, public.current_person_id())
  on conflict (feature_key, domain_id, church_id)
  do update set enabled = excluded.enabled, updated_by = excluded.updated_by, updated_at = now();
  perform public.fn_audit('feature_set', 'churches', p_church,
                          jsonb_build_object('feature', p_feature, 'enabled', p_enabled));
  return public.church_features(p_church);
end;
$$;

create or replace function public.set_domain_feature(p_domain uuid, p_feature text, p_enabled boolean,
                                                     p_policy text default 'church_decides')
returns jsonb language plpgsql security definer set search_path = public as $$
begin
  if not public.fn_is_domain_admin(p_domain) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_policy not in ('church_decides', 'always_on', 'always_off') then
    raise exception 'unknown_policy' using errcode = '22023';
  end if;
  if not exists (
       select 1 from public.features f where f.key = p_feature
          and (f.category = 'standard' or f.owner_domain_id = p_domain
               or exists (select 1 from public.feature_access a where a.feature_key = f.key
                           and a.church_id is null and (a.domain_id is null or a.domain_id = p_domain)))) then
    raise exception 'feature_not_available' using errcode = '22023';
  end if;
  insert into public.feature_settings (feature_key, domain_id, church_id, enabled, policy, updated_by)
  values (p_feature, p_domain, null, case p_policy when 'always_on' then true when 'always_off' then false
                                           else p_enabled end,
          p_policy, public.current_person_id())
  on conflict (feature_key, domain_id, church_id)
  do update set enabled = excluded.enabled, policy = excluded.policy,
                updated_by = excluded.updated_by, updated_at = now();
  perform public.fn_audit('feature_policy_set', 'domains', p_domain,
                          jsonb_build_object('feature', p_feature, 'enabled', p_enabled, 'policy', p_policy));
  return public.domain_features(p_domain);
end;
$$;

create or replace function public.set_church_freedoms(p_domain uuid, p jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  v jsonb := '{}'::jsonb;
  k text;
begin
  if not public.fn_is_domain_admin(p_domain) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  foreach k in array array['own_words', 'guest_access', 'branding'] loop
    if p ? k then v := v || jsonb_build_object(k, (p ->> k)::boolean); end if;
  end loop;
  insert into public.domain_church_config (domain_id, church_freedoms)
  values (p_domain, '{"own_words": true, "guest_access": true, "branding": true}'::jsonb || v)
  on conflict (domain_id) do update
    set church_freedoms = public.domain_church_config.church_freedoms || v, updated_at = now();
  perform public.fn_audit('church_freedoms_set', 'domains', p_domain, v);
  return public.domain_features(p_domain);
end;
$$;

-- ─── Requests ───────────────────────────────────────────────────────────────
-- A church admin asks for a module: to unlock one its organisation locked,
-- for access to a special one, or (no feature) for something new.
create or replace function public.request_feature(p_church uuid, p_feature text default null,
                                                  p_title text default null, p_details text default null)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  v_domain uuid;
  v_kind text;
  v_stage text;
  v_org_kind text;
  f jsonb;
  v_id uuid;
begin
  if not (public.fn_is_church_admin(p_church) or exists (
            select 1 from public.memberships where church_id = p_church
               and user_id = public.current_person_id() and is_admin and status in ('unverified', 'verified'))) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  select c.domain_id, d.kind into v_domain, v_org_kind
    from public.churches c join public.domains d on d.id = c.domain_id where c.id = p_church;

  if p_feature is null then
    if btrim(coalesce(p_title, '')) = '' then
      raise exception 'title_required' using errcode = '22023';
    end if;
    v_kind := 'new';
  else
    select x into f from jsonb_array_elements(public.fn_church_features(p_church)) x
     where x ->> 'key' = p_feature;
    if f is null then
      raise exception 'feature_not_found' using errcode = '22023';
    elsif not (f ->> 'available')::boolean then
      v_kind := 'access';
    elsif f ->> 'controlled_by' = 'organisation' then
      v_kind := 'unlock';
    else
      raise exception 'nothing_to_request' using errcode = '22023';
    end if;
  end if;

  -- Unlocks are the organisation's call. Special and new modules go to the
  -- denomination first; an independent church or ministry asks ChurchFleva.
  v_stage := case when v_kind = 'unlock' or v_org_kind = 'denomination' then 'domain' else 'platform' end;

  insert into public.feature_requests (feature_key, kind, title, details, domain_id, church_id,
                                       requested_by, stage)
  values (p_feature, v_kind, nullif(btrim(coalesce(p_title, '')), ''), nullif(btrim(coalesce(p_details, '')), ''),
          v_domain, p_church, public.current_person_id(), v_stage)
  returning id into v_id;
  perform public.fn_audit('feature_requested', 'churches', p_church,
                          jsonb_build_object('feature', p_feature, 'kind', v_kind, 'title', p_title));
  return v_id;
exception when unique_violation then
  raise exception 'already_requested' using errcode = '23505';
end;
$$;

-- An organisation admin asks ChurchFleva for a module for all its churches.
create or replace function public.request_feature_for_domain(p_domain uuid, p_feature text default null,
                                                             p_title text default null, p_details text default null)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  v_id uuid;
begin
  if not public.fn_is_domain_admin(p_domain) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_feature is null and btrim(coalesce(p_title, '')) = '' then
    raise exception 'title_required' using errcode = '22023';
  end if;
  insert into public.feature_requests (feature_key, kind, title, details, domain_id, requested_by, stage)
  values (p_feature, case when p_feature is null then 'new' else 'access' end,
          nullif(btrim(coalesce(p_title, '')), ''), nullif(btrim(coalesce(p_details, '')), ''),
          p_domain, public.current_person_id(), 'platform')
  returning id into v_id;
  perform public.fn_audit('feature_requested', 'domains', p_domain,
                          jsonb_build_object('feature', p_feature, 'title', p_title));
  return v_id;
exception when unique_violation then
  raise exception 'already_requested' using errcode = '23505';
end;
$$;

-- The organisation decides unlocks, and passes special or new requests on
-- to ChurchFleva; ChurchFleva grants access (or takes a new module on).
create or replace function public.decide_feature_request(p_request uuid, p_approve boolean, p_reason text default null)
returns void language plpgsql security definer set search_path = public as $$
declare
  r public.feature_requests%rowtype;
begin
  select * into r from public.feature_requests where id = p_request for update;
  if not found or r.status <> 'pending' then
    raise exception 'not_pending' using errcode = '22023';
  end if;

  if r.stage = 'domain' then
    if not public.fn_is_domain_admin(r.domain_id) then
      raise exception 'not_allowed' using errcode = '42501';
    end if;
    if not p_approve then
      update public.feature_requests set status = 'declined', decided_by = public.current_person_id(),
             decided_at = now(), reason = p_reason where id = r.id;
    elsif r.kind = 'unlock' then
      insert into public.feature_settings (feature_key, domain_id, church_id, enabled, domain_exception, updated_by)
      values (r.feature_key, r.domain_id, r.church_id, true, true, public.current_person_id())
      on conflict (feature_key, domain_id, church_id)
      do update set enabled = true, domain_exception = true,
                    updated_by = excluded.updated_by, updated_at = now();
      update public.feature_requests set status = 'approved', decided_by = public.current_person_id(),
             decided_at = now(), reason = p_reason where id = r.id;
    else
      -- Supported by the denomination: on to ChurchFleva.
      update public.feature_requests set stage = 'platform', forwarded_by = public.current_person_id(),
             reason = p_reason where id = r.id;
    end if;
  else
    if not public.fn_is_platform_admin() then
      raise exception 'not_allowed' using errcode = '42501';
    end if;
    if p_approve and r.kind = 'access' then
      insert into public.feature_access (feature_key, domain_id, church_id, granted_by, note)
      values (r.feature_key, case when r.church_id is null then r.domain_id end, r.church_id,
              public.current_person_id(), p_reason)
      on conflict do nothing;
    end if;
    -- An approved "new" request is taken on by the ChurchFleva team; the
    -- module is added to the catalogue with this organisation as its owner.
    update public.feature_requests
       set status = case when p_approve then 'approved' else 'declined' end,
           decided_by = public.current_person_id(), decided_at = now(), reason = p_reason
     where id = r.id;
  end if;
  perform public.fn_audit(case when p_approve then 'feature_request_approved' else 'feature_request_declined' end,
                          'feature_requests', r.id, jsonb_build_object('stage', r.stage, 'reason', p_reason));
end;
$$;

-- ChurchFleva opens a special module to an organisation, a church, or
-- (both null) everyone.
create or replace function public.grant_feature_access(p_feature text, p_domain uuid default null,
                                                       p_church uuid default null, p_note text default null)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.fn_is_platform_admin() then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  insert into public.feature_access (feature_key, domain_id, church_id, granted_by, note)
  values (p_feature, p_domain, p_church, public.current_person_id(), p_note)
  on conflict do nothing;
  perform public.fn_audit('feature_access_granted', 'features', null,
                          jsonb_build_object('feature', p_feature, 'domain', p_domain, 'church', p_church));
end;
$$;

-- Requests waiting for ChurchFleva.
create or replace function public.platform_feature_requests()
returns jsonb language plpgsql stable security definer set search_path = public as $$
begin
  if not public.fn_is_platform_admin() then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object(
             'id', r.id, 'feature_key', r.feature_key, 'kind', r.kind, 'title', r.title,
             'details', r.details, 'domain', d.short_name, 'church_id', r.church_id,
             'church_name', u.name, 'created_at', r.created_at) order by r.created_at)
      from public.feature_requests r
      join public.domains d on d.id = r.domain_id
      left join public.churches c on c.id = r.church_id
      left join public.org_units u on u.id = c.unit_id
     where r.stage = 'platform' and r.status = 'pending'), '[]'::jsonb);
end;
$$;

-- ─── The member's own church carries its modules ────────────────────────────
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
    -- {"sermons": true, "forum": false, ...}
    'modules', case when p_with_options then (
      select coalesce(jsonb_object_agg(x ->> 'key', (x ->> 'enabled')::boolean), '{}'::jsonb)
        from jsonb_array_elements(public.fn_church_features(c.id)) x) end,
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

-- ─── Grants ─────────────────────────────────────────────────────────────────
revoke execute on function public.fn_is_platform_admin() from public, anon;
revoke execute on function public.fn_church_features(uuid) from public, anon, authenticated;
revoke execute on function public.fn_church_json(uuid, boolean) from public, anon, authenticated;
revoke execute on function public.church_features(uuid), public.domain_features(uuid),
  public.set_church_feature(uuid, text, boolean), public.set_domain_feature(uuid, text, boolean, text),
  public.set_church_freedoms(uuid, jsonb), public.request_feature(uuid, text, text, text),
  public.request_feature_for_domain(uuid, text, text, text), public.decide_feature_request(uuid, boolean, text),
  public.grant_feature_access(text, uuid, uuid, text), public.platform_feature_requests()
  from public, anon;
grant execute on function public.church_features(uuid) to anon, authenticated;
grant execute on function public.fn_is_platform_admin(), public.domain_features(uuid),
  public.set_church_feature(uuid, text, boolean), public.set_domain_feature(uuid, text, boolean, text),
  public.set_church_freedoms(uuid, jsonb), public.request_feature(uuid, text, text, text),
  public.request_feature_for_domain(uuid, text, text, text), public.decide_feature_request(uuid, boolean, text),
  public.grant_feature_access(text, uuid, uuid, text), public.platform_feature_requests()
  to authenticated;

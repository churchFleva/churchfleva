-- What churches may change for themselves now takes effect
-- (docs/modules.md, "What churches may change"). When an organisation turns
-- a freedom off, its churches' own choice is ignored wherever it is read:
--   own_words    a church's own words (org_terms rows for the church);
--   branding     the church's own logo or photo;
--   guest_access the church's own guest setting (org_units.allow_guest).
-- Editors for these check fn_church_may before saving.

create or replace function public.fn_church_may(p_church uuid, p_freedom text)
returns boolean language sql stable security definer set search_path = public as $$
  select coalesce((cfg.church_freedoms ->> p_freedom)::boolean, true)
    from public.churches c
    left join public.domain_church_config cfg on cfg.domain_id = c.domain_id
   where c.id = p_church;
$$;

-- Guests may browse a church when its organisation allows guests and, if
-- churches choose for themselves, the church does too.
create or replace function public.fn_church_allows_guests(p_church uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select d.allow_guest
         and (not public.fn_church_may(c.id, 'guest_access') or u.allow_guest)
    from public.churches c
    join public.org_units u on u.id = c.unit_id
    join public.domains d on d.id = c.domain_id
   where c.id = p_church;
$$;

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
       and public.fn_church_may(p_church, 'own_words')
  )
  select coalesce(jsonb_object_agg(term, jsonb_strip_nulls(jsonb_build_object(
           'en_one', en_one, 'en_many', en_many, 'sw_one', sw_one,
           'sw_many', sw_many, 'sw_your', sw_your))), '{}'::jsonb)
    from (select distinct on (term) * from rows order by term, rank desc) best;
$$;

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
    'allow_guest', public.fn_church_allows_guests(c.id),
    -- The church's own picture only if its organisation lets churches
    -- choose one; otherwise the organisation's logo (or initials).
    'photo_url', case when public.fn_church_may(c.id, 'branding')
                      then coalesce(nullif(u.cover_image ->> 'url', ''), nullif(u.logo ->> 'url', ''),
                                    nullif(d.logo ->> 'url', ''))
                      else nullif(d.logo ->> 'url', '') end,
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
       and (not p_guest_only or (c.is_verified and public.fn_church_allows_guests(c.id)))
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


revoke execute on function public.fn_church_may(uuid, text), public.fn_church_allows_guests(uuid)
  from public, anon, authenticated;
revoke execute on function public.fn_church_json(uuid, boolean) from public, anon, authenticated;
revoke execute on function public.fn_terms(uuid, uuid) from public;
grant execute on function public.fn_terms(uuid, uuid) to anon, authenticated;

-- ─── Admin tools in the app (docs/modules.md, "Admin tools") ───────────────
-- What the signed-in person administers: their church, organisations, and
-- whether they are on the ChurchFleva team.
create or replace function public.my_admin_roles()
returns jsonb language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'platform', public.fn_is_platform_admin(),
    'church_ids', coalesce((
      select jsonb_agg(m.church_id) from public.memberships m
       where m.user_id = public.current_person_id() and m.is_admin
         and m.status in ('unverified', 'verified')), '[]'::jsonb),
    'domains', coalesce((
      select jsonb_agg(jsonb_build_object('id', d.id, 'short_name', coalesce(d.short_name, upper(d.slug)),
                                          'kind', d.kind) order by d.name)
        from public.domains d
       where d.is_active and exists (
         select 1 from public.org_unit_roles r join public.org_units u on u.id = r.unit_id
          where r.user_id = public.current_person_id() and r.is_active
            and (r.expires_at is null or r.expires_at > now())
            and r.role_category_id in (1, 2) and u.domain_id = d.id)), '[]'::jsonb));
$$;

-- Churches waiting for verification that the caller may decide: those of
-- organisations they administer, or all of them for the ChurchFleva team.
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
   where r.status = 'pending' and public.fn_is_domain_admin(c.domain_id);
$$;

-- Special modules and who may use them (ChurchFleva team only).
create or replace function public.special_features()
returns jsonb language plpgsql stable security definer set search_path = public as $$
begin
  if not public.fn_is_platform_admin() then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object(
             'key', f.key, 'name_en', f.name_en, 'name_sw', f.name_sw, 'icon', f.icon,
             'is_listed', f.is_listed,
             'owner', coalesce(od.short_name, ou.name),
             'access', coalesce((
               select jsonb_agg(coalesce(ad.short_name, au.name, 'Everyone'))
                 from public.feature_access a
                 left join public.domains ad on ad.id = a.domain_id
                 left join public.churches ac on ac.id = a.church_id
                 left join public.org_units au on au.id = ac.unit_id
                where a.feature_key = f.key), '[]'::jsonb)) order by f.sort_order, f.key)
      from public.features f
      left join public.domains od on od.id = f.owner_domain_id
      left join public.churches oc on oc.id = f.owner_church_id
      left join public.org_units ou on ou.id = oc.unit_id
     where f.category = 'special'), '[]'::jsonb);
end;
$$;

revoke execute on function public.my_admin_roles(), public.pending_church_requests(), public.special_features()
  from public, anon;
grant execute on function public.my_admin_roles(), public.pending_church_requests(), public.special_features()
  to authenticated;

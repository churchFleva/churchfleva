-- The Directory (docs/directory.md): an organisation's tree from the top down
-- to each church, the leaders at every level, a church's members, and each
-- person's profile.
--
-- Rules:
--   * Levels above a church show their leaders, never a member list.
--   * A church's member list is for its verified members and its admins
--     (and its organisation's admins).
--   * Every personal detail follows its owner's privacy setting for that
--     field (user_privacy_settings; no row means 'members'). A detail the
--     viewer may not see is never sent to the app.
--   * Leaders are public figures in their organisation: anyone signed in can
--     open a leader's profile, but their details still follow their
--     privacy settings.

-- ─── Helpers ────────────────────────────────────────────────────────────────

create or replace function public.fn_person_name(p_person uuid)
returns text language sql stable security definer set search_path = public as $$
  select coalesce(nullif(btrim(p.official_full_name), ''),
                  nullif(btrim(p.display_name), ''),
                  btrim(concat_ws(' ', p.first_name, p.surname)))
    from public.users p where p.id = p_person;
$$;

-- The caller is a verified member of this church.
create or replace function public.fn_is_church_member(p_church uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.memberships m
                  where m.church_id = p_church and m.user_id = public.current_person_id()
                    and m.status = 'verified');
$$;

-- The caller leads something in this church: a leadership title there, or a
-- department, group or cell of it.
create or replace function public.fn_is_church_leader(p_church uuid)
returns boolean language sql stable security definer set search_path = public as $$
  with c as (select id, unit_id from public.churches where id = p_church),
       me as (select public.current_person_id() as id)
  select exists (select 1 from public.leadership_assignments a, c, me
                  where a.unit_id = c.unit_id and a.user_id = me.id and a.is_current)
      or exists (select 1 from public.departments x, c, me
                  where x.unit_id = c.unit_id and x.leader_id = me.id and x.is_active)
      or exists (select 1 from public.groups x, c, me
                  where x.unit_id = c.unit_id and x.leader_id = me.id and x.is_active)
      or exists (select 1 from public.cells x, me
                  where x.church_id = p_church and x.leader_id = me.id and x.is_active);
$$;

-- The caller is this church's Senior Pastor: they hold the organisation's
-- first pastoral position (the lowest sort order in "Pastoral — positions")
-- at this church.
create or replace function public.fn_is_senior_pastor(p_church uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.churches c
      join public.leadership_assignments a on a.unit_id = c.unit_id and a.is_current
      join public.leadership_titles t on t.id = a.title_id
     where c.id = p_church and a.user_id = public.current_person_id()
       and t.id = (select t2.id from public.leadership_titles t2
                    join public.platform_role_categories pc on pc.id = t2.platform_category_id
                   where t2.domain_id = c.domain_id and pc.code = 'pastoral_position'
                   order by t2.sort_order nulls last, t2.title limit 1));
$$;

-- The church a person belongs to (their verified membership, else the
-- church on their record).
create or replace function public.fn_person_church(p_person uuid)
returns uuid language sql stable security definer set search_path = public as $$
  select coalesce(
    (select m.church_id from public.memberships m
      where m.user_id = p_person and m.status = 'verified' order by m.updated_at desc limit 1),
    (select church_id from public.users where id = p_person));
$$;

-- Whether the caller may see one of a person's details (privacy_fields.code).
create or replace function public.fn_may_see(p_owner uuid, p_field text)
returns boolean language plpgsql stable security definer set search_path = public as $$
declare
  v_me uuid := public.current_person_id();
  v_level text;
  v_church uuid;
begin
  if auth.uid() is null then
    return false;
  end if;
  if v_me is not null and v_me = p_owner then
    return true;
  end if;
  select l.code into v_level
    from public.user_privacy_settings s
    join public.privacy_fields f on f.id = s.field_id
    join public.privacy_levels l on l.id = s.privacy_level_id
   where s.user_id = p_owner and f.code = p_field;
  v_level := coalesce(v_level, 'members');
  if v_level = 'public' then
    return true;
  elsif v_level = 'private' then
    return false;
  end if;
  v_church := public.fn_person_church(p_owner);
  if v_church is null then
    return false;
  end if;
  return case v_level
    when 'members' then public.fn_is_church_member(v_church) or public.fn_is_church_admin(v_church)
    when 'leaders' then public.fn_is_church_admin(v_church) or public.fn_is_church_leader(v_church)
    when 'senior_pastor' then public.fn_is_senior_pastor(v_church)
    else false end;
end;
$$;

-- A person is a leader somewhere: anyone signed in may open their profile.
create or replace function public.fn_is_leader(p_person uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.leadership_assignments where user_id = p_person and is_current)
      or exists (select 1 from public.departments where leader_id = p_person and is_active)
      or exists (select 1 from public.groups where leader_id = p_person and is_active)
      or exists (select 1 from public.cells where leader_id = p_person and is_active);
$$;

-- The leadership of a unit (a level node or a church), in title order.
create or replace function public.fn_unit_leaders(p_unit uuid)
returns jsonb language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(jsonb_build_object(
           'person_id', a.user_id,
           'name', coalesce(public.fn_person_name(a.user_id), o.full_name),
           'title', t.title,
           'title_sw', coalesce(t.title_sw, t.title),
           'category', pc.code,
           'avatar', p.avatar ->> 'url',
           'external', a.user_id is null)
         order by t.sort_order nulls last, t.title, coalesce(public.fn_person_name(a.user_id), o.full_name)), '[]'::jsonb)
    from public.leadership_assignments a
    join public.leadership_titles t on t.id = a.title_id
    left join public.platform_role_categories pc on pc.id = t.platform_category_id
    left join public.users p on p.id = a.user_id
    left join public.external_officers o on o.id = a.external_officer_id
   where a.unit_id = p_unit and a.is_current;
$$;

-- ─── Reading the directory ──────────────────────────────────────────────────

-- Where the caller starts: their church, its organisation's top unit, and
-- whether they may see their church's members.
create or replace function public.directory_home()
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_me uuid := public.current_person_id();
  v_church uuid;
  v_domain uuid;
  v_unit uuid;
begin
  if auth.uid() is null then
    raise exception 'not_signed_in' using errcode = '28000';
  end if;
  v_church := public.fn_person_church(v_me);
  select coalesce(c.domain_id, p.domain_id), c.unit_id into v_domain, v_unit
    from public.users p left join public.churches c on c.id = v_church
   where p.id = v_me;
  return jsonb_build_object(
    'church_id', v_church,
    'church_unit_id', v_unit,
    'church_name', (select name from public.org_units where id = v_unit),
    'domain_id', v_domain,
    'top_unit_id', (select u.id from public.org_units u join public.org_levels l on l.id = u.level_id
                     where u.domain_id = v_domain and u.is_active
                     order by l.level_num, u.created_at limit 1),
    'can_see_members', v_church is not null
                       and (public.fn_is_church_member(v_church) or public.fn_is_church_admin(v_church)));
end;
$$;

-- One node of the tree: its path from the top, its leaders, and either its
-- children (with how many churches each holds) or, for a church, its
-- profile, departments, groups and cells.
create or replace function public.directory_unit(p_unit uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  u public.org_units%rowtype;
  v_church uuid;
  v_member boolean;
begin
  if auth.uid() is null then
    raise exception 'not_signed_in' using errcode = '28000';
  end if;
  select * into u from public.org_units where id = p_unit and is_active;
  if not found then
    raise exception 'not_found' using errcode = '22023';
  end if;
  select id into v_church from public.churches where unit_id = p_unit;
  if v_church is not null and not exists (select 1 from public.churches where id = v_church and is_verified)
     and not public.fn_is_church_admin(v_church) and not public.fn_is_church_member(v_church) then
    raise exception 'not_found' using errcode = '22023';
  end if;
  v_member := v_church is not null
              and (public.fn_is_church_member(v_church) or public.fn_is_church_admin(v_church));

  return jsonb_build_object(
    'unit', jsonb_build_object(
      'id', u.id, 'name', u.name,
      'level', (select label from public.org_levels where id = u.level_id),
      'level_sw', (select coalesce(label_sw, label) from public.org_levels where id = u.level_id),
      'organisation', (select coalesce(short_name, upper(slug)) from public.domains where id = u.domain_id),
      'church_id', v_church),
    'path', coalesce((
      with recursive up as (
        select x.id, x.parent_unit_id, x.name, x.level_id, 0 as depth
          from public.org_units x where x.id = u.parent_unit_id
        union all
        select x.id, x.parent_unit_id, x.name, x.level_id, up.depth + 1
          from up join public.org_units x on x.id = up.parent_unit_id where up.depth < 12)
      select jsonb_agg(jsonb_build_object('id', up.id, 'name', up.name,
                                          'level', (select label from public.org_levels where id = up.level_id))
                       order by up.depth desc)
        from up), '[]'::jsonb),
    'leaders', public.fn_unit_leaders(p_unit),
    'children', case when v_church is null then coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', x.id, 'name', x.name,
               'level', l.label,
               'church_id', xc.id,
               'city', coalesce(xc.city, ''),
               'senior_pastor', coalesce(
                 (select public.fn_person_name(a.user_id) from public.leadership_assignments a
                    join public.leadership_titles t on t.id = a.title_id
                    join public.platform_role_categories pc on pc.id = t.platform_category_id
                   where a.unit_id = x.id and a.is_current and pc.code = 'pastoral_position'
                   order by t.sort_order nulls last limit 1),
                 xc.senior_pastor_name, ''),
               'churches', (
                 with recursive down as (
                   select x.id as id, 0 as depth
                   union all
                   select c2.id, down.depth + 1 from down
                     join public.org_units c2 on c2.parent_unit_id = down.id and c2.is_active
                    where down.depth < 12)
                 select count(*) from down join public.churches ch on ch.unit_id = down.id
                  where ch.is_verified))
             order by xc.id is not null, x.name)
        from public.org_units x
        join public.org_levels l on l.id = x.level_id
        left join public.churches xc on xc.unit_id = x.id
       where x.parent_unit_id = p_unit and x.is_active
         and (xc.id is null or xc.is_verified)), '[]'::jsonb) end,
    'church', case when v_church is not null then
      public.fn_church_json(v_church) || jsonb_build_object(
        'about', coalesce((select about from public.churches where id = v_church), ''),
        'email', coalesce((select email from public.churches where id = v_church), ''),
        'website', coalesce((select website from public.churches where id = v_church), ''),
        'is_member', public.fn_is_church_member(v_church),
        'can_see_members', v_member,
        'my_status', (select m.status from public.memberships m
                       where m.church_id = v_church and m.user_id = public.current_person_id())) end,
    'departments', case when v_church is not null then coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', x.id, 'name', x.name, 'name_sw', coalesce(x.name_sw, x.name),
               'leaders', coalesce((
                 select jsonb_agg(jsonb_build_object('person_id', q.user_id, 'name', public.fn_person_name(q.user_id),
                                                     'role', q.role) order by q.ord, public.fn_person_name(q.user_id))
                   from (select x.leader_id as user_id, 'Leader' as role, 0 as ord where x.leader_id is not null
                         union
                         select dm.user_id, initcap(dm.role), 1 from public.department_members dm
                          where dm.department_id = x.id and coalesce(dm.role, 'member') <> 'member'
                            and dm.user_id is distinct from x.leader_id) q), '[]'::jsonb),
               'members', (select count(*) from public.department_members dm where dm.department_id = x.id))
             order by x.name)
        from public.departments x where x.unit_id = p_unit and x.is_active), '[]'::jsonb) end,
    'groups', case when v_church is not null then coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', x.id, 'name', x.name, 'name_sw', coalesce(x.name_sw, x.name),
               'leaders', case when x.leader_id is null then '[]'::jsonb else jsonb_build_array(
                 jsonb_build_object('person_id', x.leader_id, 'name', public.fn_person_name(x.leader_id),
                                    'role', 'Leader')) end,
               'members', (select count(*) from public.group_members gm where gm.group_id = x.id))
             order by x.name)
        from public.groups x where x.unit_id = p_unit and x.is_active), '[]'::jsonb) end,
    'cells', case when v_church is not null then coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', x.id, 'name', x.name,
               'zone', (select z.name from public.zones z where z.id = x.zone_id),
               'schedule', coalesce(x.meeting_schedule, ''),
               -- Where a cell meets is somebody's home: members only.
               'address', case when v_member then coalesce(x.meeting_address, '') else '' end,
               'leaders', case when x.leader_id is null then '[]'::jsonb else jsonb_build_array(
                 jsonb_build_object('person_id', x.leader_id, 'name', public.fn_person_name(x.leader_id),
                                    'role', 'Leader')) end,
               'members', (select count(*) from public.cell_members cm where cm.cell_id = x.id))
             order by x.name)
        from public.cells x where x.church_id = v_church and x.is_active), '[]'::jsonb) end);
end;
$$;

-- A church's verified members, A to Z, with their titles there. For the
-- church's members and admins.
create or replace function public.directory_members(p_church uuid, p_search text default null)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_q text := nullif(btrim(coalesce(p_search, '')), '');
begin
  if not (public.fn_is_church_member(p_church) or public.fn_is_church_admin(p_church)) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  return coalesce((
    select jsonb_agg(x order by x ->> 'name')
      from (
        select jsonb_build_object(
                 'person_id', p.id,
                 'name', public.fn_person_name(p.id),
                 'avatar', p.avatar ->> 'url',
                 'is_admin', m.is_admin,
                 'is_me', p.id = public.current_person_id(),
                 'titles', coalesce((
                   select jsonb_agg(t.title order by t.sort_order nulls last)
                     from public.leadership_assignments a
                     join public.leadership_titles t on t.id = a.title_id
                    where a.user_id = p.id and a.is_current and a.unit_id = c.unit_id), '[]'::jsonb)) as x
          from public.memberships m
          join public.users p on p.id = m.user_id
          join public.churches c on c.id = m.church_id
         where m.church_id = p_church and m.status = 'verified'
           and (v_q is null
                or public.fn_person_name(p.id) ilike '%' || v_q || '%'
                or coalesce(p.preferred_name, '') ilike '%' || v_q || '%')
         limit 500) y), '[]'::jsonb);
end;
$$;

-- A person's profile, with only the details the caller may see.
create or replace function public.directory_person(p_person uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  p public.users%rowtype;
  v_me uuid := public.current_person_id();
  v_church uuid;
  v_same boolean;
  v_hidden int := 0;
  v_out jsonb;
  v_birthday text;
begin
  if auth.uid() is null then
    raise exception 'not_signed_in' using errcode = '28000';
  end if;
  select * into p from public.users where id = p_person;
  if not found then
    raise exception 'not_found' using errcode = '22023';
  end if;
  v_church := public.fn_person_church(p_person);
  v_same := v_church is not null
            and (public.fn_is_church_member(v_church) or public.fn_is_church_admin(v_church));
  if not (v_me = p_person or v_same or public.fn_is_leader(p_person)) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;

  if p.date_of_birth is not null then
    v_birthday := to_char(p.date_of_birth, 'FMDD') || ' '
                  || (array['January','February','March','April','May','June','July','August',
                            'September','October','November','December'])[extract(month from p.date_of_birth)];
  end if;

  v_out := jsonb_build_object(
    'id', p.id,
    'name', public.fn_person_name(p.id),
    'avatar', p.avatar ->> 'url',
    'bio', case when v_same or v_me = p.id then coalesce(p.bio, '') else '' end,
    'is_me', v_me = p.id,
    'church', (select jsonb_build_object('id', c.id, 'unit_id', c.unit_id, 'name', u.name)
                 from public.churches c join public.org_units u on u.id = c.unit_id where c.id = v_church),
    'titles', coalesce((
      select jsonb_agg(jsonb_build_object('title', t.title, 'title_sw', coalesce(t.title_sw, t.title),
                                          'unit_id', u.id, 'unit', u.name)
                       order by l.level_num, t.sort_order nulls last)
        from public.leadership_assignments a
        join public.leadership_titles t on t.id = a.title_id
        join public.org_units u on u.id = a.unit_id
        join public.org_levels l on l.id = u.level_id
       where a.user_id = p.id and a.is_current), '[]'::jsonb),
    'leads', coalesce((
      select jsonb_agg(z order by z) from (
        select x.name || ' (' || 'department' || ')' as z from public.departments x where x.leader_id = p.id and x.is_active
        union all select x.name || ' (' || 'group' || ')' from public.groups x where x.leader_id = p.id and x.is_active
        union all select x.name || ' (' || 'cell' || ')' from public.cells x where x.leader_id = p.id and x.is_active) q),
      '[]'::jsonb),
    -- Which departments, groups and cell they belong to: their own church only.
    'belongs_to', case when v_same or v_me = p.id then coalesce((
      select jsonb_agg(z order by z) from (
        select x.name as z from public.department_members dm join public.departments x on x.id = dm.department_id
         where dm.user_id = p.id and x.is_active
        union select x.name from public.group_members gm join public.groups x on x.id = gm.group_id
         where gm.user_id = p.id and x.is_active
        union select x.name from public.cell_members cm join public.cells x on x.id = cm.cell_id
         where cm.user_id = p.id and x.is_active) q), '[]'::jsonb) else '[]'::jsonb end);

  -- Each detail, if they have it and the caller may see it.
  if nullif(p.phone, '') is not null then
    if public.fn_may_see(p.id, 'phone') then
      v_out := v_out || jsonb_build_object('phone', p.phone,
                                           'whatsapp', coalesce(nullif(p.whatsapp, ''), p.phone));
    else v_hidden := v_hidden + 1; end if;
  end if;
  if nullif(p.email, '') is not null then
    if public.fn_may_see(p.id, 'email') then
      v_out := v_out || jsonb_build_object('email', p.email);
    else v_hidden := v_hidden + 1; end if;
  end if;
  if v_birthday is not null then
    if public.fn_may_see(p.id, 'date_of_birth') then
      v_out := v_out || jsonb_build_object('birthday', v_birthday);
    else v_hidden := v_hidden + 1; end if;
  end if;
  if coalesce(nullif(p.home_area, ''), nullif(p.city, '')) is not null then
    if public.fn_may_see(p.id, 'address') then
      v_out := v_out || jsonb_build_object('area', concat_ws(', ', nullif(p.home_area, ''), nullif(p.city, '')));
    else v_hidden := v_hidden + 1; end if;
  end if;
  if coalesce(p.social_instagram, p.social_facebook, p.social_tiktok, p.social_x, p.social_youtube) is not null then
    if public.fn_may_see(p.id, 'social_links') then
      v_out := v_out || jsonb_build_object('socials', jsonb_strip_nulls(jsonb_build_object(
        'instagram', nullif(p.social_instagram, ''), 'facebook', nullif(p.social_facebook, ''),
        'tiktok', nullif(p.social_tiktok, ''), 'x', nullif(p.social_x, ''),
        'youtube', nullif(p.social_youtube, ''))));
    else v_hidden := v_hidden + 1; end if;
  end if;
  if exists (select 1 from public.family_members fm where fm.user_id = p.id) then
    if public.fn_may_see(p.id, 'family') then
      v_out := v_out || jsonb_build_object('family', coalesce((
        select jsonb_agg(jsonb_build_object(
                 'person_id', o.user_id,
                 'name', coalesce(public.fn_person_name(o.user_id), o.full_name),
                 'relationship', o.relationship_type) order by o.is_head desc, o.full_name)
          from public.family_members me
          join public.family_members o on o.family_id = me.family_id and o.id <> me.id
         where me.user_id = p.id), '[]'::jsonb));
    else v_hidden := v_hidden + 1; end if;
  end if;
  return v_out || jsonb_build_object('hidden', v_hidden);
end;
$$;

-- ─── Grants ─────────────────────────────────────────────────────────────────
revoke execute on function public.fn_person_name(uuid), public.fn_is_church_member(uuid),
  public.fn_is_church_leader(uuid), public.fn_is_senior_pastor(uuid), public.fn_person_church(uuid),
  public.fn_may_see(uuid, text), public.fn_is_leader(uuid), public.fn_unit_leaders(uuid)
  from public, anon, authenticated;
revoke execute on function public.directory_home(), public.directory_unit(uuid),
  public.directory_members(uuid, text), public.directory_person(uuid) from public, anon;
grant execute on function public.directory_home(), public.directory_unit(uuid),
  public.directory_members(uuid, text), public.directory_person(uuid) to authenticated;

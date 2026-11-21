-- Teams at every level (docs/teams.md): departments, groups and cells, with
-- ministries that run across levels, and each team's own joining rules.
--
--   * A department or group can belong to any unit: national, a province, a
--     church. A cell belongs to a church.
--   * An organisation defines its ministries once (Youth, Women, Worship…).
--     A unit's department or group can be linked to one, which connects
--     National Youth, Dar es Salaam Youth and Boko Youth.
--   * Each team says whether members can join themselves, whether its
--     leaders approve each request, and whether members can leave
--     themselves (on by default).
--   * Who can be in a team: verified members of a church at or below the
--     team's unit.
--   * Who manages a team: the unit's admins (church admins for a church's
--     teams; organisation and unit admins above), its leader and officers,
--     and whoever created it.

-- ─── Ministries ─────────────────────────────────────────────────────────────

create table if not exists public.ministries (
  id uuid primary key default gen_random_uuid(),
  domain_id uuid not null references public.domains(id) on delete cascade,
  name text not null check (btrim(name) <> ''),
  name_sw text,
  kind text not null default 'department' check (kind in ('department', 'group')),
  description text,
  sort_order smallint,
  is_active boolean not null default true,
  created_by uuid references public.users(id) on delete set null,
  created_at timestamptz not null default now()
);
create unique index if not exists ministries_domain_name on public.ministries (domain_id, lower(name)) where is_active;
alter table public.ministries enable row level security;

-- ─── Teams: ministry, joining rules, meeting, who created it ────────────────

alter table public.departments
  add column if not exists ministry_id uuid references public.ministries(id) on delete set null,
  add column if not exists allow_self_join boolean not null default false,
  add column if not exists join_needs_approval boolean not null default true,
  add column if not exists allow_self_leave boolean not null default true,
  add column if not exists meeting_schedule text,
  add column if not exists meeting_place text,
  add column if not exists created_by uuid references public.users(id) on delete set null;
alter table public.groups
  add column if not exists ministry_id uuid references public.ministries(id) on delete set null,
  add column if not exists allow_self_join boolean not null default true,
  add column if not exists join_needs_approval boolean not null default true,
  add column if not exists allow_self_leave boolean not null default true,
  add column if not exists meeting_schedule text,
  add column if not exists meeting_place text,
  add column if not exists created_by uuid references public.users(id) on delete set null;
alter table public.cells
  add column if not exists description text,
  add column if not exists allow_self_join boolean not null default false,
  add column if not exists join_needs_approval boolean not null default true,
  add column if not exists allow_self_leave boolean not null default true,
  add column if not exists created_by uuid references public.users(id) on delete set null;

-- Requests to join a team that needs its leaders' approval.
create table if not exists public.team_join_requests (
  id uuid primary key default gen_random_uuid(),
  kind text not null check (kind in ('department', 'group', 'cell')),
  team_id uuid not null,
  user_id uuid not null references public.users(id) on delete cascade,
  status text not null default 'pending' check (status in ('pending', 'approved', 'declined', 'cancelled')),
  reason text,
  decided_by uuid references public.users(id) on delete set null,
  decided_at timestamptz,
  created_at timestamptz not null default now()
);
create unique index if not exists team_join_requests_pending
  on public.team_join_requests (kind, team_id, user_id) where status = 'pending';
alter table public.team_join_requests enable row level security;

-- ─── Helpers ────────────────────────────────────────────────────────────────

-- One team's facts, whatever its kind: unit, church (if a church's),
-- domain, name, leader, creator, rules. Null when not found or closed.
create or replace function public.fn_team(p_kind text, p_team uuid)
returns jsonb language sql stable security definer set search_path = public as $$
  select case p_kind
    when 'department' then (
      select jsonb_build_object('unit_id', d.unit_id, 'church_id', (select id from public.churches where unit_id = d.unit_id),
               'domain_id', u.domain_id, 'name', d.name, 'leader_id', d.leader_id, 'created_by', d.created_by,
               'ministry_id', d.ministry_id, 'self_join', d.allow_self_join, 'approval', d.join_needs_approval,
               'self_leave', d.allow_self_leave)
        from public.departments d join public.org_units u on u.id = d.unit_id where d.id = p_team and d.is_active)
    when 'group' then (
      select jsonb_build_object('unit_id', g.unit_id, 'church_id', (select id from public.churches where unit_id = g.unit_id),
               'domain_id', u.domain_id, 'name', g.name, 'leader_id', g.leader_id, 'created_by', g.created_by,
               'ministry_id', g.ministry_id, 'self_join', g.allow_self_join, 'approval', g.join_needs_approval,
               'self_leave', g.allow_self_leave)
        from public.groups g join public.org_units u on u.id = g.unit_id where g.id = p_team and g.is_active)
    when 'cell' then (
      select jsonb_build_object('unit_id', c.unit_id, 'church_id', x.church_id, 'domain_id', c.domain_id,
               'name', x.name, 'leader_id', x.leader_id, 'created_by', x.created_by, 'ministry_id', null,
               'self_join', x.allow_self_join, 'approval', x.join_needs_approval, 'self_leave', x.allow_self_leave)
        from public.cells x join public.churches c on c.id = x.church_id where x.id = p_team and x.is_active)
  end;
$$;

-- Whether a person is in a team.
create or replace function public.fn_team_has(p_kind text, p_team uuid, p_person uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select case p_kind
    when 'department' then exists (select 1 from public.department_members where department_id = p_team and user_id = p_person)
    when 'group' then exists (select 1 from public.group_members where group_id = p_team and user_id = p_person)
    when 'cell' then exists (select 1 from public.cell_members where cell_id = p_team and user_id = p_person)
    else false end;
$$;

-- A person is a verified member of a church at or below this unit.
create or replace function public.fn_person_in_unit(p_person uuid, p_unit uuid)
returns boolean language sql stable security definer set search_path = public as $$
  with recursive down as (
    select p_unit as id, 0 as depth
    union all
    select u.id, down.depth + 1 from down join public.org_units u on u.parent_unit_id = down.id where down.depth < 12)
  select exists (select 1 from public.memberships m join public.churches c on c.id = m.church_id
                  join down on down.id = c.unit_id
                 where m.user_id = p_person and m.status = 'verified');
$$;

-- The unit's admins: a church's admins, or organisation and unit admins.
create or replace function public.fn_is_unit_manager(p_unit uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select case when public.fn_unit_church(p_unit) is not null
              then public.fn_is_church_admin(public.fn_unit_church(p_unit))
              else public.fn_is_unit_admin(p_unit) end;
$$;

-- May manage a team: its unit's admins, its leader or officers, its creator.
create or replace function public.fn_may_manage_team(p_kind text, p_team uuid)
returns boolean language plpgsql stable security definer set search_path = public as $$
declare
  t jsonb := public.fn_team(p_kind, p_team);
  v_me uuid := public.current_person_id();
begin
  if t is null or v_me is null then
    return false;
  end if;
  -- coalesce: an empty leader or creator compares as unknown, which must
  -- count as no.
  return coalesce(public.fn_is_unit_manager((t ->> 'unit_id')::uuid), false)
      or coalesce((t ->> 'leader_id')::uuid = v_me, false)
      or coalesce((t ->> 'created_by')::uuid = v_me, false)
      or (p_kind = 'department' and exists (select 1 from public.department_members where department_id = p_team
                                               and user_id = v_me and role in ('chairman', 'vice', 'secretary', 'treasurer')))
      or (p_kind = 'group' and exists (select 1 from public.group_members where group_id = p_team
                                          and user_id = v_me and role in ('leader', 'vice', 'secretary', 'treasurer')));
end;
$$;

-- Puts someone in a team or takes them out (no checks; callers check).
create or replace function public.fn_team_put(p_kind text, p_team uuid, p_person uuid, p_in boolean)
returns void language plpgsql security definer set search_path = public as $$
declare
  v_church uuid;
begin
  if p_kind = 'department' then
    if p_in then
      insert into public.department_members (department_id, user_id, role) values (p_team, p_person, 'member') on conflict do nothing;
    else
      delete from public.department_members where department_id = p_team and user_id = p_person;
    end if;
  elsif p_kind = 'group' then
    if p_in then
      insert into public.group_members (group_id, user_id, role) values (p_team, p_person, 'member') on conflict do nothing;
    else
      delete from public.group_members where group_id = p_team and user_id = p_person;
    end if;
  else
    select church_id into v_church from public.cells where id = p_team;
    if p_in then
      -- One cell at a time (a cell's leader stays in their own).
      delete from public.cell_members cm using public.cells x
       where x.id = cm.cell_id and x.church_id = v_church and cm.user_id = p_person and cm.cell_id <> p_team
         and x.leader_id is distinct from p_person;
      insert into public.cell_members (cell_id, user_id, is_leader) values (p_team, p_person, false) on conflict do nothing;
    else
      delete from public.cell_members where cell_id = p_team and user_id = p_person;
    end if;
    update public.cells x set member_count = (select count(*) from public.cell_members where cell_id = x.id)
     where x.church_id = v_church;
  end if;
  update public.team_join_requests set status = 'cancelled'
   where kind = p_kind and team_id = p_team and user_id = p_person and status = 'pending' and not p_in;
end;
$$;

-- ─── Ministries ─────────────────────────────────────────────────────────────

create or replace function public.ministries_list(p_domain uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
begin
  if auth.uid() is null then
    raise exception 'not_signed_in' using errcode = '28000';
  end if;
  return jsonb_build_object(
    'can_edit', public.fn_is_domain_admin(p_domain),
    'ministries', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', m.id, 'name', m.name, 'name_sw', coalesce(m.name_sw, m.name), 'kind', m.kind,
               'description', coalesce(m.description, ''),
               'teams', (select count(*) from public.departments d where d.ministry_id = m.id and d.is_active)
                      + (select count(*) from public.groups g where g.ministry_id = m.id and g.is_active))
             order by m.sort_order nulls last, m.name)
        from public.ministries m where m.domain_id = p_domain and m.is_active), '[]'::jsonb));
end;
$$;

-- Adds or edits a ministry (the organisation's admins). p: id, name,
-- name_sw, kind (department or group), description.
create or replace function public.save_ministry(p_domain uuid, p jsonb)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  v_id uuid := nullif(p ->> 'id', '')::uuid;
  v_name text := btrim(coalesce(p ->> 'name', ''));
begin
  if not public.fn_is_domain_admin(p_domain) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if v_name = '' then
    raise exception 'name_required' using errcode = '22023';
  end if;
  if exists (select 1 from public.ministries where domain_id = p_domain and is_active and lower(name) = lower(v_name)
               and id is distinct from v_id) then
    raise exception 'name_taken' using errcode = '23505';
  end if;
  if v_id is null then
    insert into public.ministries (domain_id, name, name_sw, kind, description, created_by)
    values (p_domain, v_name, nullif(btrim(coalesce(p ->> 'name_sw', '')), ''),
            case when p ->> 'kind' = 'group' then 'group' else 'department' end,
            nullif(btrim(coalesce(p ->> 'description', '')), ''), public.current_person_id())
    returning id into v_id;
  else
    update public.ministries
       set name = v_name, name_sw = nullif(btrim(coalesce(p ->> 'name_sw', '')), ''),
           description = nullif(btrim(coalesce(p ->> 'description', '')), '')
     where id = v_id and domain_id = p_domain;
    if not found then
      raise exception 'not_found' using errcode = '22023';
    end if;
  end if;
  perform public.fn_audit('ministry_saved', 'ministries', v_id, jsonb_build_object('name', v_name));
  return v_id;
end;
$$;

-- ─── Reading teams ──────────────────────────────────────────────────────────

-- The teams at one unit, with the caller's place in each.
create or replace function public.unit_teams(p_unit uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_me uuid := public.current_person_id();
  v_church uuid := public.fn_unit_church(p_unit);
  v_domain uuid := (select domain_id from public.org_units where id = p_unit);
begin
  if auth.uid() is null then
    raise exception 'not_signed_in' using errcode = '28000';
  end if;
  if v_domain is null then
    raise exception 'not_found' using errcode = '22023';
  end if;
  return jsonb_build_object(
    'unit', jsonb_build_object('id', p_unit, 'name', (select name from public.org_units where id = p_unit),
                               'level', (select l.label from public.org_units u join public.org_levels l on l.id = u.level_id where u.id = p_unit),
                               'domain_id', v_domain, 'church_id', v_church),
    'can_create', public.fn_is_unit_manager(p_unit),
    'can_join', v_me is not null and public.fn_person_in_unit(v_me, p_unit),
    'teams', coalesce((
      select jsonb_agg(x order by x ->> 'kind', x ->> 'name') from (
        select jsonb_build_object(
                 'kind', 'department', 'id', d.id, 'name', d.name, 'name_sw', coalesce(d.name_sw, d.name),
                 'ministry', (select m.name from public.ministries m where m.id = d.ministry_id),
                 'leader', public.fn_person_name(d.leader_id),
                 'members', (select count(*) from public.department_members dm where dm.department_id = d.id),
                 'self_join', d.allow_self_join, 'approval', d.join_needs_approval,
                 'mine', public.fn_team_has('department', d.id, v_me),
                 'requested', exists (select 1 from public.team_join_requests r where r.kind = 'department'
                                        and r.team_id = d.id and r.user_id = v_me and r.status = 'pending')) as x
          from public.departments d where d.unit_id = p_unit and d.is_active
        union all
        select jsonb_build_object(
                 'kind', 'group', 'id', g.id, 'name', g.name, 'name_sw', coalesce(g.name_sw, g.name),
                 'ministry', (select m.name from public.ministries m where m.id = g.ministry_id),
                 'leader', public.fn_person_name(g.leader_id),
                 'members', (select count(*) from public.group_members gm where gm.group_id = g.id),
                 'self_join', g.allow_self_join, 'approval', g.join_needs_approval,
                 'mine', public.fn_team_has('group', g.id, v_me),
                 'requested', exists (select 1 from public.team_join_requests r where r.kind = 'group'
                                        and r.team_id = g.id and r.user_id = v_me and r.status = 'pending'))
          from public.groups g where g.unit_id = p_unit and g.is_active
        union all
        select jsonb_build_object(
                 'kind', 'cell', 'id', c.id, 'name', c.name, 'name_sw', c.name,
                 'ministry', null,
                 'leader', public.fn_person_name(c.leader_id),
                 'members', (select count(*) from public.cell_members cm where cm.cell_id = c.id),
                 'self_join', c.allow_self_join, 'approval', c.join_needs_approval,
                 'mine', public.fn_team_has('cell', c.id, v_me),
                 'requested', exists (select 1 from public.team_join_requests r where r.kind = 'cell'
                                        and r.team_id = c.id and r.user_id = v_me and r.status = 'pending'))
          from public.cells c where c.church_id = v_church and c.is_active) y), '[]'::jsonb));
end;
$$;

-- One team: about, rules, its ministry above and below, officers, members
-- (for its members and managers), requests (for managers), and the
-- caller's place in it.
create or replace function public.team_detail(p_kind text, p_team uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  t jsonb := public.fn_team(p_kind, p_team);
  v_me uuid := public.current_person_id();
  v_unit uuid;
  v_manage boolean;
  v_member boolean;
  v_inside boolean;
  v_ministry uuid;
  v_row record;
begin
  if auth.uid() is null then
    raise exception 'not_signed_in' using errcode = '28000';
  end if;
  if t is null then
    raise exception 'not_found' using errcode = '22023';
  end if;
  v_unit := (t ->> 'unit_id')::uuid;
  v_ministry := nullif(t ->> 'ministry_id', '')::uuid;
  v_manage := public.fn_may_manage_team(p_kind, p_team);
  v_member := v_me is not null and public.fn_team_has(p_kind, p_team, v_me);
  v_inside := v_me is not null and public.fn_person_in_unit(v_me, v_unit);

  select * into v_row from (
    select d.description, d.meeting_schedule as schedule, d.meeting_place as place, d.name_sw
      from public.departments d where p_kind = 'department' and d.id = p_team
    union all
    select g.description, g.meeting_schedule, g.meeting_place, g.name_sw
      from public.groups g where p_kind = 'group' and g.id = p_team
    union all
    select c.description, c.meeting_schedule, c.meeting_address, null
      from public.cells c where p_kind = 'cell' and c.id = p_team) q;

  return jsonb_build_object(
    'kind', p_kind, 'id', p_team, 'name', t ->> 'name', 'name_sw', coalesce(v_row.name_sw, t ->> 'name'),
    'description', coalesce(v_row.description, ''),
    'schedule', coalesce(v_row.schedule, ''),
    -- Where a team meets may be somebody's home: members and managers only.
    'place', case when v_member or v_manage then coalesce(v_row.place, '') else '' end,
    'unit', jsonb_build_object('id', v_unit, 'name', (select name from public.org_units where id = v_unit),
                               'level', (select l.label from public.org_units u join public.org_levels l on l.id = u.level_id where u.id = v_unit)),
    'self_join', t -> 'self_join', 'approval', t -> 'approval', 'self_leave', t -> 'self_leave',
    'ministry', case when v_ministry is null then null else jsonb_build_object(
      'id', v_ministry,
      'name', (select name from public.ministries where id = v_ministry),
      -- The same ministry's team at the nearest unit above.
      'above', (
        with recursive up as (
          select u.parent_unit_id as id, 1 as depth from public.org_units u where u.id = v_unit
          union all
          select u.parent_unit_id, up.depth + 1 from up join public.org_units u on u.id = up.id
           where up.depth < 12 and up.id is not null)
        select jsonb_build_object('kind', x.kind, 'id', x.id, 'name', x.name, 'unit', ou.name)
          from up
          join lateral (
            select 'department' as kind, d.id, d.name from public.departments d
             where d.unit_id = up.id and d.ministry_id = v_ministry and d.is_active
            union all
            select 'group', g.id, g.name from public.groups g
             where g.unit_id = up.id and g.ministry_id = v_ministry and g.is_active) x on true
          join public.org_units ou on ou.id = up.id
         order by up.depth limit 1),
      -- How many of the same ministry's teams are below this one.
      'below', (
        with recursive down as (
          select u.id, 0 as depth from public.org_units u where u.parent_unit_id = v_unit
          union all
          select u.id, down.depth + 1 from down join public.org_units u on u.parent_unit_id = down.id where down.depth < 12)
        select (select count(*) from public.departments d join down on down.id = d.unit_id
                 where d.ministry_id = v_ministry and d.is_active)
             + (select count(*) from public.groups g join down on down.id = g.unit_id
                 where g.ministry_id = v_ministry and g.is_active))) end,
    'leader', case when t ->> 'leader_id' is null then null else jsonb_build_object(
      'person_id', t ->> 'leader_id', 'name', public.fn_person_name((t ->> 'leader_id')::uuid)) end,
    'officers', case p_kind
      when 'department' then coalesce((
        select jsonb_agg(jsonb_build_object('person_id', m.user_id, 'name', public.fn_person_name(m.user_id), 'role', m.role)
                         order by m.role)
          from public.department_members m where m.department_id = p_team and m.role in ('vice', 'secretary', 'treasurer')), '[]'::jsonb)
      when 'group' then coalesce((
        select jsonb_agg(jsonb_build_object('person_id', m.user_id, 'name', public.fn_person_name(m.user_id), 'role', m.role)
                         order by m.role)
          from public.group_members m where m.group_id = p_team and m.role in ('vice', 'secretary', 'treasurer')), '[]'::jsonb)
      else '[]'::jsonb end,
    'member_count', case p_kind
      when 'department' then (select count(*) from public.department_members where department_id = p_team)
      when 'group' then (select count(*) from public.group_members where group_id = p_team)
      else (select count(*) from public.cell_members where cell_id = p_team) end,
    'members', case when v_member or v_manage then coalesce((
      select jsonb_agg(jsonb_build_object('person_id', x.uid, 'name', public.fn_person_name(x.uid),
                                          'role', x.role, 'is_me', x.uid = v_me)
                       order by public.fn_person_name(x.uid))
        from (select user_id as uid, role from public.department_members where p_kind = 'department' and department_id = p_team
              union all select user_id, role from public.group_members where p_kind = 'group' and group_id = p_team
              union all select user_id, case when is_leader then 'leader' else 'member' end
                          from public.cell_members where p_kind = 'cell' and cell_id = p_team) x), '[]'::jsonb) end,
    'requests', case when v_manage then coalesce((
      select jsonb_agg(jsonb_build_object('id', r.id, 'person_id', r.user_id, 'name', public.fn_person_name(r.user_id),
                                          'church', (select ou.name from public.churches c join public.org_units ou on ou.id = c.unit_id
                                                      where c.id = public.fn_person_church(r.user_id)),
                                          'since', r.created_at) order by r.created_at)
        from public.team_join_requests r where r.kind = p_kind and r.team_id = p_team and r.status = 'pending'), '[]'::jsonb) end,
    'can_manage', v_manage,
    'can_join', v_inside and not v_member and coalesce((t ->> 'self_join')::boolean, false),
    'can_leave', v_member and coalesce((t ->> 'self_leave')::boolean, true)
                 and (t ->> 'leader_id')::uuid is distinct from v_me,
    'mine', v_member,
    'requested', exists (select 1 from public.team_join_requests r where r.kind = p_kind and r.team_id = p_team
                           and r.user_id = v_me and r.status = 'pending'));
end;
$$;

-- People who may be added to a team, matching a search (managers).
create or replace function public.team_candidates(p_kind text, p_team uuid, p_query text default null)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  t jsonb := public.fn_team(p_kind, p_team);
  v_q text := nullif(btrim(coalesce(p_query, '')), '');
  v_unit uuid;
begin
  if t is null or not public.fn_may_manage_team(p_kind, p_team) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  v_unit := (t ->> 'unit_id')::uuid;
  if v_q is null and t ->> 'church_id' is null then
    return '[]'::jsonb;
  end if;
  return coalesce((
    with recursive down as (
      select v_unit as id, 0 as depth
      union all
      select u.id, down.depth + 1 from down join public.org_units u on u.parent_unit_id = down.id where down.depth < 12)
    select jsonb_agg(x order by x ->> 'name') from (
      select distinct jsonb_build_object('person_id', p.id, 'name', public.fn_person_name(p.id), 'church', ou.name) as x
        from public.memberships m
        join public.churches c on c.id = m.church_id
        join down on down.id = c.unit_id
        join public.org_units ou on ou.id = c.unit_id
        join public.users p on p.id = m.user_id
       where m.status = 'verified' and not public.fn_team_has(p_kind, p_team, p.id)
         and (v_q is null or public.fn_person_name(p.id) ilike '%' || v_q || '%')
       limit 40) y), '[]'::jsonb);
end;
$$;

-- ─── Creating and editing ───────────────────────────────────────────────────

-- Creates (no p.id) or edits a team at a unit. p: id, name, name_sw,
-- description, ministry_id (departments and groups), schedule, place,
-- self_join, approval, self_leave. Creating: the unit's admins. Editing:
-- anyone who manages the team. A cell belongs to a church.
create or replace function public.save_team(p_kind text, p_unit uuid, p jsonb)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  v_id uuid := nullif(p ->> 'id', '')::uuid;
  v_name text := btrim(coalesce(p ->> 'name', ''));
  v_church uuid := public.fn_unit_church(p_unit);
  v_domain uuid := (select domain_id from public.org_units where id = p_unit);
  v_ministry uuid := nullif(p ->> 'ministry_id', '')::uuid;
  v_join boolean := coalesce((p ->> 'self_join')::boolean, p_kind = 'group');
  v_approval boolean := coalesce((p ->> 'approval')::boolean, true);
  v_leave boolean := coalesce((p ->> 'self_leave')::boolean, true);
begin
  if p_kind not in ('department', 'group', 'cell') then
    raise exception 'kind_required' using errcode = '22023';
  end if;
  if v_domain is null then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if v_id is null then
    if not public.fn_is_unit_manager(p_unit) then
      raise exception 'not_allowed' using errcode = '42501';
    end if;
  elsif not public.fn_may_manage_team(p_kind, v_id) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_kind = 'cell' and v_church is null then
    raise exception 'cells_in_churches' using errcode = '22023';
  end if;
  if v_ministry is not null and not exists (select 1 from public.ministries where id = v_ministry and domain_id = v_domain and is_active) then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if v_name = '' then
    v_name := coalesce((select name from public.ministries where id = v_ministry), '');
  end if;
  if v_name = '' then
    raise exception 'name_required' using errcode = '22023';
  end if;
  -- One team per name per unit (and one per ministry).
  if exists (
    select 1 from public.departments where p_kind in ('department', 'group') and unit_id = p_unit and is_active
       and (lower(name) = lower(v_name) or (v_ministry is not null and ministry_id = v_ministry))
       and id is distinct from v_id
    union all
    select 1 from public.groups where p_kind in ('department', 'group') and unit_id = p_unit and is_active
       and (lower(name) = lower(v_name) or (v_ministry is not null and ministry_id = v_ministry))
       and id is distinct from v_id
    union all
    select 1 from public.cells where p_kind = 'cell' and church_id = v_church and is_active and lower(name) = lower(v_name)
       and id is distinct from v_id) then
    raise exception 'name_taken' using errcode = '23505';
  end if;

  if p_kind = 'department' then
    if v_id is null then
      insert into public.departments (unit_id, name, name_sw, description, ministry_id, allow_self_join,
                                      join_needs_approval, allow_self_leave, meeting_schedule, meeting_place, created_by)
      values (p_unit, v_name, nullif(btrim(coalesce(p ->> 'name_sw', '')), ''), nullif(btrim(coalesce(p ->> 'description', '')), ''),
              v_ministry, v_join, v_approval, v_leave, nullif(btrim(coalesce(p ->> 'schedule', '')), ''),
              nullif(btrim(coalesce(p ->> 'place', '')), ''), public.current_person_id())
      returning id into v_id;
    else
      update public.departments
         set name = v_name, name_sw = nullif(btrim(coalesce(p ->> 'name_sw', '')), ''),
             description = nullif(btrim(coalesce(p ->> 'description', '')), ''), ministry_id = v_ministry,
             allow_self_join = v_join, join_needs_approval = v_approval, allow_self_leave = v_leave,
             meeting_schedule = nullif(btrim(coalesce(p ->> 'schedule', '')), ''),
             meeting_place = nullif(btrim(coalesce(p ->> 'place', '')), ''), updated_at = now()
       where id = v_id;
    end if;
  elsif p_kind = 'group' then
    if v_id is null then
      insert into public.groups (unit_id, name, name_sw, description, ministry_id, is_open, allow_self_join,
                                 join_needs_approval, allow_self_leave, meeting_schedule, meeting_place, created_by)
      values (p_unit, v_name, nullif(btrim(coalesce(p ->> 'name_sw', '')), ''), nullif(btrim(coalesce(p ->> 'description', '')), ''),
              v_ministry, v_join, v_join, v_approval, v_leave, nullif(btrim(coalesce(p ->> 'schedule', '')), ''),
              nullif(btrim(coalesce(p ->> 'place', '')), ''), public.current_person_id())
      returning id into v_id;
    else
      update public.groups
         set name = v_name, name_sw = nullif(btrim(coalesce(p ->> 'name_sw', '')), ''),
             description = nullif(btrim(coalesce(p ->> 'description', '')), ''), ministry_id = v_ministry,
             is_open = v_join, allow_self_join = v_join, join_needs_approval = v_approval, allow_self_leave = v_leave,
             meeting_schedule = nullif(btrim(coalesce(p ->> 'schedule', '')), ''),
             meeting_place = nullif(btrim(coalesce(p ->> 'place', '')), ''), updated_at = now()
       where id = v_id;
    end if;
  else
    if v_id is null then
      insert into public.cells (church_id, name, description, allow_self_join, join_needs_approval, allow_self_leave,
                                meeting_schedule, meeting_address, created_by)
      values (v_church, v_name, nullif(btrim(coalesce(p ->> 'description', '')), ''), v_join, v_approval, v_leave,
              nullif(btrim(coalesce(p ->> 'schedule', '')), ''), nullif(btrim(coalesce(p ->> 'place', '')), ''),
              public.current_person_id())
      returning id into v_id;
    else
      update public.cells
         set name = v_name, description = nullif(btrim(coalesce(p ->> 'description', '')), ''),
             allow_self_join = v_join, join_needs_approval = v_approval, allow_self_leave = v_leave,
             meeting_schedule = nullif(btrim(coalesce(p ->> 'schedule', '')), ''),
             meeting_address = nullif(btrim(coalesce(p ->> 'place', '')), ''), updated_at = now()
       where id = v_id;
    end if;
  end if;
  -- Turning off approval lets everyone waiting in.
  if not v_approval and v_join then
    perform public.fn_team_put(p_kind, v_id, r.user_id, true)
       from public.team_join_requests r where r.kind = p_kind and r.team_id = v_id and r.status = 'pending';
    update public.team_join_requests set status = 'approved', decided_by = public.current_person_id(), decided_at = now()
     where kind = p_kind and team_id = v_id and status = 'pending';
  end if;
  perform public.fn_audit('team_saved', p_kind || 's', v_id, jsonb_build_object('name', v_name));
  return v_id;
end;
$$;

-- Closes a team. Its history stays; it disappears from lists.
create or replace function public.close_team(p_kind text, p_team uuid)
returns void language plpgsql security definer set search_path = public as $$
declare
  t jsonb := public.fn_team(p_kind, p_team);
begin
  if t is null then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if not (coalesce(public.fn_is_unit_manager((t ->> 'unit_id')::uuid), false)
          or coalesce((t ->> 'created_by')::uuid = public.current_person_id(), false)) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_kind = 'department' then
    update public.departments set is_active = false, updated_at = now() where id = p_team;
  elsif p_kind = 'group' then
    update public.groups set is_active = false, updated_at = now() where id = p_team;
  else
    update public.cells set is_active = false, updated_at = now() where id = p_team;
  end if;
  update public.team_join_requests set status = 'cancelled' where kind = p_kind and team_id = p_team and status = 'pending';
  perform public.fn_audit('team_closed', p_kind || 's', p_team, null);
end;
$$;

-- ─── Joining and leaving ────────────────────────────────────────────────────

-- Joins a team, or asks to: 'joined' or 'requested'.
create or replace function public.join_team(p_kind text, p_team uuid)
returns text language plpgsql security definer set search_path = public as $$
declare
  t jsonb := public.fn_team(p_kind, p_team);
  v_me uuid := public.current_person_id();
  v_old record;
begin
  if t is null then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if v_me is null or not public.fn_person_in_unit(v_me, (t ->> 'unit_id')::uuid) then
    raise exception 'not_member' using errcode = '22023';
  end if;
  if not (t ->> 'self_join')::boolean then
    raise exception 'join_closed' using errcode = '22023';
  end if;
  if public.fn_team_has(p_kind, p_team, v_me) then
    raise exception 'already_member' using errcode = '23505';
  end if;
  -- Moving cells: only if the current cell lets members leave.
  if p_kind = 'cell' then
    select x.* into v_old from public.cell_members cm join public.cells x on x.id = cm.cell_id
     where cm.user_id = v_me and x.church_id = (t ->> 'church_id')::uuid and x.is_active limit 1;
    if v_old.id is not null and (not v_old.allow_self_leave or v_old.leader_id = v_me) then
      raise exception 'leave_not_allowed' using errcode = '22023';
    end if;
  end if;
  if (t ->> 'approval')::boolean then
    if exists (select 1 from public.team_join_requests where kind = p_kind and team_id = p_team and user_id = v_me
                 and status = 'pending') then
      raise exception 'already_requested' using errcode = '22023';
    end if;
    insert into public.team_join_requests (kind, team_id, user_id) values (p_kind, p_team, v_me);
    perform public.fn_audit('team_join_requested', p_kind || 's', p_team, null);
    return 'requested';
  end if;
  perform public.fn_team_put(p_kind, p_team, v_me, true);
  perform public.fn_audit('team_joined', p_kind || 's', p_team, null);
  return 'joined';
end;
$$;

-- Leaves a team, if it lets members leave themselves. A leader can't.
create or replace function public.leave_team(p_kind text, p_team uuid)
returns void language plpgsql security definer set search_path = public as $$
declare
  t jsonb := public.fn_team(p_kind, p_team);
  v_me uuid := public.current_person_id();
begin
  if t is null or v_me is null or not public.fn_team_has(p_kind, p_team, v_me) then
    raise exception 'not_member' using errcode = '22023';
  end if;
  if (t ->> 'leader_id')::uuid = v_me then
    raise exception 'team_leader' using errcode = '22023';
  end if;
  if not coalesce((t ->> 'self_leave')::boolean, true) then
    raise exception 'leave_not_allowed' using errcode = '22023';
  end if;
  perform public.fn_team_put(p_kind, p_team, v_me, false);
  perform public.fn_audit('team_left', p_kind || 's', p_team, null);
end;
$$;

-- Withdraws one's own request.
create or replace function public.cancel_team_request(p_kind text, p_team uuid)
returns void language sql security definer set search_path = public as $$
  update public.team_join_requests set status = 'cancelled'
   where kind = p_kind and team_id = p_team and user_id = public.current_person_id() and status = 'pending';
$$;

-- Accepts or declines a request (the team's managers).
create or replace function public.decide_team_request(p_request uuid, p_approve boolean, p_reason text default null)
returns void language plpgsql security definer set search_path = public as $$
declare
  r public.team_join_requests%rowtype;
begin
  select * into r from public.team_join_requests where id = p_request for update;
  if not found or r.status <> 'pending' then
    raise exception 'not_pending' using errcode = '22023';
  end if;
  if not public.fn_may_manage_team(r.kind, r.team_id) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_approve then
    if not public.fn_person_in_unit(r.user_id, (public.fn_team(r.kind, r.team_id) ->> 'unit_id')::uuid) then
      raise exception 'not_member' using errcode = '22023';
    end if;
    perform public.fn_team_put(r.kind, r.team_id, r.user_id, true);
  end if;
  update public.team_join_requests
     set status = case when p_approve then 'approved' else 'declined' end,
         reason = nullif(btrim(coalesce(p_reason, '')), ''), decided_by = public.current_person_id(), decided_at = now()
   where id = r.id;
  perform public.fn_audit(case when p_approve then 'team_request_approved' else 'team_request_declined' end,
                          r.kind || 's', r.team_id, jsonb_build_object('person', r.user_id));
end;
$$;

-- ─── Managers add and remove members, and name officers, at any level ───────
-- Replaces the church-only versions from 20261128 and 20261129.

create or replace function public.set_team_membership(p_kind text, p_team uuid, p_person uuid, p_in boolean)
returns void language plpgsql security definer set search_path = public as $$
declare
  t jsonb := public.fn_team(p_kind, p_team);
begin
  if t is null then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if not public.fn_may_manage_team(p_kind, p_team) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_in and not public.fn_person_in_unit(p_person, (t ->> 'unit_id')::uuid) then
    raise exception 'not_member' using errcode = '22023';
  end if;
  if not p_in and (t ->> 'leader_id')::uuid = p_person then
    raise exception 'team_leader' using errcode = '22023';
  end if;
  perform public.fn_team_put(p_kind, p_team, p_person, p_in);
  update public.team_join_requests set status = 'approved', decided_by = public.current_person_id(), decided_at = now()
   where kind = p_kind and team_id = p_team and user_id = p_person and status = 'pending' and p_in;
  perform public.fn_audit(case when p_in then 'team_member_added' else 'team_member_removed' end,
                          p_kind || 's', p_team, jsonb_build_object('person', p_person));
end;
$$;

create or replace function public.set_team_officer(p_kind text, p_team uuid, p_person uuid, p_role text)
returns void language plpgsql security definer set search_path = public as $$
declare
  t jsonb := public.fn_team(p_kind, p_team);
  v_leader uuid;
  v_admin boolean;
begin
  if t is null then
    raise exception 'not_found' using errcode = '22023';
  end if;
  v_leader := (t ->> 'leader_id')::uuid;
  if p_role not in ('leader', 'vice', 'secretary', 'treasurer', 'none') then
    raise exception 'role_required' using errcode = '22023';
  end if;
  if p_kind = 'cell' and p_role not in ('leader', 'none') then
    raise exception 'not_for_cells' using errcode = '22023';
  end if;
  v_admin := public.fn_is_unit_manager((t ->> 'unit_id')::uuid);
  -- The unit's admins; or the team's leader, for its other officers.
  if not (coalesce(v_admin, false)
          or coalesce(v_leader = public.current_person_id() and p_role <> 'leader' and p_person <> v_leader, false)) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if not public.fn_person_in_unit(p_person, (t ->> 'unit_id')::uuid) then
    raise exception 'not_member' using errcode = '22023';
  end if;

  if p_kind = 'department' then
    if p_role = 'leader' then
      update public.departments set leader_id = p_person, updated_at = now() where id = p_team;
    elsif p_role = 'none' and v_leader = p_person then
      update public.departments set leader_id = null, updated_at = now() where id = p_team;
    end if;
    insert into public.department_members (department_id, user_id, role)
    values (p_team, p_person, case p_role when 'leader' then 'chairman' when 'none' then 'member' else p_role end)
    on conflict (department_id, user_id) do update set role = excluded.role;
  elsif p_kind = 'group' then
    if p_role = 'leader' then
      update public.groups set leader_id = p_person, updated_at = now() where id = p_team;
    elsif p_role = 'none' and v_leader = p_person then
      update public.groups set leader_id = null, updated_at = now() where id = p_team;
    end if;
    insert into public.group_members (group_id, user_id, role)
    values (p_team, p_person, case p_role when 'none' then 'member' else p_role end)
    on conflict (group_id, user_id) do update set role = excluded.role;
  else
    if p_role = 'leader' then
      update public.cell_members set is_leader = false where cell_id = p_team and user_id = v_leader;
      update public.cells set leader_id = p_person, updated_at = now() where id = p_team;
      perform public.fn_team_put('cell', p_team, p_person, true);
      update public.cell_members set is_leader = true where cell_id = p_team and user_id = p_person;
    elsif v_leader = p_person then
      update public.cells set leader_id = null, updated_at = now() where id = p_team;
      update public.cell_members set is_leader = false where cell_id = p_team and user_id = p_person;
    end if;
  end if;
  perform public.fn_audit('team_officer_set', p_kind || 's', p_team, jsonb_build_object('person', p_person, 'role', p_role));
end;
$$;

-- ─── The Directory shows a level's teams too ────────────────────────────────
create or replace function public.directory_unit(p_unit uuid)
returns jsonb language sql stable security definer set search_path = public as $$
  select public.fn_directory_unit_base(p_unit)
         || jsonb_build_object('can_manage_leaders', public.fn_may_manage_leaders(p_unit))
         || case when public.fn_unit_church(p_unit) is not null then '{}'::jsonb else jsonb_build_object(
              'departments', coalesce((
                select jsonb_agg(jsonb_build_object('id', d.id, 'name', d.name, 'name_sw', coalesce(d.name_sw, d.name),
                         'leaders', case when d.leader_id is null then '[]'::jsonb else jsonb_build_array(jsonb_build_object(
                           'person_id', d.leader_id, 'name', public.fn_person_name(d.leader_id), 'role', 'Leader')) end,
                         'members', (select count(*) from public.department_members dm where dm.department_id = d.id))
                       order by d.name)
                  from public.departments d where d.unit_id = p_unit and d.is_active), '[]'::jsonb),
              'groups', coalesce((
                select jsonb_agg(jsonb_build_object('id', g.id, 'name', g.name, 'name_sw', coalesce(g.name_sw, g.name),
                         'leaders', case when g.leader_id is null then '[]'::jsonb else jsonb_build_array(jsonb_build_object(
                           'person_id', g.leader_id, 'name', public.fn_person_name(g.leader_id), 'role', 'Leader')) end,
                         'members', (select count(*) from public.group_members gm where gm.group_id = g.id))
                       order by g.name)
                  from public.groups g where g.unit_id = p_unit and g.is_active), '[]'::jsonb)) end;
$$;

-- ─── Grants ─────────────────────────────────────────────────────────────────
revoke execute on function public.fn_team(text, uuid), public.fn_team_has(text, uuid, uuid),
  public.fn_person_in_unit(uuid, uuid), public.fn_is_unit_manager(uuid), public.fn_may_manage_team(text, uuid),
  public.fn_team_put(text, uuid, uuid, boolean)
  from public, anon, authenticated;
revoke execute on function public.ministries_list(uuid), public.save_ministry(uuid, jsonb), public.unit_teams(uuid),
  public.team_detail(text, uuid), public.team_candidates(text, uuid, text), public.save_team(text, uuid, jsonb),
  public.close_team(text, uuid), public.join_team(text, uuid), public.leave_team(text, uuid),
  public.cancel_team_request(text, uuid), public.decide_team_request(uuid, boolean, text),
  public.set_team_membership(text, uuid, uuid, boolean), public.set_team_officer(text, uuid, uuid, text),
  public.directory_unit(uuid)
  from public, anon;
grant execute on function public.ministries_list(uuid), public.save_ministry(uuid, jsonb), public.unit_teams(uuid),
  public.team_detail(text, uuid), public.team_candidates(text, uuid, text), public.save_team(text, uuid, jsonb),
  public.close_team(text, uuid), public.join_team(text, uuid), public.leave_team(text, uuid),
  public.cancel_team_request(text, uuid), public.decide_team_request(uuid, boolean, text),
  public.set_team_membership(text, uuid, uuid, boolean), public.set_team_officer(text, uuid, uuid, text),
  public.directory_unit(uuid)
  to authenticated;

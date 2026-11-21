-- Leadership history (docs/leadership.md, "History"): who led each church,
-- level and team, and when.
--
--   * Titles at a church or level already keep their history:
--     leadership_assignments are ended, never deleted.
--   * Teams now do too. Every change to a department's, group's or cell's
--     leader, vice, secretary or treasurer starts and ends a term in
--     team_officer_terms. Triggers record it, so every path is covered
--     (naming officers, members leaving, transfers, closing a team).
--   * Leaders are public figures in their organisation: anyone signed in
--     can see who held a role and when. Notes left when a term ended are for
--     those who manage it.

create table if not exists public.team_officer_terms (
  id uuid primary key default gen_random_uuid(),
  kind text not null check (kind in ('department', 'group', 'cell')),
  team_id uuid not null,
  user_id uuid not null references public.users(id) on delete cascade,
  role text not null check (role in ('leader', 'vice', 'secretary', 'treasurer')),
  started_at date not null default current_date,
  ended_at date,
  started_by uuid references public.users(id) on delete set null,
  ended_by uuid references public.users(id) on delete set null,
  created_at timestamptz not null default now()
);
create index if not exists team_officer_terms_team on public.team_officer_terms (kind, team_id);
create index if not exists team_officer_terms_user on public.team_officer_terms (user_id);
alter table public.team_officer_terms enable row level security;

-- ─── Recording terms ────────────────────────────────────────────────────────

-- Ends p_old's term in a role and starts p_new's.
create or replace function public.fn_team_term(p_kind text, p_team uuid, p_role text, p_old uuid, p_new uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  if p_old is not distinct from p_new then
    return;
  end if;
  if p_old is not null then
    update public.team_officer_terms
       set ended_at = current_date, ended_by = public.current_person_id()
     where kind = p_kind and team_id = p_team and role = p_role and user_id = p_old and ended_at is null;
  end if;
  if p_new is not null then
    insert into public.team_officer_terms (kind, team_id, user_id, role, started_by)
    values (p_kind, p_team, p_new, p_role, public.current_person_id());
  end if;
end;
$$;

-- A team closed: every open term ends.
create or replace function public.fn_team_terms_close(p_kind text, p_team uuid)
returns void language sql security definer set search_path = public as $$
  update public.team_officer_terms set ended_at = current_date, ended_by = public.current_person_id()
   where kind = p_kind and team_id = p_team and ended_at is null;
$$;

-- Leaders: on departments, groups and cells.
create or replace function public.trg_team_leader_terms()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  v_kind text := case tg_table_name when 'departments' then 'department' when 'groups' then 'group' else 'cell' end;
begin
  if tg_op = 'INSERT' then
    perform public.fn_team_term(v_kind, new.id, 'leader', null, new.leader_id);
  elsif old.is_active and not new.is_active then
    perform public.fn_team_terms_close(v_kind, new.id);
  elsif new.is_active then
    perform public.fn_team_term(v_kind, new.id, 'leader', old.leader_id, new.leader_id);
  end if;
  return null;
end;
$$;

-- Officers: vice, secretary and treasurer, on the member rows.
create or replace function public.trg_team_officer_terms()
returns trigger language plpgsql security definer set search_path = public as $$
declare
  v_kind text := case tg_table_name when 'department_members' then 'department' else 'group' end;
  v_old text;
  v_new text;
  v_team uuid;
  v_user uuid;
begin
  if tg_op in ('UPDATE', 'DELETE') and old.role in ('vice', 'secretary', 'treasurer') then
    v_old := old.role;
  end if;
  if tg_op in ('INSERT', 'UPDATE') and new.role in ('vice', 'secretary', 'treasurer') then
    v_new := new.role;
  end if;
  if v_old is not distinct from v_new then
    return null;
  end if;
  if tg_table_name = 'department_members' then
    v_team := case when tg_op = 'DELETE' then old.department_id else new.department_id end;
  else
    v_team := case when tg_op = 'DELETE' then old.group_id else new.group_id end;
  end if;
  v_user := case when tg_op = 'DELETE' then old.user_id else new.user_id end;
  if v_old is not null then
    perform public.fn_team_term(v_kind, v_team, v_old, v_user, null);
  end if;
  if v_new is not null then
    perform public.fn_team_term(v_kind, v_team, v_new, null, v_user);
  end if;
  return null;
end;
$$;

drop trigger if exists trg_departments_leader_terms on public.departments;
create trigger trg_departments_leader_terms after insert or update of leader_id, is_active on public.departments
  for each row execute function public.trg_team_leader_terms();
drop trigger if exists trg_groups_leader_terms on public.groups;
create trigger trg_groups_leader_terms after insert or update of leader_id, is_active on public.groups
  for each row execute function public.trg_team_leader_terms();
drop trigger if exists trg_cells_leader_terms on public.cells;
create trigger trg_cells_leader_terms after insert or update of leader_id, is_active on public.cells
  for each row execute function public.trg_team_leader_terms();
drop trigger if exists trg_department_members_terms on public.department_members;
create trigger trg_department_members_terms after insert or update of role or delete on public.department_members
  for each row execute function public.trg_team_officer_terms();
drop trigger if exists trg_group_members_terms on public.group_members;
create trigger trg_group_members_terms after insert or update of role or delete on public.group_members
  for each row execute function public.trg_team_officer_terms();

-- Today's leaders and officers start their recorded terms now (earlier
-- dates aren't known).
insert into public.team_officer_terms (kind, team_id, user_id, role)
select 'department', id, leader_id, 'leader' from public.departments where leader_id is not null and is_active
union all
select 'group', id, leader_id, 'leader' from public.groups where leader_id is not null and is_active
union all
select 'cell', id, leader_id, 'leader' from public.cells where leader_id is not null and is_active
union all
select 'department', m.department_id, m.user_id, m.role from public.department_members m
  join public.departments d on d.id = m.department_id and d.is_active where m.role in ('vice', 'secretary', 'treasurer')
union all
select 'group', m.group_id, m.user_id, m.role from public.group_members m
  join public.groups g on g.id = m.group_id and g.is_active where m.role in ('vice', 'secretary', 'treasurer');

-- ─── Reading history ────────────────────────────────────────────────────────

-- Who held each title at a church or level: the current holders, then
-- everyone before them, newest first.
create or replace function public.unit_leadership_history(p_unit uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_manage boolean := public.fn_may_manage_leaders(p_unit);
begin
  if auth.uid() is null then
    raise exception 'not_signed_in' using errcode = '28000';
  end if;
  if not exists (select 1 from public.org_units where id = p_unit) then
    raise exception 'not_found' using errcode = '22023';
  end if;
  return jsonb_build_object(
    'name', (select name from public.org_units where id = p_unit),
    'groups', coalesce((
      select jsonb_agg(jsonb_build_object('title', x.title, 'title_sw', x.title_sw, 'holders', x.holders)
                       order by x.sort_order nulls last, x.title)
        from (
          select t.title, coalesce(t.title_sw, t.title) as title_sw, t.sort_order,
                 jsonb_agg(jsonb_build_object(
                   'person_id', a.user_id,
                   'name', coalesce(public.fn_person_name(a.user_id), o.full_name),
                   'since', a.assigned_at, 'until', a.ended_at, 'current', a.is_current,
                   'note', case when v_manage then coalesce(a.notes, '') else '' end)
                   order by a.is_current desc, coalesce(a.ended_at, current_date) desc, a.assigned_at desc) as holders
            from public.leadership_assignments a
            join public.leadership_titles t on t.id = a.title_id
            left join public.external_officers o on o.id = a.external_officer_id
           where a.unit_id = p_unit
           group by t.id, t.title, t.title_sw, t.sort_order) x), '[]'::jsonb));
end;
$$;

-- Who led a team and held its offices, and when (also for a closed team).
create or replace function public.team_leadership_history(p_kind text, p_team uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_name text;
begin
  if auth.uid() is null then
    raise exception 'not_signed_in' using errcode = '28000';
  end if;
  v_name := case p_kind
    when 'department' then (select name from public.departments where id = p_team)
    when 'group' then (select name from public.groups where id = p_team)
    when 'cell' then (select name from public.cells where id = p_team) end;
  if v_name is null then
    raise exception 'not_found' using errcode = '22023';
  end if;
  return jsonb_build_object(
    'name', v_name,
    'groups', coalesce((
      select jsonb_agg(jsonb_build_object('title', x.role, 'title_sw', x.role, 'holders', x.holders)
                       order by array_position(array['leader', 'vice', 'secretary', 'treasurer'], x.role))
        from (
          select t.role,
                 jsonb_agg(jsonb_build_object(
                   'person_id', t.user_id, 'name', public.fn_person_name(t.user_id),
                   'since', t.started_at, 'until', t.ended_at, 'current', t.ended_at is null, 'note', '')
                   order by t.ended_at is null desc, coalesce(t.ended_at, current_date) desc, t.started_at desc) as holders
            from public.team_officer_terms t
           where t.kind = p_kind and t.team_id = p_team
           group by t.role) x), '[]'::jsonb));
end;
$$;

-- A person's profile also lists their past roles.
alter function public.directory_person(uuid) rename to fn_directory_person_base;
revoke execute on function public.fn_directory_person_base(uuid) from public, anon, authenticated;

create or replace function public.directory_person(p_person uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_base jsonb := public.fn_directory_person_base(p_person);  -- checks who may see it
begin
  return v_base || jsonb_build_object('past_roles', coalesce((
    select jsonb_agg(r order by r ->> 'until' desc) from (
      select jsonb_build_object('title', t.title, 'unit', u.name, 'since', a.assigned_at, 'until', a.ended_at) as r
        from public.leadership_assignments a
        join public.leadership_titles t on t.id = a.title_id
        join public.org_units u on u.id = a.unit_id
       where a.user_id = p_person and not a.is_current
      union all
      select jsonb_build_object('title', initcap(x.role), 'unit', coalesce(d.name, g.name, c.name),
                                'since', x.started_at, 'until', x.ended_at)
        from public.team_officer_terms x
        left join public.departments d on x.kind = 'department' and d.id = x.team_id
        left join public.groups g on x.kind = 'group' and g.id = x.team_id
        left join public.cells c on x.kind = 'cell' and c.id = x.team_id
       where x.user_id = p_person and x.ended_at is not null
       limit 30) y), '[]'::jsonb));
end;
$$;

revoke execute on function public.fn_team_term(text, uuid, text, uuid, uuid), public.fn_team_terms_close(text, uuid),
  public.trg_team_leader_terms(), public.trg_team_officer_terms() from public, anon, authenticated;
revoke execute on function public.unit_leadership_history(uuid), public.team_leadership_history(text, uuid),
  public.directory_person(uuid) from public, anon;
grant execute on function public.unit_leadership_history(uuid), public.team_leadership_history(text, uuid),
  public.directory_person(uuid) to authenticated;

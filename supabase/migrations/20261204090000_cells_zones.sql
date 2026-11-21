-- Cells and zones (docs/teams.md, "Cells and zones"): a church groups its
-- cells into zones, each with a leader; zone leaders look after the cells
-- in their zone; and a cell that has grown can be split.

alter table public.zones
  add column if not exists description text,
  add column if not exists is_active boolean not null default true,
  add column if not exists created_by uuid references public.users(id) on delete set null,
  add column if not exists updated_at timestamptz not null default now();

-- Zone leaders keep a history too.
alter table public.team_officer_terms drop constraint if exists team_officer_terms_kind_check;
alter table public.team_officer_terms add constraint team_officer_terms_kind_check
  check (kind in ('department', 'group', 'cell', 'zone'));

create or replace function public.trg_zone_leader_terms()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'INSERT' then
    perform public.fn_team_term('zone', new.id, 'leader', null, new.leader_id);
  elsif old.is_active and not new.is_active then
    perform public.fn_team_terms_close('zone', new.id);
  elsif new.is_active then
    perform public.fn_team_term('zone', new.id, 'leader', old.leader_id, new.leader_id);
  end if;
  return null;
end;
$$;
drop trigger if exists trg_zones_leader_terms on public.zones;
create trigger trg_zones_leader_terms after insert or update of leader_id, is_active on public.zones
  for each row execute function public.trg_zone_leader_terms();

insert into public.team_officer_terms (kind, team_id, user_id, role)
select 'zone', id, leader_id, 'leader' from public.zones
 where leader_id is not null and is_active
   and not exists (select 1 from public.team_officer_terms t where t.kind = 'zone' and t.team_id = zones.id);

-- A zone's leader may manage the cells in their zone (as well as everyone
-- who already could).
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
                                          and user_id = v_me and role in ('leader', 'vice', 'secretary', 'treasurer')))
      or (p_kind = 'cell' and exists (select 1 from public.cells c join public.zones z on z.id = c.zone_id
                                        where c.id = p_team and z.is_active and z.leader_id = v_me));
end;
$$;

-- ─── Reading ────────────────────────────────────────────────────────────────

-- A church's zones with their cells, and cells in no zone. For anyone
-- signed in (like the Directory); can_manage for the church's admins.
create or replace function public.church_zones(p_church uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_me uuid := public.current_person_id();
begin
  if auth.uid() is null then
    raise exception 'not_signed_in' using errcode = '28000';
  end if;
  if not exists (select 1 from public.churches where id = p_church) then
    raise exception 'not_found' using errcode = '22023';
  end if;
  return jsonb_build_object(
    'can_manage', public.fn_is_church_admin(p_church),
    'zones', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', z.id, 'name', z.name, 'description', coalesce(z.description, ''),
               'leader', case when z.leader_id is null then null else jsonb_build_object(
                 'person_id', z.leader_id, 'name', public.fn_person_name(z.leader_id)) end,
               'mine', z.leader_id = v_me,
               'cells', coalesce((
                 select jsonb_agg(jsonb_build_object(
                          'id', c.id, 'name', c.name, 'leader', public.fn_person_name(c.leader_id),
                          'members', (select count(*) from public.cell_members cm where cm.cell_id = c.id),
                          'schedule', coalesce(c.meeting_schedule, '')) order by c.name)
                   from public.cells c where c.zone_id = z.id and c.is_active), '[]'::jsonb))
             order by z.name)
        from public.zones z where z.church_id = p_church and z.is_active), '[]'::jsonb),
    'unzoned', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', c.id, 'name', c.name, 'leader', public.fn_person_name(c.leader_id),
               'members', (select count(*) from public.cell_members cm where cm.cell_id = c.id),
               'schedule', coalesce(c.meeting_schedule, '')) order by c.name)
        from public.cells c
       where c.church_id = p_church and c.is_active
         and (c.zone_id is null or not exists (select 1 from public.zones z where z.id = c.zone_id and z.is_active))),
      '[]'::jsonb));
end;
$$;

-- ─── Managing zones (the church's admins) ───────────────────────────────────

-- Creates (no p.id) or renames a zone. p: id, name, description.
create or replace function public.save_zone(p_church uuid, p jsonb)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  v_id uuid := nullif(p ->> 'id', '')::uuid;
  v_name text := btrim(coalesce(p ->> 'name', ''));
begin
  if not public.fn_is_church_admin(p_church) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if v_name = '' then
    raise exception 'name_required' using errcode = '22023';
  end if;
  if exists (select 1 from public.zones where church_id = p_church and is_active and lower(name) = lower(v_name)
               and id is distinct from v_id) then
    raise exception 'name_taken' using errcode = '23505';
  end if;
  if v_id is null then
    insert into public.zones (church_id, name, description, created_by)
    values (p_church, v_name, nullif(btrim(coalesce(p ->> 'description', '')), ''), public.current_person_id())
    returning id into v_id;
  else
    update public.zones set name = v_name, description = nullif(btrim(coalesce(p ->> 'description', '')), ''),
           updated_at = now()
     where id = v_id and church_id = p_church and is_active;
    if not found then
      raise exception 'not_found' using errcode = '22023';
    end if;
  end if;
  perform public.fn_audit('zone_saved', 'zones', v_id, jsonb_build_object('name', v_name));
  return v_id;
end;
$$;

-- Closes a zone; its cells stay, in no zone.
create or replace function public.close_zone(p_zone uuid)
returns void language plpgsql security definer set search_path = public as $$
declare
  v_church uuid := (select church_id from public.zones where id = p_zone and is_active);
begin
  if v_church is null then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if not public.fn_is_church_admin(v_church) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  update public.cells set zone_id = null, updated_at = now() where zone_id = p_zone;
  update public.zones set is_active = false, updated_at = now() where id = p_zone;
  perform public.fn_audit('zone_closed', 'zones', p_zone, null);
end;
$$;

-- Names a zone's leader (a verified member), or none.
create or replace function public.set_zone_leader(p_zone uuid, p_person uuid)
returns void language plpgsql security definer set search_path = public as $$
declare
  v_church uuid := (select church_id from public.zones where id = p_zone and is_active);
begin
  if v_church is null then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if not public.fn_is_church_admin(v_church) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_person is not null and not exists (select 1 from public.memberships where church_id = v_church
                                            and user_id = p_person and status = 'verified') then
    raise exception 'not_member' using errcode = '22023';
  end if;
  update public.zones set leader_id = p_person, updated_at = now() where id = p_zone;
  perform public.fn_audit('zone_leader_set', 'zones', p_zone, jsonb_build_object('person', p_person));
end;
$$;

-- Puts a cell in a zone of its church, or in none.
create or replace function public.set_cell_zone(p_cell uuid, p_zone uuid)
returns void language plpgsql security definer set search_path = public as $$
declare
  v_church uuid := (select church_id from public.cells where id = p_cell and is_active);
begin
  if v_church is null then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if not public.fn_is_church_admin(v_church) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_zone is not null and not exists (select 1 from public.zones where id = p_zone and church_id = v_church
                                          and is_active) then
    raise exception 'not_found' using errcode = '22023';
  end if;
  update public.cells set zone_id = p_zone, updated_at = now() where id = p_cell;
  perform public.fn_audit('cell_zone_set', 'cells', p_cell, jsonb_build_object('zone', p_zone));
end;
$$;

-- Splits a cell that has grown: a new cell in the same zone, with the
-- same joining rules, takes the chosen members and a new leader (one of
-- them). The church's admins, the cell's leader or its zone's leader.
create or replace function public.split_cell(p_cell uuid, p_name text, p_members uuid[], p_leader uuid)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  c public.cells%rowtype;
  v_id uuid;
  v_name text := btrim(coalesce(p_name, ''));
begin
  select * into c from public.cells where id = p_cell and is_active;
  if not found then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if not public.fn_may_manage_team('cell', p_cell) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if v_name = '' then
    raise exception 'name_required' using errcode = '22023';
  end if;
  if exists (select 1 from public.cells where church_id = c.church_id and is_active and lower(name) = lower(v_name)) then
    raise exception 'name_taken' using errcode = '23505';
  end if;
  if coalesce(cardinality(p_members), 0) = 0 then
    raise exception 'members_required' using errcode = '22023';
  end if;
  if exists (select 1 from unnest(p_members) m
              where not exists (select 1 from public.cell_members where cell_id = p_cell and user_id = m)
                 or m = c.leader_id) then
    raise exception 'not_in_cell' using errcode = '22023';
  end if;
  if p_leader is null or not (p_leader = any(p_members)) then
    raise exception 'leader_required' using errcode = '22023';
  end if;

  insert into public.cells (church_id, zone_id, name, description, allow_self_join, join_needs_approval,
                            allow_self_leave, meeting_schedule, created_by)
  values (c.church_id, c.zone_id, v_name, null, c.allow_self_join, c.join_needs_approval, c.allow_self_leave,
          c.meeting_schedule, public.current_person_id())
  returning id into v_id;
  delete from public.cell_members where cell_id = p_cell and user_id = any(p_members);
  insert into public.cell_members (cell_id, user_id, is_leader)
  select v_id, m, m = p_leader from unnest(p_members) m;
  update public.cells set leader_id = p_leader where id = v_id;
  update public.cells x set member_count = (select count(*) from public.cell_members where cell_id = x.id)
   where x.id in (p_cell, v_id);
  perform public.fn_audit('cell_split', 'cells', p_cell, jsonb_build_object('new_cell', v_id, 'members', p_members));
  return v_id;
end;
$$;

-- A cell's page also says which zone it is in.
alter function public.team_detail(text, uuid) rename to fn_team_detail_base;
revoke execute on function public.fn_team_detail_base(text, uuid) from public, anon, authenticated;

create or replace function public.team_detail(p_kind text, p_team uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_base jsonb := public.fn_team_detail_base(p_kind, p_team);
begin
  if p_kind <> 'cell' then
    return v_base;
  end if;
  return v_base || jsonb_build_object(
    'church_id', (select church_id from public.cells where id = p_team),
    'zone', (select jsonb_build_object('id', z.id, 'name', z.name, 'leader', public.fn_person_name(z.leader_id))
               from public.cells c join public.zones z on z.id = c.zone_id and z.is_active where c.id = p_team));
end;
$$;

revoke execute on function public.trg_zone_leader_terms() from public, anon, authenticated;
revoke execute on function public.church_zones(uuid), public.save_zone(uuid, jsonb), public.close_zone(uuid),
  public.set_zone_leader(uuid, uuid), public.set_cell_zone(uuid, uuid), public.split_cell(uuid, text, uuid[], uuid),
  public.team_detail(text, uuid) from public, anon;
grant execute on function public.church_zones(uuid), public.save_zone(uuid, jsonb), public.close_zone(uuid),
  public.set_zone_leader(uuid, uuid), public.set_cell_zone(uuid, uuid), public.split_cell(uuid, text, uuid[], uuid),
  public.team_detail(text, uuid) to authenticated;

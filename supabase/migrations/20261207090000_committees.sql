-- Committees (docs/committees.md): formal bodies at any unit (a church, a
-- province, the national office) with titled seats: Chairman, Vice
-- chairman, Secretary, Treasurer and Members. The unit's admins appoint
-- and end seats; nobody joins by themselves. Ended seats stay as the
-- committee's history.

-- One current seat per person in a committee; a title can have many holders
-- over time (the old unique (committee, title) allowed one ever).
alter table public.committee_members drop constraint if exists committee_members_committee_id_title_id_key;
create unique index if not exists committee_members_one_seat
  on public.committee_members (committee_id, user_id) where is_current and user_id is not null;

alter table public.committees
  add column if not exists created_by uuid references public.users(id) on delete set null;

-- The standard titles, per organisation.
create or replace function public.fn_committee_titles(p_domain uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  insert into public.committee_titles (domain_id, name, name_sw, title_category, sort_order)
  select p_domain, t.name, t.name_sw, t.cat, t.ord
    from (values ('Chairman', 'Mwenyekiti', 'chairman', 1), ('Vice chairman', 'Makamu mwenyekiti', 'vice_chairman', 2),
                 ('Secretary', 'Katibu', 'secretary', 3), ('Treasurer', 'Mweka hazina', 'treasurer', 4),
                 ('Member', 'Mjumbe', 'custom', 9)) t(name, name_sw, cat, ord)
   where not exists (select 1 from public.committee_titles x
                      where x.domain_id = p_domain and x.committee_id is null and x.name = t.name);
end;
$$;

select public.fn_committee_titles(id) from public.domains;

-- Who may see a unit's committees: its managers, and verified members of
-- churches in it.
create or replace function public.fn_may_see_committees(p_unit uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select coalesce(public.fn_is_unit_manager(p_unit), false)
      or coalesce(public.fn_person_in_unit(public.current_person_id(), p_unit), false);
$$;

-- ─── Reading ────────────────────────────────────────────────────────────────

create or replace function public.unit_committees(p_unit uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
begin
  if not public.fn_may_see_committees(p_unit) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  return jsonb_build_object(
    'unit_id', p_unit,
    'unit', (select name from public.org_units where id = p_unit),
    'can_manage', coalesce(public.fn_is_unit_manager(p_unit), false),
    'committees', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', c.id, 'name', c.name, 'type', c.committee_type, 'description', coalesce(c.description, ''),
               'is_active', c.is_active,
               'chair', (select public.fn_person_name(m.user_id) from public.committee_members m
                           join public.committee_titles t on t.id = m.title_id
                          where m.committee_id = c.id and m.is_current and t.title_category = 'chairman' limit 1),
               'members', (select count(*) from public.committee_members m where m.committee_id = c.id and m.is_current))
             order by not c.is_active, c.sort_order, c.name)
        from public.committees c where c.unit_id = p_unit), '[]'::jsonb));
end;
$$;

-- One committee: its seats, the titles it can give, and its history.
create or replace function public.committee(p_committee uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  c public.committees%rowtype;
begin
  select * into c from public.committees where id = p_committee;
  if not found then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if not public.fn_may_see_committees(c.unit_id) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  return jsonb_build_object(
    'id', c.id, 'name', c.name, 'type', c.committee_type, 'description', coalesce(c.description, ''),
    'is_active', c.is_active, 'unit_id', c.unit_id,
    'unit', (select name from public.org_units where id = c.unit_id),
    'church_id', public.fn_unit_church(c.unit_id),
    'can_manage', coalesce(public.fn_is_unit_manager(c.unit_id), false),
    'titles', coalesce((
      select jsonb_agg(jsonb_build_object('id', t.id, 'name', t.name, 'name_sw', coalesce(t.name_sw, ''),
                                          'category', t.title_category) order by t.sort_order, t.name)
        from public.committee_titles t
       where t.domain_id = c.domain_id and (t.committee_id is null or t.committee_id = c.id)), '[]'::jsonb),
    'seats', coalesce((
      select jsonb_agg(jsonb_build_object(
               'seat_id', m.id, 'person_id', m.user_id, 'name', public.fn_person_name(m.user_id),
               'title', coalesce(m.custom_title, t.name), 'title_sw', coalesce(t.name_sw, ''),
               'category', t.title_category, 'since', m.assigned_at)
             order by t.sort_order, public.fn_person_name(m.user_id))
        from public.committee_members m join public.committee_titles t on t.id = m.title_id
       where m.committee_id = c.id and m.is_current), '[]'::jsonb),
    'history', coalesce((
      select jsonb_agg(jsonb_build_object(
               'name', public.fn_person_name(m.user_id), 'title', coalesce(m.custom_title, t.name),
               'category', t.title_category, 'from', m.assigned_at, 'to', m.ended_at)
             order by m.ended_at desc nulls last, t.sort_order)
        from public.committee_members m join public.committee_titles t on t.id = m.title_id
       where m.committee_id = c.id and not m.is_current), '[]'::jsonb));
end;
$$;

-- ─── Managing (the unit's admins) ───────────────────────────────────────────

-- Creates (no p.id) or edits a committee. p: id, name, type, description.
create or replace function public.save_committee(p_unit uuid, p jsonb)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  v_id uuid := nullif(p ->> 'id', '')::uuid;
  v_name text := btrim(coalesce(p ->> 'name', ''));
  v_type text := coalesce(nullif(p ->> 'type', ''), 'general');
  v_domain uuid := (select domain_id from public.org_units where id = p_unit);
begin
  if v_domain is null then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if not coalesce(public.fn_is_unit_manager(p_unit), false) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if v_name = '' then
    raise exception 'name_required' using errcode = '22023';
  end if;
  if v_type not in ('women', 'men', 'youth', 'finance', 'disciplinary', 'pastoral', 'evangelism', 'education', 'general') then
    v_type := 'general';
  end if;
  if exists (select 1 from public.committees where unit_id = p_unit and lower(name) = lower(v_name)
               and id is distinct from v_id) then
    raise exception 'name_taken' using errcode = '22023';
  end if;
  perform public.fn_committee_titles(v_domain);
  if v_id is null then
    insert into public.committees (domain_id, unit_id, name, committee_type, description, created_by)
    values (v_domain, p_unit, v_name, v_type, nullif(btrim(coalesce(p ->> 'description', '')), ''),
            public.current_person_id())
    returning id into v_id;
    perform public.fn_audit('committee_created', 'committees', v_id, jsonb_build_object('name', v_name));
  else
    update public.committees
       set name = v_name, committee_type = v_type, description = nullif(btrim(coalesce(p ->> 'description', '')), '')
     where id = v_id and unit_id = p_unit;
    if not found then
      raise exception 'not_found' using errcode = '22023';
    end if;
  end if;
  return v_id;
end;
$$;

-- Gives someone a seat. Officer titles have one holder: the one before
-- them steps down. Someone already on the committee changes seat.
create or replace function public.set_committee_seat(p_committee uuid, p_person uuid, p_title uuid)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  c public.committees%rowtype;
  t public.committee_titles%rowtype;
  v_id uuid;
begin
  select * into c from public.committees where id = p_committee;
  if not found then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if not coalesce(public.fn_is_unit_manager(c.unit_id), false) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if not c.is_active then
    raise exception 'committee_closed' using errcode = '22023';
  end if;
  select * into t from public.committee_titles
   where id = p_title and domain_id = c.domain_id and (committee_id is null or committee_id = c.id);
  if not found then
    raise exception 'title_required' using errcode = '22023';
  end if;
  if not coalesce(public.fn_person_in_unit(p_person, c.unit_id), false) then
    raise exception 'not_member' using errcode = '22023';
  end if;
  if exists (select 1 from public.committee_members where committee_id = c.id and user_id = p_person
               and is_current and title_id = p_title) then
    return (select id from public.committee_members where committee_id = c.id and user_id = p_person and is_current);
  end if;

  update public.committee_members
     set is_current = false, ended_at = current_date
   where committee_id = c.id and is_current
     and (user_id = p_person or (t.title_category <> 'custom' and title_id = p_title));
  insert into public.committee_members (committee_id, user_id, title_id, assigned_at)
  values (c.id, p_person, p_title, current_date)
  returning id into v_id;
  perform public.fn_audit('committee_seat_set', 'committees', c.id,
                          jsonb_build_object('person', p_person, 'title', t.name));
  return v_id;
end;
$$;

-- Ends a seat; it stays in the committee's history.
create or replace function public.end_committee_seat(p_seat uuid)
returns void language plpgsql security definer set search_path = public as $$
declare
  m public.committee_members%rowtype;
begin
  select * into m from public.committee_members where id = p_seat;
  if not found then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if not coalesce(public.fn_is_unit_manager((select unit_id from public.committees where id = m.committee_id)), false) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  update public.committee_members set is_current = false, ended_at = current_date where id = p_seat and is_current;
  perform public.fn_audit('committee_seat_ended', 'committees', m.committee_id, jsonb_build_object('person', m.user_id));
end;
$$;

-- Closes a committee: every seat ends. Reopening starts it empty.
create or replace function public.set_committee_active(p_committee uuid, p_active boolean)
returns void language plpgsql security definer set search_path = public as $$
declare
  c public.committees%rowtype;
begin
  select * into c from public.committees where id = p_committee;
  if not found then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if not coalesce(public.fn_is_unit_manager(c.unit_id), false) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if not p_active then
    update public.committee_members set is_current = false, ended_at = current_date
     where committee_id = c.id and is_current;
  end if;
  update public.committees set is_active = p_active where id = c.id;
  perform public.fn_audit(case when p_active then 'committee_reopened' else 'committee_closed' end,
                          'committees', c.id, jsonb_build_object('name', c.name));
end;
$$;

-- People who may be given a seat (the unit's admins): verified members of
-- churches in the unit, matching a name.
create or replace function public.committee_candidates(p_committee uuid, p_query text default null)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_unit uuid := (select unit_id from public.committees where id = p_committee);
  v_q text := nullif(btrim(coalesce(p_query, '')), '');
begin
  if v_unit is null then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if not coalesce(public.fn_is_unit_manager(v_unit), false) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  return coalesce((
    select jsonb_agg(x order by x ->> 'name')
      from (
        select distinct on (m.user_id)
               jsonb_build_object('person_id', m.user_id, 'name', public.fn_person_name(m.user_id),
                                  'church', (select ou.name from public.org_units ou where ou.id = ch.unit_id)) x
          from public.memberships m join public.churches ch on ch.id = m.church_id
         where m.status = 'verified' and public.fn_person_in_unit(m.user_id, v_unit)
           and (v_q is null or public.fn_person_name(m.user_id) ilike '%' || v_q || '%')
           and not exists (select 1 from public.committee_members cm
                            where cm.committee_id = p_committee and cm.user_id = m.user_id and cm.is_current)
         order by m.user_id
         limit 40) s), '[]'::jsonb);
end;
$$;

revoke execute on function public.committee_candidates(uuid, text) from public, anon;
grant execute on function public.committee_candidates(uuid, text) to authenticated;

-- Committee tables are reached only through these functions.
alter table public.committees enable row level security;
alter table public.committee_members enable row level security;
alter table public.committee_titles enable row level security;

revoke execute on function public.fn_committee_titles(uuid), public.fn_may_see_committees(uuid)
  from public, anon, authenticated;
revoke execute on function public.unit_committees(uuid), public.committee(uuid), public.save_committee(uuid, jsonb),
  public.set_committee_seat(uuid, uuid, uuid), public.end_committee_seat(uuid), public.set_committee_active(uuid, boolean)
  from public, anon;
grant execute on function public.unit_committees(uuid), public.committee(uuid), public.save_committee(uuid, jsonb),
  public.set_committee_seat(uuid, uuid, uuid), public.end_committee_seat(uuid), public.set_committee_active(uuid, boolean)
  to authenticated;

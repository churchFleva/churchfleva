-- Leadership management on mobile (docs/leadership.md): titles, assigning
-- and ending leaders at any unit, and the officers of a church's
-- departments, groups and cells.
--
-- Who manages what:
--   * A church's leaders and its own titles: its church admins (and its
--     organisation's admins, who count as admins of every church).
--   * Leaders of a level above the church (province, national…): the
--     organisation's admins, and unit admins of that branch of the tree.
--   * The organisation's titles: its admins.
--   * A department's, group's or cell's officers: the church's admins, and
--     that team's leader (who can't replace themselves).
-- Ending a leadership closes it (is_current = false, ended_at); nothing is
-- deleted, so the history stays.

alter table public.leadership_titles
  add column if not exists is_singular boolean not null default false,
  add column if not exists is_active boolean not null default true;

alter table public.leadership_assignments
  add column if not exists assigned_by uuid references public.users(id) on delete set null,
  add column if not exists ended_by uuid references public.users(id) on delete set null,
  add column if not exists person_origin text
    check (person_origin in ('same_church', 'same_domain', 'external'));

-- is_singular: one holder at a time (assign_leader asks before replacing).
-- Pastors, elders and deacons may be many.

-- ─── Who may do what ────────────────────────────────────────────────────────

-- The church whose unit this is, if any.
create or replace function public.fn_unit_church(p_unit uuid)
returns uuid language sql stable security definer set search_path = public as $$
  select id from public.churches where unit_id = p_unit;
$$;

-- An organisation admin, or a unit admin of this unit or one above it.
create or replace function public.fn_is_unit_admin(p_unit uuid)
returns boolean language sql stable security definer set search_path = public as $$
  with recursive up as (
    select u.id, u.parent_unit_id, u.domain_id, 0 as depth from public.org_units u where u.id = p_unit
    union all
    select u.id, u.parent_unit_id, u.domain_id, up.depth + 1
      from up join public.org_units u on u.id = up.parent_unit_id where up.depth < 12)
  select public.fn_is_domain_admin((select domain_id from public.org_units where id = p_unit))
      or exists (select 1 from public.org_unit_roles r join up on up.id = r.unit_id
                  where r.user_id = public.current_person_id() and r.is_active
                    and (r.expires_at is null or r.expires_at > now())
                    and r.role_category_id in (1, 2, 3));
$$;

-- May add or end leaders at this unit.
create or replace function public.fn_may_manage_leaders(p_unit uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select case when public.fn_unit_church(p_unit) is not null
              then public.fn_is_church_admin(public.fn_unit_church(p_unit))
              else public.fn_is_unit_admin(p_unit) end;
$$;

-- A title may be given at this unit: same organisation, active, the right
-- kind of level, and (for a church's own title) this church.
create or replace function public.fn_title_fits(p_title uuid, p_unit uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.leadership_titles t
      join public.org_units u on u.id = p_unit and u.domain_id = t.domain_id
     where t.id = p_title and t.is_active
       and (t.unit_id is null or t.unit_id = p_unit)
       and (t.level_scope = 'all'
            or (t.level_scope = 'local_church') = (public.fn_unit_church(p_unit) is not null)
               and t.level_scope in ('local_church', 'above_church')));
$$;

-- Where a person may come from for this title at this unit
-- (docs/leadership.md, "Allowed origins by category"): 'church' (members of
-- this church only), 'domain' (anyone in the organisation), or
-- 'domain_or_external' (also an officer without an account).
create or replace function public.fn_title_origins(p_title uuid, p_unit uuid)
returns text language sql stable security definer set search_path = public as $$
  select case
    when pc.code = 'administrative' then 'domain_or_external'
    when public.fn_unit_church(p_unit) is null then 'domain'
    else 'church' end
    from public.leadership_titles t
    left join public.platform_role_categories pc on pc.id = t.platform_category_id
   where t.id = p_title;
$$;

-- A person's organisation: their church's, or the one on their record.
create or replace function public.fn_person_domain(p_person uuid)
returns uuid language sql stable security definer set search_path = public as $$
  select coalesce((select c.domain_id from public.churches c where c.id = public.fn_person_church(p_person)),
                  (select domain_id from public.users where id = p_person));
$$;

-- ─── Reading ────────────────────────────────────────────────────────────────

-- The categories a title can be filed under.
create or replace function public.leadership_categories()
returns jsonb language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(jsonb_build_object(
           'code', code, 'label', label, 'label_sw', coalesce(label_sw, label),
           'scope', coalesce(scope_constraint, '')) order by sort_order), '[]'::jsonb)
    from public.platform_role_categories
   where code in ('oversight_episcopal', 'pastoral_position', 'pastoral_certified', 'elder', 'deacon',
                  'administrative', 'dept_committee', 'group_committee', 'cell_committee', 'cell_leader');
$$;

-- Everything the Leadership screen shows for one unit. For those who may
-- manage it.
create or replace function public.leadership_overview(p_unit uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  u public.org_units%rowtype;
  v_church uuid;
begin
  select * into u from public.org_units where id = p_unit;
  if not found then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if not public.fn_may_manage_leaders(p_unit) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  v_church := public.fn_unit_church(p_unit);

  return jsonb_build_object(
    'unit', jsonb_build_object(
      'id', u.id, 'name', u.name, 'domain_id', u.domain_id, 'church_id', v_church,
      'level', (select label from public.org_levels where id = u.level_id),
      'organisation', (select coalesce(short_name, upper(slug)) from public.domains where id = u.domain_id)),
    'can_manage_titles', public.fn_is_domain_admin(u.domain_id),
    'leaders', coalesce((
      select jsonb_agg(jsonb_build_object(
               'assignment_id', a.id,
               'person_id', a.user_id,
               'name', coalesce(public.fn_person_name(a.user_id), o.full_name),
               'external', a.user_id is null,
               'title_id', t.id, 'title', t.title, 'title_sw', coalesce(t.title_sw, t.title),
               'category', pc.code,
               'since', a.assigned_at,
               'from_church', case when a.user_id is not null
                                     and public.fn_person_church(a.user_id) is distinct from v_church
                                   then (select ou.name from public.churches c join public.org_units ou on ou.id = c.unit_id
                                          where c.id = public.fn_person_church(a.user_id)) end)
             order by t.sort_order nulls last, t.title, coalesce(public.fn_person_name(a.user_id), o.full_name))
        from public.leadership_assignments a
        join public.leadership_titles t on t.id = a.title_id
        left join public.platform_role_categories pc on pc.id = t.platform_category_id
        left join public.external_officers o on o.id = a.external_officer_id
       where a.unit_id = p_unit and a.is_current), '[]'::jsonb),
    'titles', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', t.id, 'title', t.title, 'title_sw', coalesce(t.title_sw, t.title),
               'category', pc.code, 'category_label', pc.label,
               'scope', t.level_scope, 'singular', t.is_singular,
               'church_only', t.unit_id is not null,
               'origins', public.fn_title_origins(t.id, p_unit),
               'holders', (select count(*) from public.leadership_assignments a
                            where a.title_id = t.id and a.unit_id = p_unit and a.is_current))
             order by t.sort_order nulls last, t.title)
        from public.leadership_titles t
        left join public.platform_role_categories pc on pc.id = t.platform_category_id
       where public.fn_title_fits(t.id, p_unit)), '[]'::jsonb),
    'history', coalesce((
      select jsonb_agg(h order by h ->> 'until' desc)
        from (select jsonb_build_object(
                       'name', coalesce(public.fn_person_name(a.user_id), o.full_name),
                       'title', t.title,
                       'since', a.assigned_at, 'until', a.ended_at) as h
                from public.leadership_assignments a
                join public.leadership_titles t on t.id = a.title_id
                left join public.external_officers o on o.id = a.external_officer_id
               where a.unit_id = p_unit and not a.is_current
               order by a.ended_at desc nulls last limit 20) x), '[]'::jsonb),
    'teams', case when v_church is not null then coalesce((
      select jsonb_agg(x order by x ->> 'kind', x ->> 'name') from (
        select jsonb_build_object(
                 'kind', 'department', 'id', d.id, 'name', d.name,
                 'leader', case when d.leader_id is null then null else jsonb_build_object(
                   'person_id', d.leader_id, 'name', public.fn_person_name(d.leader_id)) end,
                 'officers', coalesce((
                   select jsonb_agg(jsonb_build_object('person_id', m.user_id, 'name', public.fn_person_name(m.user_id),
                                                       'role', m.role) order by m.role)
                     from public.department_members m
                    where m.department_id = d.id and m.role in ('vice', 'secretary', 'treasurer')), '[]'::jsonb)) as x
          from public.departments d where d.unit_id = p_unit and d.is_active
        union all
        select jsonb_build_object(
                 'kind', 'group', 'id', g.id, 'name', g.name,
                 'leader', case when g.leader_id is null then null else jsonb_build_object(
                   'person_id', g.leader_id, 'name', public.fn_person_name(g.leader_id)) end,
                 'officers', coalesce((
                   select jsonb_agg(jsonb_build_object('person_id', m.user_id, 'name', public.fn_person_name(m.user_id),
                                                       'role', m.role) order by m.role)
                     from public.group_members m
                    where m.group_id = g.id and m.role in ('vice', 'secretary', 'treasurer')), '[]'::jsonb))
          from public.groups g where g.unit_id = p_unit and g.is_active
        union all
        select jsonb_build_object(
                 'kind', 'cell', 'id', x.id, 'name', x.name,
                 'leader', case when x.leader_id is null then null else jsonb_build_object(
                   'person_id', x.leader_id, 'name', public.fn_person_name(x.leader_id)) end,
                 'officers', '[]'::jsonb)
          from public.cells x where x.church_id = v_church and x.is_active) y), '[]'::jsonb) end);
end;
$$;

-- People who may be given this title here, matching the search: this
-- church's members, or anyone in the organisation, as the title allows.
-- With no search, a church's own members (first 30).
create or replace function public.leadership_candidates(p_unit uuid, p_title uuid, p_query text default null)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_q text := nullif(btrim(coalesce(p_query, '')), '');
  v_church uuid := public.fn_unit_church(p_unit);
  v_domain uuid := (select domain_id from public.org_units where id = p_unit);
  v_origins text;
begin
  if not public.fn_may_manage_leaders(p_unit) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  v_origins := coalesce(public.fn_title_origins(p_title, p_unit), 'church');
  if v_q is null and v_church is null then
    return '[]'::jsonb;
  end if;
  return coalesce((
    select jsonb_agg(x order by (x ->> 'same_church')::boolean desc, x ->> 'name')
      from (
        select jsonb_build_object(
                 'person_id', p.id,
                 'name', public.fn_person_name(p.id),
                 'church', (select ou.name from public.churches c join public.org_units ou on ou.id = c.unit_id
                             where c.id = m.church_id),
                 'same_church', m.church_id = v_church) as x
          from public.memberships m
          join public.users p on p.id = m.user_id
          join public.churches c on c.id = m.church_id
         where m.status = 'verified'
           and (case when v_origins = 'church' then m.church_id = v_church
                     else c.domain_id = v_domain end)
           and (v_q is null
                or public.fn_person_name(p.id) ilike '%' || v_q || '%'
                or coalesce(p.phone, '') like '%' || regexp_replace(v_q, '\D', '', 'g') || '%'
                   and length(regexp_replace(v_q, '\D', '', 'g')) >= 4)
         order by m.church_id = v_church desc, public.fn_person_name(p.id)
         limit 30) y), '[]'::jsonb);
end;
$$;

-- ─── Titles ─────────────────────────────────────────────────────────────────

-- Adds or edits a title. p: id (to edit), domain_id, church_unit_id (a
-- church's own title), title, title_sw, category, level_scope ('church' or
-- 'above_church'), singular.
create or replace function public.save_leadership_title(p jsonb)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  v_id uuid := nullif(p ->> 'id', '')::uuid;
  v_domain uuid := nullif(p ->> 'domain_id', '')::uuid;
  v_church_unit uuid := nullif(p ->> 'church_unit_id', '')::uuid;
  v_title text := btrim(coalesce(p ->> 'title', ''));
  v_category smallint;
  v_cat_scope text;
  v_scope text := case p ->> 'level_scope' when 'above_church' then 'above_church' else 'local_church' end;
  t public.leadership_titles%rowtype;
begin
  if v_id is not null then
    select * into t from public.leadership_titles where id = v_id;
    if not found then
      raise exception 'not_found' using errcode = '22023';
    end if;
    v_domain := t.domain_id;
    v_church_unit := t.unit_id;
  end if;
  if v_church_unit is not null then
    v_domain := (select domain_id from public.org_units where id = v_church_unit);
    v_scope := 'local_church';
    if public.fn_unit_church(v_church_unit) is null or not public.fn_may_manage_leaders(v_church_unit) then
      raise exception 'not_allowed' using errcode = '42501';
    end if;
  elsif v_domain is null or not public.fn_is_domain_admin(v_domain) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if v_title = '' then
    raise exception 'title_required' using errcode = '22023';
  end if;
  select id, coalesce(scope_constraint, '') into v_category, v_cat_scope
    from public.platform_role_categories where code = p ->> 'category'
     and code in ('oversight_episcopal', 'pastoral_position', 'pastoral_certified', 'elder', 'deacon',
                  'administrative', 'dept_committee', 'group_committee', 'cell_committee', 'cell_leader');
  if v_category is null then
    raise exception 'category_required' using errcode = '22023';
  end if;
  -- Pastors, elders and deacons belong to a church; oversight to the levels
  -- above it.
  if p ->> 'category' = 'oversight_episcopal' then
    v_scope := 'above_church';
  elsif v_cat_scope = 'local_church' then
    v_scope := 'local_church';
  end if;
  if exists (select 1 from public.leadership_titles x
              where x.domain_id = v_domain and x.is_active and lower(x.title) = lower(v_title)
                and x.id is distinct from v_id
                and (x.unit_id is null or x.unit_id = v_church_unit)) then
    raise exception 'title_exists' using errcode = '23505';
  end if;

  if v_id is null then
    insert into public.leadership_titles (domain_id, unit_id, title, title_sw, platform_category_id,
                                          level_scope, is_singular, sort_order)
    values (v_domain, v_church_unit, v_title, nullif(btrim(coalesce(p ->> 'title_sw', '')), ''),
            v_category, v_scope, coalesce((p ->> 'singular')::boolean, false),
            coalesce((select max(sort_order) + 1 from public.leadership_titles where domain_id = v_domain), 1))
    returning id into v_id;
  else
    update public.leadership_titles
       set title = v_title, title_sw = nullif(btrim(coalesce(p ->> 'title_sw', '')), ''),
           platform_category_id = v_category, level_scope = v_scope,
           is_singular = coalesce((p ->> 'singular')::boolean, is_singular)
     where id = v_id;
  end if;
  perform public.fn_audit('leadership_title_saved', 'leadership_titles', v_id,
                          jsonb_build_object('title', v_title));
  return v_id;
end;
$$;

-- Removes a title nobody holds. One that was held before is kept for the
-- history, hidden from new assignments.
create or replace function public.retire_leadership_title(p_title uuid)
returns void language plpgsql security definer set search_path = public as $$
declare
  t public.leadership_titles%rowtype;
begin
  select * into t from public.leadership_titles where id = p_title;
  if not found then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if not (case when t.unit_id is not null then public.fn_may_manage_leaders(t.unit_id)
               else public.fn_is_domain_admin(t.domain_id) end) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if exists (select 1 from public.leadership_assignments where title_id = p_title and is_current) then
    raise exception 'title_in_use' using errcode = '22023';
  end if;
  if exists (select 1 from public.leadership_assignments where title_id = p_title) then
    update public.leadership_titles set is_active = false where id = p_title;
  else
    delete from public.leadership_titles where id = p_title;
  end if;
  perform public.fn_audit('leadership_title_retired', 'leadership_titles', p_title,
                          jsonb_build_object('title', t.title));
end;
$$;

-- ─── Assigning ──────────────────────────────────────────────────────────────

-- Gives a title at a unit to a person, or to an officer without an account
-- (p_external: name, phone, email; officer titles only). A single-holder
-- title someone already holds needs p_replace, which ends their term.
-- Returns the assignment id and who was replaced.
create or replace function public.assign_leader(p_unit uuid, p_title uuid, p_person uuid default null,
                                                p_external jsonb default null, p_replace boolean default false)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  v_church uuid := public.fn_unit_church(p_unit);
  v_domain uuid := (select domain_id from public.org_units where id = p_unit);
  v_origins text;
  v_origin text;
  t public.leadership_titles%rowtype;
  v_current public.leadership_assignments%rowtype;
  v_external uuid;
  v_id uuid;
  v_replaced text;
begin
  if not public.fn_may_manage_leaders(p_unit) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  select * into t from public.leadership_titles where id = p_title;
  if not found or not public.fn_title_fits(p_title, p_unit) then
    raise exception 'title_not_here' using errcode = '22023';
  end if;
  v_origins := public.fn_title_origins(p_title, p_unit);

  if p_person is not null then
    if public.fn_person_church(p_person) is not distinct from v_church and v_church is not null
       and exists (select 1 from public.memberships where user_id = p_person and church_id = v_church
                     and status = 'verified') then
      v_origin := 'same_church';
    elsif public.fn_person_domain(p_person) = v_domain
          and exists (select 1 from public.memberships m join public.churches c on c.id = m.church_id
                       where m.user_id = p_person and m.status = 'verified' and c.domain_id = v_domain) then
      v_origin := 'same_domain';
    else
      raise exception 'person_not_eligible' using errcode = '22023';
    end if;
    if v_origins = 'church' and v_origin <> 'same_church' then
      raise exception 'person_not_eligible' using errcode = '22023';
    end if;
    if exists (select 1 from public.leadership_assignments
                where unit_id = p_unit and title_id = p_title and user_id = p_person and is_current) then
      raise exception 'already_holds' using errcode = '22023';
    end if;
  elsif p_external is not null then
    if v_origins <> 'domain_or_external' then
      raise exception 'external_not_allowed' using errcode = '22023';
    end if;
    if btrim(coalesce(p_external ->> 'name', '')) = '' then
      raise exception 'name_required' using errcode = '22023';
    end if;
    v_origin := 'external';
  else
    raise exception 'person_required' using errcode = '22023';
  end if;

  -- One holder at a time for a single-holder title.
  perform 1 from public.org_units where id = p_unit for update;
  if t.is_singular then
    select * into v_current from public.leadership_assignments
     where unit_id = p_unit and title_id = p_title and is_current limit 1;
    if found then
      v_replaced := coalesce(public.fn_person_name(v_current.user_id),
                             (select full_name from public.external_officers where id = v_current.external_officer_id));
      if not p_replace then
        raise exception 'title_taken' using errcode = '22023', detail = v_replaced;
      end if;
      update public.leadership_assignments
         set is_current = false, ended_at = current_date, ended_by = public.current_person_id(),
             updated_at = now()
       where id = v_current.id;
    end if;
  end if;

  if v_origin = 'external' then
    insert into public.external_officers (domain_id, unit_id, full_name, title, phone, email)
    values (v_domain, p_unit, btrim(p_external ->> 'name'), t.title,
            nullif(btrim(coalesce(p_external ->> 'phone', '')), ''),
            nullif(btrim(coalesce(p_external ->> 'email', '')), ''))
    returning id into v_external;
  end if;
  insert into public.leadership_assignments (unit_id, title_id, user_id, external_officer_id, assigned_at,
                                             is_current, assigned_by, person_origin)
  values (p_unit, p_title, p_person, v_external, current_date, true, public.current_person_id(), v_origin)
  returning id into v_id;

  perform public.fn_audit('leader_assigned', 'leadership_assignments', v_id,
                          jsonb_build_object('title', t.title, 'person', p_person, 'external', v_external,
                                             'replaced', v_replaced));
  return jsonb_build_object('assignment_id', v_id, 'replaced', v_replaced);
end;
$$;

-- Ends someone's term. Kept in the history.
create or replace function public.end_leadership(p_assignment uuid, p_note text default null)
returns void language plpgsql security definer set search_path = public as $$
declare
  a public.leadership_assignments%rowtype;
begin
  select * into a from public.leadership_assignments where id = p_assignment for update;
  if not found or not a.is_current then
    raise exception 'not_current' using errcode = '22023';
  end if;
  if not public.fn_may_manage_leaders(a.unit_id) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  update public.leadership_assignments
     set is_current = false, ended_at = current_date, ended_by = public.current_person_id(),
         notes = coalesce(nullif(btrim(coalesce(p_note, '')), ''), notes), updated_at = now()
   where id = a.id;
  perform public.fn_audit('leader_removed', 'leadership_assignments', a.id,
                          jsonb_build_object('note', p_note));
end;
$$;

-- ─── Officers of departments, groups and cells ──────────────────────────────

-- Sets a member's role in a team: 'leader', 'vice', 'secretary' or
-- 'treasurer' (cells: leader only), or 'none' to take it away. They must be
-- a verified member of the church; they join the team if they weren't in it.
create or replace function public.set_team_officer(p_kind text, p_team uuid, p_person uuid, p_role text)
returns void language plpgsql security definer set search_path = public as $$
declare
  v_church uuid;
  v_leader uuid;
  v_name text;
begin
  if p_kind = 'department' then
    select c.id, d.leader_id, d.name into v_church, v_leader, v_name
      from public.departments d join public.churches c on c.unit_id = d.unit_id where d.id = p_team;
  elsif p_kind = 'group' then
    select c.id, g.leader_id, g.name into v_church, v_leader, v_name
      from public.groups g join public.churches c on c.unit_id = g.unit_id where g.id = p_team;
  elsif p_kind = 'cell' then
    select church_id, leader_id, name into v_church, v_leader, v_name from public.cells where id = p_team;
  end if;
  if v_church is null then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if p_role not in ('leader', 'vice', 'secretary', 'treasurer', 'none') then
    raise exception 'role_required' using errcode = '22023';
  end if;
  if p_kind = 'cell' and p_role not in ('leader', 'none') then
    raise exception 'not_for_cells' using errcode = '22023';
  end if;
  -- The church's admins; or the team's leader, for its other officers.
  if not (public.fn_is_church_admin(v_church)
          or (v_leader = public.current_person_id() and p_role <> 'leader' and p_person <> v_leader)) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if not exists (select 1 from public.memberships where user_id = p_person and church_id = v_church
                   and status = 'verified') then
    raise exception 'not_member' using errcode = '22023';
  end if;

  if p_kind = 'department' then
    if p_role = 'leader' then
      update public.departments set leader_id = p_person, updated_at = now() where id = p_team;
    elsif p_role = 'none' and v_leader = p_person then
      update public.departments set leader_id = null, updated_at = now() where id = p_team;
    end if;
    insert into public.department_members (department_id, user_id, role)
    values (p_team, p_person, case when p_role in ('none', 'leader') then case when p_role = 'leader' then 'chairman' else 'member' end else p_role end)
    on conflict (department_id, user_id) do update set role = excluded.role;
  elsif p_kind = 'group' then
    if p_role = 'leader' then
      update public.groups set leader_id = p_person, updated_at = now() where id = p_team;
    elsif p_role = 'none' and v_leader = p_person then
      update public.groups set leader_id = null, updated_at = now() where id = p_team;
    end if;
    insert into public.group_members (group_id, user_id, role)
    values (p_team, p_person, case when p_role in ('none', 'leader') then case when p_role = 'leader' then 'leader' else 'member' end else p_role end)
    on conflict (group_id, user_id) do update set role = excluded.role;
  else
    if p_role = 'leader' then
      update public.cell_members set is_leader = false where cell_id = p_team and user_id = v_leader;
      update public.cells set leader_id = p_person, updated_at = now() where id = p_team;
      insert into public.cell_members (cell_id, user_id, is_leader) values (p_team, p_person, true)
      on conflict (cell_id, user_id) do update set is_leader = true;
    elsif v_leader = p_person then
      update public.cells set leader_id = null, updated_at = now() where id = p_team;
      update public.cell_members set is_leader = false where cell_id = p_team and user_id = p_person;
    end if;
  end if;

  perform public.fn_audit('team_officer_set', p_kind || 's', p_team,
                          jsonb_build_object('person', p_person, 'role', p_role));
end;
$$;

-- ─── The Directory says who may manage a page ───────────────────────────────
alter function public.directory_unit(uuid) rename to fn_directory_unit_base;
revoke execute on function public.fn_directory_unit_base(uuid) from public, anon, authenticated;

create or replace function public.directory_unit(p_unit uuid)
returns jsonb language sql stable security definer set search_path = public as $$
  select public.fn_directory_unit_base(p_unit)
         || jsonb_build_object('can_manage_leaders', public.fn_may_manage_leaders(p_unit));
$$;

-- ─── Where to start, and the full list of titles ────────────────────────────

-- The unit the caller manages leaders for: an organisation's top unit (when
-- p_domain is given and they administer it), else their own church's.
create or replace function public.leadership_home(p_domain uuid default null)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_unit uuid;
  v_church uuid;
begin
  if p_domain is not null then
    select u.id into v_unit from public.org_units u join public.org_levels l on l.id = u.level_id
     where u.domain_id = p_domain and u.is_active order by l.level_num, u.created_at limit 1;
  else
    v_church := public.fn_person_church(public.current_person_id());
    select unit_id into v_unit from public.churches where id = v_church;
  end if;
  if v_unit is null or not public.fn_may_manage_leaders(v_unit) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  return jsonb_build_object('unit_id', v_unit);
end;
$$;

-- An organisation's titles, and a church's own (p_church_unit). Editable:
-- the organisation's for its admins; a church's own for its admins.
create or replace function public.leadership_titles_list(p_domain uuid, p_church_unit uuid default null)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_org_admin boolean := public.fn_is_domain_admin(p_domain);
  v_church_admin boolean := p_church_unit is not null and public.fn_may_manage_leaders(p_church_unit)
                            and (select domain_id from public.org_units where id = p_church_unit) = p_domain;
begin
  if not (v_org_admin or v_church_admin) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  return jsonb_build_object(
    'can_edit_shared', v_org_admin,
    'titles', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', t.id, 'title', t.title, 'title_sw', coalesce(t.title_sw, t.title),
               'category', pc.code, 'category_label', pc.label,
               'scope', t.level_scope, 'singular', t.is_singular,
               'church_only', t.unit_id is not null,
               'editable', case when t.unit_id is null then v_org_admin else v_church_admin end,
               'holders', (select count(*) from public.leadership_assignments a
                            where a.title_id = t.id and a.is_current))
             order by t.unit_id is not null, t.level_scope, t.sort_order nulls last, t.title)
        from public.leadership_titles t
        left join public.platform_role_categories pc on pc.id = t.platform_category_id
       where t.domain_id = p_domain and t.is_active
         and (t.unit_id is null or t.unit_id = p_church_unit)), '[]'::jsonb));
end;
$$;

-- The overview, plus the units directly below a level (to go down the tree).
alter function public.leadership_overview(uuid) rename to fn_leadership_overview_base;
revoke execute on function public.fn_leadership_overview_base(uuid) from public, anon, authenticated;

create or replace function public.leadership_overview(p_unit uuid)
returns jsonb language sql stable security definer set search_path = public as $$
  select public.fn_leadership_overview_base(p_unit) || jsonb_build_object(
    'children', coalesce((
      select jsonb_agg(jsonb_build_object('id', x.id, 'name', x.name, 'level', l.label,
                                          'is_church', c.id is not null)
                       order by c.id is not null, x.name)
        from public.org_units x
        join public.org_levels l on l.id = x.level_id
        left join public.churches c on c.unit_id = x.id
       where x.parent_unit_id = p_unit and x.is_active and (c.id is null or c.is_verified)), '[]'::jsonb));
$$;

revoke execute on function public.leadership_home(uuid), public.leadership_titles_list(uuid, uuid),
  public.leadership_overview(uuid) from public, anon;
grant execute on function public.leadership_home(uuid), public.leadership_titles_list(uuid, uuid),
  public.leadership_overview(uuid) to authenticated;

-- ─── Grants ─────────────────────────────────────────────────────────────────
revoke execute on function public.fn_unit_church(uuid), public.fn_is_unit_admin(uuid),
  public.fn_may_manage_leaders(uuid), public.fn_title_fits(uuid, uuid), public.fn_title_origins(uuid, uuid),
  public.fn_person_domain(uuid)
  from public, anon, authenticated;
revoke execute on function public.leadership_categories(), public.leadership_overview(uuid),
  public.leadership_candidates(uuid, uuid, text), public.save_leadership_title(jsonb),
  public.retire_leadership_title(uuid), public.assign_leader(uuid, uuid, uuid, jsonb, boolean),
  public.end_leadership(uuid, text), public.set_team_officer(text, uuid, uuid, text),
  public.directory_unit(uuid)
  from public, anon;
grant execute on function public.leadership_categories(), public.leadership_overview(uuid),
  public.leadership_candidates(uuid, uuid, text), public.save_leadership_title(jsonb),
  public.retire_leadership_title(uuid), public.assign_leader(uuid, uuid, uuid, jsonb, boolean),
  public.end_leadership(uuid, text), public.set_team_officer(text, uuid, uuid, text),
  public.directory_unit(uuid)
  to authenticated;

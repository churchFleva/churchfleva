-- Members management on mobile (docs/membership.md): a church's admins add
-- members who don't use the app, edit the records the church keeps, put
-- people in departments, groups and cells, set up families, suspend or mark
-- someone as left, and transfer members to another church in the
-- organisation. Members choose who sees their own details.
--
-- Rules:
--   * Everything here is for the church's admins (fn_is_church_admin, which
--     includes the organisation's admins). A team's leader may also add and
--     remove people in their own team.
--   * A person who uses the app owns their profile: admins edit only the
--     church's own fields for them (member number, date joined). Records
--     nobody signs in with are the church's to edit.
--   * Transfers (docs/membership.md, "Member transfer") are started by the
--     source church's admins with a reason of at least 10 characters, and
--     accepted or declined (with a reason) by the target church's admins.
--     On acceptance the person's church changes, their roles at the old
--     church end, and they are verified at the new one at once.

alter table public.member_transfer_requests drop constraint if exists member_transfer_requests_status_check;
alter table public.member_transfer_requests add constraint member_transfer_requests_status_check
  check (status in ('pending', 'approved', 'rejected', 'escalated', 'cancelled'));

-- ─── Helpers ────────────────────────────────────────────────────────────────

-- A member's membership row at a church, any status.
create or replace function public.fn_membership(p_church uuid, p_person uuid)
returns public.memberships language sql stable security definer set search_path = public as $$
  select * from public.memberships where church_id = p_church and user_id = p_person;
$$;

-- Ends a person's roles at a church: leadership terms there, and leading or
-- belonging to its departments, groups and cells.
create or replace function public.fn_clear_church_roles(p_church uuid, p_person uuid)
returns void language plpgsql security definer set search_path = public as $$
declare
  v_unit uuid := (select unit_id from public.churches where id = p_church);
begin
  update public.leadership_assignments
     set is_current = false, ended_at = current_date, ended_by = public.current_person_id(), updated_at = now()
   where unit_id = v_unit and user_id = p_person and is_current;
  update public.departments set leader_id = null, updated_at = now() where unit_id = v_unit and leader_id = p_person;
  update public.groups set leader_id = null, updated_at = now() where unit_id = v_unit and leader_id = p_person;
  update public.cells set leader_id = null, updated_at = now() where church_id = p_church and leader_id = p_person;
  delete from public.department_members dm using public.departments d
   where d.id = dm.department_id and d.unit_id = v_unit and dm.user_id = p_person;
  delete from public.group_members gm using public.groups g
   where g.id = gm.group_id and g.unit_id = v_unit and gm.user_id = p_person;
  delete from public.cell_members cm using public.cells x
   where x.id = cm.cell_id and x.church_id = p_church and cm.user_id = p_person;
end;
$$;

create or replace function public.fn_recount_members(p_church uuid)
returns void language sql security definer set search_path = public as $$
  update public.churches set member_count = (
    select count(*) from public.memberships where church_id = p_church and status = 'verified')
   where id = p_church;
$$;

-- ─── One member, as an admin sees them ──────────────────────────────────────

create or replace function public.church_member(p_church uuid, p_person uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  p public.users%rowtype;
  m public.memberships%rowtype;
  v_unit uuid := (select unit_id from public.churches where id = p_church);
  v_family uuid;
begin
  if not public.fn_is_church_admin(p_church) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  m := public.fn_membership(p_church, p_person);
  select * into p from public.users where id = p_person;
  if m.id is null or p.id is null then
    raise exception 'not_member' using errcode = '22023';
  end if;
  select fm.family_id into v_family from public.family_members fm
    join public.family_units f on f.id = fm.family_id
   where fm.user_id = p_person and f.church_id = p_church limit 1;

  return jsonb_build_object(
    'person_id', p.id,
    'name', public.fn_person_name(p.id),
    'first_name', coalesce(p.first_name, ''), 'middle_name', coalesce(p.middle_name, ''),
    'surname', coalesce(p.surname, p.last_name, ''),
    'gender', (select code from public.genders where id = p.gender_id),
    'date_of_birth', p.date_of_birth,
    'phone', coalesce(p.phone, ''), 'email', coalesce(p.email, ''),
    'area', coalesce(p.home_area, ''), 'city', coalesce(p.city, ''),
    'has_login', p.auth_user_id is not null,
    'is_me', p.id = public.current_person_id(),
    'is_admin', m.is_admin,
    'status', m.status,
    'joined_at', m.joined_at,
    'member_number', coalesce(m.member_number, ''),
    'titles', coalesce((
      select jsonb_agg(t.title order by t.sort_order nulls last)
        from public.leadership_assignments a join public.leadership_titles t on t.id = a.title_id
       where a.unit_id = v_unit and a.user_id = p.id and a.is_current), '[]'::jsonb),
    'teams', coalesce((
      select jsonb_agg(x order by x ->> 'kind', x ->> 'name') from (
        select jsonb_build_object('kind', 'department', 'id', d.id, 'name', d.name,
                 'member', exists (select 1 from public.department_members dm where dm.department_id = d.id and dm.user_id = p.id),
                 'leads', d.leader_id = p.id) as x
          from public.departments d where d.unit_id = v_unit and d.is_active
        union all
        select jsonb_build_object('kind', 'group', 'id', g.id, 'name', g.name,
                 'member', exists (select 1 from public.group_members gm where gm.group_id = g.id and gm.user_id = p.id),
                 'leads', g.leader_id = p.id)
          from public.groups g where g.unit_id = v_unit and g.is_active
        union all
        select jsonb_build_object('kind', 'cell', 'id', c.id, 'name', c.name,
                 'member', exists (select 1 from public.cell_members cm where cm.cell_id = c.id and cm.user_id = p.id),
                 'leads', c.leader_id = p.id)
          from public.cells c where c.church_id = p_church and c.is_active) y), '[]'::jsonb),
    'family', case when v_family is null then null else jsonb_build_object(
      'id', v_family,
      'name', (select family_name from public.family_units where id = v_family),
      'members', coalesce((
        select jsonb_agg(jsonb_build_object('person_id', fm.user_id,
                                            'name', coalesce(public.fn_person_name(fm.user_id), fm.full_name),
                                            'relationship', fm.relationship_type)
                         order by fm.is_head desc, fm.relationship_type, fm.full_name)
          from public.family_members fm where fm.family_id = v_family), '[]'::jsonb)) end,
    'families', coalesce((
      select jsonb_agg(jsonb_build_object('id', f.id, 'name', f.family_name) order by f.family_name)
        from public.family_units f where f.church_id = p_church), '[]'::jsonb),
    'transfer', (
      select jsonb_build_object('id', r.id, 'to', (select u.name from public.churches c join public.org_units u on u.id = c.unit_id
                                                     where c.id = r.to_church_id),
                                'reason', r.reason, 'since', r.created_at)
        from public.member_transfer_requests r
       where r.user_id = p.id and r.from_church_id = p_church and r.status = 'pending' limit 1),
    'transfers', coalesce((
      select jsonb_agg(jsonb_build_object(
               'from', (select u.name from public.churches c join public.org_units u on u.id = c.unit_id where c.id = r.from_church_id),
               'to', (select u.name from public.churches c join public.org_units u on u.id = c.unit_id where c.id = r.to_church_id),
               'status', r.status, 'at', coalesce(r.resolved_at, r.created_at)) order by r.created_at desc)
        from public.member_transfer_requests r
       where r.user_id = p.id and p_church in (r.from_church_id, r.to_church_id)), '[]'::jsonb));
end;
$$;

-- ─── Adding and editing ─────────────────────────────────────────────────────

-- Adds someone who doesn't use the app as a verified member. p: first_name,
-- middle_name, surname, gender, date_of_birth, phone, email, area, city,
-- member_number, family_id + relationship (head, spouse, child, parent,
-- other), force (add even if they look like an existing member).
create or replace function public.add_church_member(p_church uuid, p jsonb)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  v_domain uuid := (select domain_id from public.churches where id = p_church);
  v_first text := btrim(coalesce(p ->> 'first_name', ''));
  v_surname text := btrim(coalesce(p ->> 'surname', ''));
  v_middle text := nullif(btrim(coalesce(p ->> 'middle_name', '')), '');
  v_dob date := nullif(p ->> 'date_of_birth', '')::date;
  v_phone text := nullif(btrim(coalesce(p ->> 'phone', '')), '');
  v_full text;
  v_id uuid;
  v_family uuid := nullif(p ->> 'family_id', '')::uuid;
begin
  if v_domain is null or not public.fn_is_church_admin(p_church) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if v_first = '' or v_surname = '' then
    raise exception 'name_required' using errcode = '22023';
  end if;
  v_full := concat_ws(' ', v_first, v_middle, v_surname);
  -- The same person twice? Same names, or the same phone, in this church.
  if not coalesce((p ->> 'force')::boolean, false) and exists (
    select 1 from public.memberships m join public.users u on u.id = m.user_id
     where m.church_id = p_church and m.status in ('verified', 'unverified', 'pending', 'suspended')
       and ((public.fn_norm_name(public.fn_person_name(u.id)) = public.fn_norm_name(v_full)
             and (v_dob is null or u.date_of_birth is null or u.date_of_birth = v_dob))
            or (v_phone is not null and length(regexp_replace(v_phone, '\D', '', 'g')) >= 9
                and right(regexp_replace(coalesce(u.phone, ''), '\D', '', 'g'), 9)
                    = right(regexp_replace(v_phone, '\D', '', 'g'), 9)))) then
    raise exception 'possible_duplicate' using errcode = '23505';
  end if;
  if v_family is not null and not exists (select 1 from public.family_units where id = v_family and church_id = p_church) then
    raise exception 'not_found' using errcode = '22023';
  end if;

  insert into public.users (record_source, is_manual_member, first_name, middle_name, surname, last_name,
                            official_full_name, gender_id, date_of_birth, phone, email, home_area, city,
                            church_id, domain_id, church_membership_status, profile_complete, created_by)
  values ('church', true, v_first, v_middle, v_surname, v_surname, v_full,
          (select id from public.genders where code = p ->> 'gender'), v_dob, v_phone,
          nullif(btrim(coalesce(p ->> 'email', '')), ''),
          nullif(btrim(coalesce(p ->> 'area', '')), ''), nullif(btrim(coalesce(p ->> 'city', '')), ''),
          p_church, v_domain, 'approved', true, public.current_person_id())
  returning id into v_id;
  insert into public.memberships (user_id, church_id, domain_id, status, role_type_id, joined_at, member_number,
                                  approved_by, approved_at)
  values (v_id, p_church, v_domain, 'verified', (select id from public.role_types where code = 'member'),
          coalesce(nullif(p ->> 'joined_at', '')::date, current_date),
          nullif(btrim(coalesce(p ->> 'member_number', '')), ''), public.current_person_id(), now());
  if v_family is not null then
    perform public.set_family_member(v_family, v_id, coalesce(nullif(p ->> 'relationship', ''), 'other'));
  end if;
  perform public.fn_recount_members(p_church);
  perform public.fn_audit('member_added', 'users', v_id, jsonb_build_object('church', p_church));
  return v_id;
end;
$$;

-- Edits a member. For a record nobody signs in with: their details too.
-- For someone who uses the app: only member_number and joined_at (they own
-- the rest of their profile).
create or replace function public.update_church_member(p_church uuid, p_person uuid, p jsonb)
returns void language plpgsql security definer set search_path = public as $$
declare
  m public.memberships%rowtype;
  v_login boolean;
begin
  if not public.fn_is_church_admin(p_church) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  m := public.fn_membership(p_church, p_person);
  if m.id is null then
    raise exception 'not_member' using errcode = '22023';
  end if;
  select auth_user_id is not null into v_login from public.users where id = p_person;

  update public.memberships
     set member_number = case when p ? 'member_number' then nullif(btrim(p ->> 'member_number'), '') else member_number end,
         joined_at = case when p ? 'joined_at' then nullif(p ->> 'joined_at', '')::date else joined_at end,
         updated_at = now()
   where id = m.id;

  if not v_login then
    if (p ? 'first_name' and btrim(coalesce(p ->> 'first_name', '')) = '')
       or (p ? 'surname' and btrim(coalesce(p ->> 'surname', '')) = '') then
      raise exception 'name_required' using errcode = '22023';
    end if;
    update public.users u
       set first_name = coalesce(nullif(btrim(p ->> 'first_name'), ''), u.first_name),
           middle_name = case when p ? 'middle_name' then nullif(btrim(p ->> 'middle_name'), '') else u.middle_name end,
           surname = coalesce(nullif(btrim(p ->> 'surname'), ''), u.surname),
           last_name = coalesce(nullif(btrim(p ->> 'surname'), ''), u.last_name),
           gender_id = case when p ? 'gender' then (select id from public.genders where code = p ->> 'gender') else u.gender_id end,
           date_of_birth = case when p ? 'date_of_birth' then nullif(p ->> 'date_of_birth', '')::date else u.date_of_birth end,
           phone = case when p ? 'phone' then nullif(btrim(p ->> 'phone'), '') else u.phone end,
           email = case when p ? 'email' then nullif(btrim(p ->> 'email'), '') else u.email end,
           home_area = case when p ? 'area' then nullif(btrim(p ->> 'area'), '') else u.home_area end,
           city = case when p ? 'city' then nullif(btrim(p ->> 'city'), '') else u.city end,
           updated_at = now()
     where u.id = p_person;
    update public.users u
       set official_full_name = concat_ws(' ', u.first_name, u.middle_name, u.surname)
     where u.id = p_person;
  elsif (p - 'member_number' - 'joined_at') <> '{}'::jsonb then
    raise exception 'owns_profile' using errcode = '22023';
  end if;
  perform public.fn_audit('member_updated', 'users', p_person, jsonb_build_object('church', p_church));
end;
$$;

-- ─── Teams ──────────────────────────────────────────────────────────────────

-- Puts a member in a department, group or cell, or takes them out. The
-- church's admins, or that team's leader. A team's leader can't be taken
-- out (make someone else leader first).
create or replace function public.set_team_membership(p_kind text, p_team uuid, p_person uuid, p_in boolean)
returns void language plpgsql security definer set search_path = public as $$
declare
  v_church uuid;
  v_leader uuid;
begin
  if p_kind = 'department' then
    select c.id, d.leader_id into v_church, v_leader
      from public.departments d join public.churches c on c.unit_id = d.unit_id where d.id = p_team;
  elsif p_kind = 'group' then
    select c.id, g.leader_id into v_church, v_leader
      from public.groups g join public.churches c on c.unit_id = g.unit_id where g.id = p_team;
  elsif p_kind = 'cell' then
    select church_id, leader_id into v_church, v_leader from public.cells where id = p_team;
  end if;
  if v_church is null then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if not (public.fn_is_church_admin(v_church) or v_leader = public.current_person_id()) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if not exists (select 1 from public.memberships where church_id = v_church and user_id = p_person
                   and status = 'verified') then
    raise exception 'not_member' using errcode = '22023';
  end if;
  if not p_in and v_leader = p_person then
    raise exception 'team_leader' using errcode = '22023';
  end if;

  if p_kind = 'department' then
    if p_in then
      insert into public.department_members (department_id, user_id, role) values (p_team, p_person, 'member')
      on conflict do nothing;
    else
      delete from public.department_members where department_id = p_team and user_id = p_person;
    end if;
  elsif p_kind = 'group' then
    if p_in then
      insert into public.group_members (group_id, user_id, role) values (p_team, p_person, 'member')
      on conflict do nothing;
    else
      delete from public.group_members where group_id = p_team and user_id = p_person;
    end if;
  else
    if p_in then
      -- One cell at a time.
      delete from public.cell_members cm using public.cells x
       where x.id = cm.cell_id and x.church_id = v_church and cm.user_id = p_person and cm.cell_id <> p_team
         and x.leader_id is distinct from p_person;
      insert into public.cell_members (cell_id, user_id, is_leader) values (p_team, p_person, false)
      on conflict do nothing;
    else
      delete from public.cell_members where cell_id = p_team and user_id = p_person;
    end if;
    update public.cells x set member_count = (select count(*) from public.cell_members where cell_id = x.id)
     where x.church_id = v_church;
  end if;
  perform public.fn_audit(case when p_in then 'team_member_added' else 'team_member_removed' end,
                          p_kind || 's', p_team, jsonb_build_object('person', p_person));
end;
$$;

-- ─── Families ───────────────────────────────────────────────────────────────

-- Creates (p_family null) or renames a family at the church. Returns its id.
create or replace function public.save_family(p_church uuid, p_family uuid, p_name text)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  v_id uuid := p_family;
begin
  if not public.fn_is_church_admin(p_church) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if btrim(coalesce(p_name, '')) = '' then
    raise exception 'name_required' using errcode = '22023';
  end if;
  if v_id is null then
    insert into public.family_units (church_id, family_name) values (p_church, btrim(p_name)) returning id into v_id;
  else
    update public.family_units set family_name = btrim(p_name) where id = v_id and church_id = p_church;
    if not found then
      raise exception 'not_found' using errcode = '22023';
    end if;
  end if;
  perform public.fn_audit('family_saved', 'family_units', v_id, jsonb_build_object('name', p_name));
  return v_id;
end;
$$;

-- Puts someone in a family with a relationship (head, spouse, child,
-- parent, other), or takes them out (null). One head per family. A child's
-- guardians are the family's head and spouse, which lets them answer an
-- "Is this you?" claim for the child (decide_link). A person is in one
-- family per church.
create or replace function public.set_family_member(p_family uuid, p_person uuid, p_relationship text)
returns void language plpgsql security definer set search_path = public as $$
declare
  f public.family_units%rowtype;
begin
  select * into f from public.family_units where id = p_family;
  if not found then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if not public.fn_is_church_admin(f.church_id) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_relationship is not null and p_relationship not in ('head', 'spouse', 'child', 'parent', 'other') then
    raise exception 'relationship_required' using errcode = '22023';
  end if;
  if p_relationship is not null and not exists (
       select 1 from public.memberships where church_id = f.church_id and user_id = p_person
          and status in ('verified', 'unverified', 'suspended')) then
    raise exception 'not_member' using errcode = '22023';
  end if;

  -- Out of any other family at this church, and out of this one's guardians.
  delete from public.guardians g
   where (g.dependant_id = p_person or g.guardian_id = p_person)
     and exists (select 1 from public.family_members a join public.family_members b on b.family_id = a.family_id
                  where a.family_id = p_family and a.user_id = g.guardian_id and b.user_id = g.dependant_id);
  delete from public.family_members fm using public.family_units u
   where u.id = fm.family_id and u.church_id = f.church_id and fm.user_id = p_person;

  if p_relationship is not null then
    if p_relationship = 'head' then
      update public.family_members set is_head = false,
             relationship_type = case when relationship_type = 'head' then 'other' else relationship_type end
       where family_id = p_family;
      update public.family_units set head_id = p_person where id = p_family;
    end if;
    insert into public.family_members (family_id, user_id, full_name, relationship_type, is_head, is_guardian)
    values (p_family, p_person, public.fn_person_name(p_person), p_relationship, p_relationship = 'head',
            p_relationship in ('head', 'spouse'));
  elsif f.head_id = p_person then
    update public.family_units set head_id = null where id = p_family;
  end if;

  -- Guardians: head and spouse of every child in the family.
  insert into public.guardians (guardian_id, dependant_id)
  select a.user_id, b.user_id from public.family_members a join public.family_members b on b.family_id = a.family_id
   where a.family_id = p_family and a.relationship_type in ('head', 'spouse') and b.relationship_type = 'child'
     and a.user_id is not null and b.user_id is not null and a.user_id <> b.user_id
  on conflict do nothing;

  perform public.fn_audit('family_member_set', 'family_units', p_family,
                          jsonb_build_object('person', p_person, 'relationship', p_relationship));
end;
$$;

-- ─── Status ─────────────────────────────────────────────────────────────────

-- 'suspended' (a reason is required), 'unverified' (back to waiting: they
-- appear under "Waiting to join" and are verified again with
-- decide_membership), 'left', or 'verified' (back from suspended). Not
-- yourself, and not another admin (take away their admin role first)
-- unless you run the organisation. Leaving ends their roles at the church.
create or replace function public.set_member_status(p_church uuid, p_person uuid, p_status text, p_reason text default null)
returns void language plpgsql security definer set search_path = public as $$
declare
  m public.memberships%rowtype;
  v_domain uuid := (select domain_id from public.churches where id = p_church);
begin
  if not public.fn_is_church_admin(p_church) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_status not in ('suspended', 'unverified', 'left', 'verified') then
    raise exception 'status_required' using errcode = '22023';
  end if;
  if p_person = public.current_person_id() then
    raise exception 'not_yourself' using errcode = '22023';
  end if;
  m := public.fn_membership(p_church, p_person);
  if m.id is null or m.status not in ('verified', 'suspended') then
    raise exception 'not_member' using errcode = '22023';
  end if;
  if m.is_admin and not public.fn_is_domain_admin(v_domain) then
    raise exception 'is_admin' using errcode = '22023';
  end if;
  if p_status = 'suspended' and length(btrim(coalesce(p_reason, ''))) < 3 then
    raise exception 'reason_required' using errcode = '22023';
  end if;
  if p_status = 'verified' and m.status <> 'suspended' then
    raise exception 'not_suspended' using errcode = '22023';
  end if;
  if p_status = 'unverified' and m.status <> 'verified' then
    raise exception 'not_member' using errcode = '22023';
  end if;

  update public.memberships
     set status = p_status,
         suspension_reason = case when p_status = 'suspended' then btrim(p_reason) else null end,
         is_admin = case when p_status = 'left' then false else is_admin end,
         updated_at = now()
   where id = m.id;
  if p_status = 'left' then
    perform public.fn_clear_church_roles(p_church, p_person);
    update public.memberships set role_type_id = (select id from public.role_types where code = 'member') where id = m.id;
    update public.users set church_id = null, church_membership_status = 'not_connected', updated_at = now()
     where id = p_person and church_id = p_church;
  else
    update public.users
       set church_membership_status = case p_status when 'suspended' then 'removed'
                                                     when 'unverified' then 'pending' else 'approved' end,
           updated_at = now()
     where id = p_person and church_id = p_church;
  end if;
  perform public.fn_recount_members(p_church);
  perform public.fn_audit('member_' || p_status, 'memberships', m.id, jsonb_build_object('reason', p_reason));
end;
$$;

-- ─── Transfers ──────────────────────────────────────────────────────────────

-- Starts moving a verified member to another church in the organisation.
create or replace function public.request_member_transfer(p_church uuid, p_person uuid, p_to_church uuid, p_reason text)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  m public.memberships%rowtype;
  v_id uuid;
begin
  if not public.fn_is_church_admin(p_church) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  m := public.fn_membership(p_church, p_person);
  if m.id is null or m.status <> 'verified' then
    raise exception 'not_member' using errcode = '22023';
  end if;
  if p_to_church = p_church or not exists (
       select 1 from public.churches t join public.churches s on s.domain_id = t.domain_id
        where t.id = p_to_church and s.id = p_church and t.is_verified) then
    raise exception 'church_not_allowed' using errcode = '22023';
  end if;
  if length(btrim(coalesce(p_reason, ''))) < 10 then
    raise exception 'reason_too_short' using errcode = '22023';
  end if;
  if exists (select 1 from public.member_transfer_requests where user_id = p_person and status = 'pending') then
    raise exception 'transfer_pending' using errcode = '22023';
  end if;
  insert into public.member_transfer_requests (user_id, from_church_id, to_church_id, initiator_id, reason, status)
  values (p_person, p_church, p_to_church, public.current_person_id(), btrim(p_reason), 'pending')
  returning id into v_id;
  perform public.fn_audit('transfer_requested', 'member_transfer_requests', v_id,
                          jsonb_build_object('person', p_person, 'to', p_to_church));
  return v_id;
end;
$$;

-- Churches a member may be transferred to: the organisation's other
-- verified churches, matching the search.
create or replace function public.transfer_targets(p_church uuid, p_query text default null)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_q text := nullif(btrim(coalesce(p_query, '')), '');
begin
  if not public.fn_is_church_admin(p_church) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object('id', c.id, 'name', u.name, 'city', coalesce(c.city, '')) order by u.name)
      from public.churches c join public.org_units u on u.id = c.unit_id
     where c.domain_id = (select domain_id from public.churches where id = p_church)
       and c.id <> p_church and c.is_verified and u.is_active
       and (v_q is null or u.name ilike '%' || v_q || '%' or coalesce(c.city, '') ilike '%' || v_q || '%')
     limit 40), '[]'::jsonb);
end;
$$;

-- Cancels a pending transfer (the source church's admins).
create or replace function public.cancel_member_transfer(p_request uuid)
returns void language plpgsql security definer set search_path = public as $$
declare
  r public.member_transfer_requests%rowtype;
begin
  select * into r from public.member_transfer_requests where id = p_request for update;
  if not found or r.status <> 'pending' then
    raise exception 'not_pending' using errcode = '22023';
  end if;
  if not public.fn_is_church_admin(r.from_church_id) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  update public.member_transfer_requests
     set status = 'cancelled', resolved_by = public.current_person_id(), resolved_at = now()
   where id = r.id;
  perform public.fn_audit('transfer_cancelled', 'member_transfer_requests', r.id, null);
end;
$$;

-- Accepts or declines (with a reason) a transfer into the church. Accepting
-- moves the person: verified at the new church at once, their roles at the
-- old one ended.
create or replace function public.decide_member_transfer(p_request uuid, p_approve boolean, p_reason text default null)
returns void language plpgsql security definer set search_path = public as $$
declare
  r public.member_transfer_requests%rowtype;
  v_domain uuid;
begin
  select * into r from public.member_transfer_requests where id = p_request for update;
  if not found or r.status <> 'pending' then
    raise exception 'not_pending' using errcode = '22023';
  end if;
  if not public.fn_is_church_admin(r.to_church_id) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if not p_approve and length(btrim(coalesce(p_reason, ''))) < 3 then
    raise exception 'reason_required' using errcode = '22023';
  end if;

  if p_approve then
    select domain_id into v_domain from public.churches where id = r.to_church_id;
    perform public.fn_clear_church_roles(r.from_church_id, r.user_id);
    update public.memberships set status = 'transferred_out', is_admin = false,
           role_type_id = (select id from public.role_types where code = 'member'), updated_at = now()
     where church_id = r.from_church_id and user_id = r.user_id;
    -- Pending requests elsewhere are cancelled.
    delete from public.memberships
     where user_id = r.user_id and church_id not in (r.from_church_id, r.to_church_id)
       and status in ('pending', 'unverified', 'declined');
    insert into public.memberships (user_id, church_id, domain_id, status, role_type_id, joined_at,
                                    approved_by, approved_at)
    values (r.user_id, r.to_church_id, v_domain, 'verified', (select id from public.role_types where code = 'member'),
            current_date, public.current_person_id(), now())
    on conflict (user_id, church_id) do update
       set status = 'verified', is_admin = false, joined_at = current_date,
           approved_by = excluded.approved_by, approved_at = now(), decline_reason = null, updated_at = now();
    update public.users set church_id = r.to_church_id, domain_id = v_domain,
           church_membership_status = 'approved', updated_at = now()
     where id = r.user_id;
    perform public.fn_recount_members(r.from_church_id);
    perform public.fn_recount_members(r.to_church_id);
  end if;
  update public.member_transfer_requests
     set status = case when p_approve then 'approved' else 'rejected' end,
         resolved_by = public.current_person_id(), resolved_at = now(),
         notes = case when p_approve then notes else btrim(p_reason) end
   where id = r.id;
  perform public.fn_audit(case when p_approve then 'transfer_approved' else 'transfer_rejected' end,
                          'member_transfer_requests', r.id, jsonb_build_object('reason', p_reason));
end;
$$;

-- ─── The People screen: suspended members and transfers too ─────────────────
alter function public.church_people(uuid) rename to fn_church_people_base;
revoke execute on function public.fn_church_people_base(uuid) from public, anon, authenticated;

-- The base raises not_allowed for anyone who isn't an admin here, so it runs
-- first, always.
create or replace function public.church_people(p_church uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_base jsonb := public.fn_church_people_base(p_church);
begin
  return v_base || jsonb_build_object(
    'suspended', coalesce((
      select jsonb_agg(jsonb_build_object('person_id', m.user_id, 'name', public.fn_person_name(m.user_id),
                                          'reason', coalesce(m.suspension_reason, ''))
                       order by public.fn_person_name(m.user_id))
        from public.memberships m where m.church_id = p_church and m.status = 'suspended'), '[]'::jsonb),
    'transfers_in', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', r.id, 'person_id', r.user_id, 'name', public.fn_person_name(r.user_id),
               'from', (select u.name from public.churches c join public.org_units u on u.id = c.unit_id
                         where c.id = r.from_church_id),
               'reason', coalesce(r.reason, ''),
               'phone', coalesce((select phone from public.users where id = r.user_id), ''),
               'previous', (select count(*) from public.member_transfer_requests x
                             where x.user_id = r.user_id and x.status = 'approved'),
               'since', r.created_at) order by r.created_at)
        from public.member_transfer_requests r where r.to_church_id = p_church and r.status = 'pending'), '[]'::jsonb),
    'transfers_out', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', r.id, 'person_id', r.user_id, 'name', public.fn_person_name(r.user_id),
               'to', (select u.name from public.churches c join public.org_units u on u.id = c.unit_id
                       where c.id = r.to_church_id),
               'reason', coalesce(r.reason, ''), 'since', r.created_at) order by r.created_at)
        from public.member_transfer_requests r where r.from_church_id = p_church and r.status = 'pending'), '[]'::jsonb));
end;
$$;

-- ─── Members choose who sees their details ──────────────────────────────────

-- The caller's privacy setting for each field (default 'members').
create or replace function public.my_privacy()
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_me uuid := public.current_person_id();
begin
  if v_me is null then
    raise exception 'no_profile' using errcode = '22023';
  end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object('field', f.code, 'level', coalesce(l.code, 'members')) order by f.id)
      from public.privacy_fields f
      left join public.user_privacy_settings s on s.field_id = f.id and s.user_id = v_me
      left join public.privacy_levels l on l.id = s.privacy_level_id), '[]'::jsonb);
end;
$$;

create or replace function public.set_my_privacy(p_field text, p_level text)
returns void language plpgsql security definer set search_path = public as $$
declare
  v_me uuid := public.current_person_id();
  v_field smallint := (select id from public.privacy_fields where code = p_field);
  v_level smallint := (select id from public.privacy_levels where code = p_level);
begin
  if v_me is null then
    raise exception 'no_profile' using errcode = '22023';
  end if;
  if v_field is null or v_level is null then
    raise exception 'not_found' using errcode = '22023';
  end if;
  insert into public.user_privacy_settings (user_id, field_id, privacy_level_id) values (v_me, v_field, v_level)
  on conflict (user_id, field_id) do update set privacy_level_id = excluded.privacy_level_id;
end;
$$;

-- ─── Grants ─────────────────────────────────────────────────────────────────
revoke execute on function public.fn_membership(uuid, uuid), public.fn_clear_church_roles(uuid, uuid),
  public.fn_recount_members(uuid) from public, anon, authenticated;
revoke execute on function public.church_member(uuid, uuid), public.add_church_member(uuid, jsonb),
  public.update_church_member(uuid, uuid, jsonb), public.set_team_membership(text, uuid, uuid, boolean),
  public.save_family(uuid, uuid, text), public.set_family_member(uuid, uuid, text),
  public.set_member_status(uuid, uuid, text, text), public.request_member_transfer(uuid, uuid, uuid, text),
  public.transfer_targets(uuid, text), public.cancel_member_transfer(uuid),
  public.decide_member_transfer(uuid, boolean, text), public.church_people(uuid),
  public.my_privacy(), public.set_my_privacy(text, text)
  from public, anon;
grant execute on function public.church_member(uuid, uuid), public.add_church_member(uuid, jsonb),
  public.update_church_member(uuid, uuid, jsonb), public.set_team_membership(text, uuid, uuid, boolean),
  public.save_family(uuid, uuid, text), public.set_family_member(uuid, uuid, text),
  public.set_member_status(uuid, uuid, text, text), public.request_member_transfer(uuid, uuid, uuid, text),
  public.transfer_targets(uuid, text), public.cancel_member_transfer(uuid),
  public.decide_member_transfer(uuid, boolean, text), public.church_people(uuid),
  public.my_privacy(), public.set_my_privacy(text, text)
  to authenticated;

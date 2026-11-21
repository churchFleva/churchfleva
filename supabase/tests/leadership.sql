-- Run: supabase db query --local -f supabase/tests/leadership.sql
-- Server checks for 20261128090000_leadership_management, on the sample data
-- (load supabase/sample_live.sql and supabase/sample_live_directory.sql
-- first). One transaction that always ends by raising, so nothing is kept:
-- "PASSED n checks" means every check held.
do $t$
declare
  KLPT constant uuid := '00000000-0000-4000-a000-000000000001';
  NATIONAL constant uuid := '00000000-0000-4000-c000-000000000100';
  DAR constant uuid := '00000000-0000-4000-c000-000000000101';
  BOKO constant uuid := '00000000-0000-4000-d000-000000001001';
  BOKO_UNIT constant uuid := '00000000-0000-4000-c000-000000001001';
  KINONDONI constant uuid := '00000000-0000-4000-d000-000000001002';
  names text[] := array['Admin', 'Klpt', 'Member', 'Other', 'Nobody'];
  au uuid[] := array[gen_random_uuid(), gen_random_uuid(), gen_random_uuid(), gen_random_uuid(), gen_random_uuid()];
  p uuid[] := array[]::uuid[];
  v_pid uuid;
  j jsonb;
  n int := 0;
  i int;
  v_err text;
  v_detail text;
  v_id uuid;
  v_media uuid;
  v_cell uuid;

begin
  if not exists (select 1 from public.leadership_titles where domain_id = KLPT) then
    raise exception 'setup: load supabase/sample_live_directory.sql first';
  end if;
  update public.leadership_titles set is_singular = true
   where domain_id = KLPT and title in ('Presiding Bishop', 'General Secretary', 'National Treasurer', 'Bishop',
                                        'Province Secretary', 'Senior Pastor', 'Church Secretary');

  -- 1 Admin: Boko's church admin. 2 Klpt: KLPT's organisation admin.
  -- 3 Member: a Boko member. 4 Other: a Kinondoni member. 5 Nobody.
  for i in 1..5 loop
    insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
                            raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
    values ('00000000-0000-0000-0000-000000000000', au[i], 'authenticated', 'authenticated',
            lower(names[i]) || '@leadership.test', '', now(), '{}', '{}', now(), now());
    insert into public.users (auth_user_id, record_source, first_name, surname, last_name, official_full_name,
                              profile_complete, church_membership_status)
    values (au[i], 'self', names[i], 'Tester', 'Tester', names[i] || ' Tester', true, 'not_connected')
    returning id into v_pid;
    p := p || v_pid;
  end loop;
  insert into public.memberships (user_id, church_id, domain_id, status, is_admin, role_type_id) values
    (p[1], BOKO, KLPT, 'verified', true, (select id from public.role_types where code = 'church_admin')),
    (p[3], BOKO, KLPT, 'verified', false, (select id from public.role_types where code = 'member')),
    (p[4], KINONDONI, KLPT, 'verified', false, (select id from public.role_types where code = 'member'));
  update public.users set church_id = BOKO, domain_id = KLPT where id in (p[1], p[3]);
  update public.users set church_id = KINONDONI, domain_id = KLPT where id = p[4];
  insert into public.org_unit_roles (user_id, unit_id, role_category_id, notes) values (p[2], NATIONAL, 2, 'test');
  select id into v_media from public.departments where unit_id = BOKO_UNIT and name = 'Media & Tech';
  select id into v_cell from public.cells where church_id = BOKO and name = 'Bethany';

  -- 1. A plain member can't manage leaders, and the Directory says so.
  perform set_config('request.jwt.claims', json_build_object('sub', au[3], 'role', 'authenticated')::text, true);
  begin
    perform public.leadership_overview(BOKO_UNIT);
    raise exception '1: member opened leadership';
  exception when insufficient_privilege then null;
  end;
  if (public.directory_unit(BOKO_UNIT) ->> 'can_manage_leaders')::boolean then raise exception '1: flag'; end if;
  n := n + 1;

  -- 2. The church admin sees Boko's leaders, the titles usable at a church
  -- (not Bishop), and its departments, groups and cells.
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);
  if not (public.directory_unit(BOKO_UNIT) ->> 'can_manage_leaders')::boolean then raise exception '2: flag'; end if;
  j := public.leadership_overview(BOKO_UNIT);
  if jsonb_array_length(j -> 'leaders') <> 7 or (j ->> 'can_manage_titles')::boolean
     or not exists (select 1 from jsonb_array_elements(j -> 'titles') x
                     where x ->> 'title' = 'Senior Pastor' and (x ->> 'singular')::boolean and x ->> 'origins' = 'church')
     or exists (select 1 from jsonb_array_elements(j -> 'titles') x where x ->> 'title' = 'Bishop')
     or jsonb_array_length(j -> 'teams') <> 14 then
    raise exception '2: %', j;
  end if;
  n := n + 1;

  -- 3. Elders come from the church itself.
  v_id := (public.assign_leader(BOKO_UNIT, (select id from public.leadership_titles where domain_id = KLPT and title = 'Elder'),
                                p[3]) ->> 'assignment_id')::uuid;
  begin
    perform public.assign_leader(BOKO_UNIT, (select id from public.leadership_titles where domain_id = KLPT and title = 'Elder'), p[4]);
    raise exception '3: elder from another church';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'person_not_eligible' then raise; end if;
  end;
  begin
    perform public.assign_leader(BOKO_UNIT, (select id from public.leadership_titles where domain_id = KLPT and title = 'Elder'), p[3]);
    raise exception '3: twice';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'already_holds' then raise; end if;
  end;
  n := n + 1;

  -- 4. A single-holder title asks first, then replaces, keeping history.
  begin
    perform public.assign_leader(BOKO_UNIT, (select id from public.leadership_titles where domain_id = KLPT and title = 'Senior Pastor'), p[3]);
    raise exception '4: replaced without asking';
  exception when others then
    get stacked diagnostics v_err = message_text, v_detail = pg_exception_detail;
    if v_err <> 'title_taken' or v_detail not like 'Samson%' then raise; end if;
  end;
  j := public.assign_leader(BOKO_UNIT, (select id from public.leadership_titles where domain_id = KLPT and title = 'Senior Pastor'),
                            p[3], null, true);
  if j ->> 'replaced' not like 'Samson%' then raise exception '4: %', j; end if;
  if (select count(*) from public.leadership_assignments a join public.leadership_titles t on t.id = a.title_id
       where a.unit_id = BOKO_UNIT and t.title = 'Senior Pastor' and a.is_current) <> 1
     or not exists (select 1 from jsonb_array_elements(public.leadership_overview(BOKO_UNIT) -> 'history') h
                     where h ->> 'title' = 'Senior Pastor' and h ->> 'name' like 'Samson%') then
    raise exception '4: history';
  end if;
  n := n + 1;

  -- 5. An officer may be someone without an account; a pastor may not.
  perform public.assign_leader(BOKO_UNIT, (select id from public.leadership_titles where domain_id = KLPT and title = 'Church Secretary'),
                               null, '{"name": "Mzee Juma Ally", "phone": "+255700000001"}', true);
  if not exists (select 1 from jsonb_array_elements(public.directory_unit(BOKO_UNIT) -> 'leaders') l
                  where l ->> 'name' = 'Mzee Juma Ally' and (l ->> 'external')::boolean) then
    raise exception '5: external not listed';
  end if;
  begin
    perform public.assign_leader(BOKO_UNIT, (select id from public.leadership_titles where domain_id = KLPT and title = 'Assistant Pastor'),
                                 null, '{"name": "Someone"}');
    raise exception '5: external pastor';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'external_not_allowed' then raise; end if;
  end;
  n := n + 1;

  -- 6. A church admin can't give a level's title here, nor manage a province.
  begin
    perform public.assign_leader(BOKO_UNIT, (select id from public.leadership_titles where domain_id = KLPT and title = 'Bishop'), p[3]);
    raise exception '6: bishop at a church';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'title_not_here' then raise; end if;
  end;
  begin
    perform public.leadership_overview(DAR);
    raise exception '6: church admin opened the province';
  exception when insufficient_privilege then null;
  end;
  n := n + 1;

  -- 7. Ending a term keeps it in the history.
  perform public.end_leadership(v_id, 'Moved away');
  if exists (select 1 from public.leadership_assignments where id = v_id and is_current)
     or not exists (select 1 from jsonb_array_elements(public.leadership_overview(BOKO_UNIT) -> 'history') h
                     where h ->> 'title' = 'Elder' and h ->> 'name' = 'Member Tester') then
    raise exception '7: not ended';
  end if;
  n := n + 1;

  -- 8. Titles: a church adds its own; only the organisation adds shared
  -- ones; a held title can't be removed; an unused one goes.
  v_id := public.save_leadership_title(jsonb_build_object('church_unit_id', BOKO_UNIT, 'title', 'Prophet',
                                                          'category', 'pastoral_position'));
  begin
    perform public.save_leadership_title(jsonb_build_object('domain_id', KLPT, 'title', 'Apostle',
                                                            'category', 'pastoral_position'));
    raise exception '8: church admin added an organisation title';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.retire_leadership_title((select id from public.leadership_titles where domain_id = KLPT and title = 'Deacon'));
    raise exception '8: retired a held title';
  exception when insufficient_privilege then null; -- a shared title: not theirs anyway
  end;
  perform public.retire_leadership_title(v_id);
  if exists (select 1 from public.leadership_titles where id = v_id) then raise exception '8: not removed'; end if;
  n := n + 1;

  -- 9. Officers: the admin makes Member lead Media & Tech; as leader,
  -- Member names a secretary but can't hand over the lead; cells have a
  -- leader only.
  perform public.set_team_officer('department', v_media, p[3], 'leader');
  perform set_config('request.jwt.claims', json_build_object('sub', au[3], 'role', 'authenticated')::text, true);
  perform public.set_team_officer('department', v_media, '00000000-0000-4000-e000-000000000216', 'secretary');
  begin
    perform public.set_team_officer('department', v_media, '00000000-0000-4000-e000-000000000216', 'leader');
    raise exception '9: leader handed over';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.set_team_officer('department', v_media, p[4], 'treasurer');
    raise exception '9: outsider officer';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'not_member' then raise; end if;
  end;
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);
  begin
    perform public.set_team_officer('cell', v_cell, p[3], 'secretary');
    raise exception '9: cell secretary';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'not_for_cells' then raise; end if;
  end;
  perform public.set_team_officer('cell', v_cell, p[3], 'leader');
  if (select leader_id from public.cells where id = v_cell) <> p[3]
     or (select role from public.department_members where department_id = v_media
          and user_id = '00000000-0000-4000-e000-000000000216') <> 'secretary' then
    raise exception '9: officers not set';
  end if;
  n := n + 1;

  -- ── KLPT's organisation admin ──
  perform set_config('request.jwt.claims', json_build_object('sub', au[2], 'role', 'authenticated')::text, true);

  -- 10. Manages a province: its titles only, and people from any KLPT
  -- church; replaces the Province Secretary with a Kinondoni member.
  j := public.leadership_overview(DAR);
  if not (j ->> 'can_manage_titles')::boolean
     or exists (select 1 from jsonb_array_elements(j -> 'titles') x where x ->> 'title' = 'Elder') then
    raise exception '10: %', j -> 'titles';
  end if;
  j := public.leadership_candidates(DAR, (select id from public.leadership_titles where domain_id = KLPT and title = 'Province Secretary'), 'Other');
  if not exists (select 1 from jsonb_array_elements(j) c where (c ->> 'person_id')::uuid = p[4]) then
    raise exception '10: candidates %', j;
  end if;
  j := public.assign_leader(DAR, (select id from public.leadership_titles where domain_id = KLPT and title = 'Province Secretary'),
                            p[4], null, true);
  if j ->> 'replaced' <> 'Mary Lyimo' then raise exception '10: %', j; end if;
  n := n + 1;

  -- 11. Adds a shared title; the same name twice is refused.
  perform public.save_leadership_title(jsonb_build_object('domain_id', KLPT, 'title', 'Youth Pastor',
                                                          'title_sw', 'Mchungaji wa Vijana', 'category', 'pastoral_position'));
  begin
    perform public.save_leadership_title(jsonb_build_object('domain_id', KLPT, 'title', 'youth pastor',
                                                            'category', 'pastoral_position'));
    raise exception '11: duplicate';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'title_exists' then raise; end if;
  end;
  begin
    perform public.retire_leadership_title((select id from public.leadership_titles where domain_id = KLPT and title = 'Deacon'));
    raise exception '11: retired a held title';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'title_in_use' then raise; end if;
  end;
  n := n + 1;

  -- 12. Every change is in the audit log; nobody else can do any of it.
  if (select count(*) from public.audit_logs where actor_id = any(p)
        and action in ('leader_assigned', 'leader_removed', 'leadership_title_saved',
                       'leadership_title_retired', 'team_officer_set')) < 10 then
    raise exception '12: audit';
  end if;
  perform set_config('request.jwt.claims', json_build_object('sub', au[5], 'role', 'authenticated')::text, true);
  begin
    perform public.assign_leader(BOKO_UNIT, (select id from public.leadership_titles where domain_id = KLPT and title = 'Deacon'), p[3]);
    raise exception '12: nobody assigned';
  exception when insufficient_privilege then null;
  end;
  n := n + 1;

  -- 13. Where each starts, and the titles they may edit; an organisation
  -- admin goes down the tree from the top.
  perform set_config('request.jwt.claims', json_build_object('sub', au[2], 'role', 'authenticated')::text, true);
  if (public.leadership_home(KLPT) ->> 'unit_id')::uuid <> NATIONAL
     or jsonb_array_length(public.leadership_overview(NATIONAL) -> 'children') <> 5 then
    raise exception '13: organisation start';
  end if;
  j := public.leadership_titles_list(KLPT);
  if not (j ->> 'can_edit_shared')::boolean
     or not exists (select 1 from jsonb_array_elements(j -> 'titles') x where x ->> 'title' = 'Elder' and (x ->> 'editable')::boolean) then
    raise exception '13: titles %', j;
  end if;
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);
  if (public.leadership_home() ->> 'unit_id')::uuid <> BOKO_UNIT then raise exception '13: church start'; end if;
  begin
    perform public.leadership_home(KLPT);
    raise exception '13: church admin started at the top';
  exception when insufficient_privilege then null;
  end;
  j := public.leadership_titles_list(KLPT, BOKO_UNIT);
  if (j ->> 'can_edit_shared')::boolean
     or exists (select 1 from jsonb_array_elements(j -> 'titles') x where x ->> 'title' = 'Elder' and (x ->> 'editable')::boolean) then
    raise exception '13: church titles %', j;
  end if;
  n := n + 1;

  raise exception 'PASSED % checks', n;
end
$t$;

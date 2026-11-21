-- Run: supabase db query --local -f supabase/tests/teams.sql
-- Server checks for 20261130090000_teams, on the sample data (load
-- supabase/sample_live.sql and supabase/sample_live_directory.sql first;
-- works with or without supabase/sample_live_teams.sql).
-- One transaction that always ends by raising, so nothing is kept:
-- "PASSED n checks" means every check held.
do $t$
declare
  KLPT constant uuid := '00000000-0000-4000-a000-000000000001';
  NATIONAL constant uuid := '00000000-0000-4000-c000-000000000100';
  DAR constant uuid := '00000000-0000-4000-c000-000000000101';
  BOKO constant uuid := '00000000-0000-4000-d000-000000001001';
  BOKO_UNIT constant uuid := '00000000-0000-4000-c000-000000001001';
  KINONDONI constant uuid := '00000000-0000-4000-d000-000000001002';
  names text[] := array['Bokoadmin', 'Member', 'Kinmember', 'Org', 'Outsider', 'Second'];
  au uuid[] := array[gen_random_uuid(), gen_random_uuid(), gen_random_uuid(), gen_random_uuid(),
                     gen_random_uuid(), gen_random_uuid()];
  p uuid[] := array[]::uuid[];
  v_pid uuid;
  j jsonb;
  n int := 0;
  i int;
  v_err text;
  v_youth uuid;      -- the Youth ministry
  v_nat uuid;        -- National Youth
  v_dar uuid;        -- Dar es Salaam Youth
  v_boko uuid;       -- Boko Youth
  v_ushering uuid;
  v_bethany uuid;
  v_morning uuid;
begin
  -- 1 Bokoadmin, 2 Member, 6 Second: Boko. 3 Kinmember: Kinondoni.
  -- 4 Org: KLPT's admin. 5 Outsider: no church.
  for i in 1..6 loop
    insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
                            raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
    values ('00000000-0000-0000-0000-000000000000', au[i], 'authenticated', 'authenticated',
            lower(names[i]) || '@teams.test', '', now(), '{}', '{}', now(), now());
    insert into public.users (auth_user_id, record_source, first_name, surname, last_name, official_full_name,
                              profile_complete, church_membership_status)
    values (au[i], 'self', names[i], 'Tester', 'Tester', names[i] || ' Tester', true, 'not_connected')
    returning id into v_pid;
    p := p || v_pid;
  end loop;
  insert into public.memberships (user_id, church_id, domain_id, status, is_admin, role_type_id) values
    (p[1], BOKO, KLPT, 'verified', true, (select id from public.role_types where code = 'church_admin')),
    (p[2], BOKO, KLPT, 'verified', false, (select id from public.role_types where code = 'member')),
    (p[6], BOKO, KLPT, 'verified', false, (select id from public.role_types where code = 'member')),
    (p[3], KINONDONI, KLPT, 'verified', false, (select id from public.role_types where code = 'member'));
  insert into public.org_unit_roles (user_id, unit_id, role_category_id, notes) values (p[4], NATIONAL, 2, 'test');
  select id into v_ushering from public.departments where unit_id = BOKO_UNIT and name = 'Ushering';
  select id into v_bethany from public.cells where church_id = BOKO and name = 'Bethany';
  select id into v_morning from public.cells where church_id = BOKO and name = 'Morning Star';

  -- ── KLPT's admin ──
  perform set_config('request.jwt.claims', json_build_object('sub', au[4], 'role', 'authenticated')::text, true);

  -- 1. The organisation defines a ministry once; the same name twice is
  -- refused.
  v_youth := public.save_ministry(KLPT, jsonb_build_object('name', 'Test Youth', 'name_sw', 'Vijana', 'kind', 'group'));
  begin
    perform public.save_ministry(KLPT, jsonb_build_object('name', 'test youth'));
    raise exception '1: duplicate';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'name_taken' then raise; end if;
  end;
  n := n + 1;

  -- 2. It switches the ministry on at national level (members ask to join)
  -- and in Dar es Salaam (members join straight away); the name comes from
  -- the ministry. A cell can't belong to a province.
  v_nat := public.save_team('group', NATIONAL, jsonb_build_object('ministry_id', v_youth, 'self_join', true, 'approval', true));
  v_dar := public.save_team('group', DAR, jsonb_build_object('ministry_id', v_youth, 'self_join', true, 'approval', false));
  if (select name from public.groups where id = v_nat) <> 'Test Youth' then raise exception '2: name'; end if;
  begin
    perform public.save_team('cell', DAR, jsonb_build_object('name', 'A cell'));
    raise exception '2: cell in a province';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'cells_in_churches' then raise; end if;
  end;
  n := n + 1;

  -- 3. A church admin creates at their church, not at the province; one
  -- team per ministry per unit.
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);
  v_boko := public.save_team('group', BOKO_UNIT, jsonb_build_object('name', 'Boko Youth', 'ministry_id', v_youth));
  begin
    perform public.save_team('group', DAR, jsonb_build_object('name', 'Not mine'));
    raise exception '3: church admin created at the province';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.save_team('department', BOKO_UNIT, jsonb_build_object('name', 'Second youth', 'ministry_id', v_youth));
    raise exception '3: two youth teams';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'name_taken' then raise; end if;
  end;
  n := n + 1;

  -- 4. Linked across levels: Boko Youth sees Dar es Salaam Youth above;
  -- National Youth sees two Youth teams below.
  if public.team_detail('group', v_boko) -> 'ministry' -> 'above' ->> 'id' <> v_dar::text
     or (public.team_detail('group', v_nat) -> 'ministry' ->> 'below')::int <> 2 then
    raise exception '4: % / %', public.team_detail('group', v_boko) -> 'ministry', public.team_detail('group', v_nat) -> 'ministry';
  end if;
  n := n + 1;

  -- ── A Boko member ──
  perform set_config('request.jwt.claims', json_build_object('sub', au[2], 'role', 'authenticated')::text, true);

  -- 5. Joins Dar es Salaam Youth straight away; asks to join National Youth.
  if public.join_team('group', v_dar) <> 'joined' or public.join_team('group', v_nat) <> 'requested' then
    raise exception '5: join';
  end if;
  begin
    perform public.join_team('group', v_nat);
    raise exception '5: asked twice';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'already_requested' then raise; end if;
  end;
  j := public.unit_teams(NATIONAL);
  if not exists (select 1 from jsonb_array_elements(j -> 'teams') x where (x ->> 'id')::uuid = v_nat and (x ->> 'requested')::boolean) then
    raise exception '5: not shown as requested';
  end if;
  n := n + 1;

  -- 6. A department that doesn't take self-joins says so.
  begin
    perform public.join_team('department', v_ushering);
    raise exception '6: joined a closed department';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'join_closed' then raise; end if;
  end;
  n := n + 1;

  -- 7. Only people within the team's part of the tree can join.
  perform set_config('request.jwt.claims', json_build_object('sub', au[5], 'role', 'authenticated')::text, true);
  begin
    perform public.join_team('group', v_dar);
    raise exception '7: outsider joined';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'not_member' then raise; end if;
  end;
  perform set_config('request.jwt.claims', json_build_object('sub', au[3], 'role', 'authenticated')::text, true);
  begin
    perform public.join_team('group', v_boko);
    raise exception '7: another church joined';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'not_member' then raise; end if;
  end;
  if public.join_team('group', v_dar) <> 'joined' then raise exception '7: Kinondoni is in Dar'; end if;
  n := n + 1;

  -- 8. The organisation sees the request, accepts it, makes the Kinondoni
  -- member National Youth's leader; members' names show only to members
  -- and managers.
  perform set_config('request.jwt.claims', json_build_object('sub', au[4], 'role', 'authenticated')::text, true);
  j := public.team_detail('group', v_nat);
  if jsonb_array_length(j -> 'requests') <> 1 or not (j ->> 'can_manage')::boolean then raise exception '8: %', j; end if;
  perform public.decide_team_request((j -> 'requests' -> 0 ->> 'id')::uuid, true);
  perform public.set_team_officer('group', v_nat, p[3], 'leader');
  perform set_config('request.jwt.claims', json_build_object('sub', au[5], 'role', 'authenticated')::text, true);
  if public.team_detail('group', v_nat) -> 'members' <> 'null'::jsonb then raise exception '8: outsider saw members'; end if;
  n := n + 1;

  -- 9. The new leader names a secretary but can't leave their own team.
  perform set_config('request.jwt.claims', json_build_object('sub', au[3], 'role', 'authenticated')::text, true);
  perform public.set_team_officer('group', v_nat, p[2], 'secretary');
  begin
    perform public.leave_team('group', v_nat);
    raise exception '9: leader left';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'team_leader' then raise; end if;
  end;
  n := n + 1;

  -- 10. Members leave themselves by default; a team can turn that off.
  perform set_config('request.jwt.claims', json_build_object('sub', au[2], 'role', 'authenticated')::text, true);
  perform public.leave_team('group', v_dar);
  perform set_config('request.jwt.claims', json_build_object('sub', au[4], 'role', 'authenticated')::text, true);
  perform public.save_team('group', DAR, jsonb_build_object('id', v_dar, 'name', 'Test Youth', 'ministry_id', v_youth,
                                                           'self_join', true, 'approval', false, 'self_leave', false));
  perform set_config('request.jwt.claims', json_build_object('sub', au[2], 'role', 'authenticated')::text, true);
  perform public.join_team('group', v_dar);
  begin
    perform public.leave_team('group', v_dar);
    raise exception '10: left a team that keeps its members';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'leave_not_allowed' then raise; end if;
  end;
  n := n + 1;

  -- 11. Cells: one at a time. Moving to another cell needs the current one
  -- to let members leave.
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);
  perform public.save_team('cell', BOKO_UNIT, jsonb_build_object('id', v_bethany, 'name', 'Bethany', 'self_join', true, 'approval', false));
  perform public.set_team_membership('cell', v_morning, p[2], true);
  perform public.save_team('cell', BOKO_UNIT, jsonb_build_object('id', v_morning, 'name', 'Morning Star', 'self_leave', false));
  perform set_config('request.jwt.claims', json_build_object('sub', au[2], 'role', 'authenticated')::text, true);
  begin
    perform public.join_team('cell', v_bethany);
    raise exception '11: moved out of a cell that keeps its members';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'leave_not_allowed' then raise; end if;
  end;
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);
  perform public.save_team('cell', BOKO_UNIT, jsonb_build_object('id', v_morning, 'name', 'Morning Star', 'self_leave', true));
  perform set_config('request.jwt.claims', json_build_object('sub', au[2], 'role', 'authenticated')::text, true);
  perform public.join_team('cell', v_bethany);
  if exists (select 1 from public.cell_members where cell_id = v_morning and user_id = p[2])
     or not exists (select 1 from public.cell_members where cell_id = v_bethany and user_id = p[2]) then
    raise exception '11: not moved';
  end if;
  n := n + 1;

  -- 12. Turning approval off lets everyone waiting in.
  perform set_config('request.jwt.claims', json_build_object('sub', au[6], 'role', 'authenticated')::text, true);
  perform public.join_team('group', v_nat);
  perform set_config('request.jwt.claims', json_build_object('sub', au[4], 'role', 'authenticated')::text, true);
  perform public.save_team('group', NATIONAL, jsonb_build_object('id', v_nat, 'ministry_id', v_youth, 'name', 'Test Youth',
                                                                'self_join', true, 'approval', false));
  if not public.fn_team_has('group', v_nat, p[6]) then raise exception '12: not let in'; end if;
  n := n + 1;

  -- 13. The Directory shows a level's teams; a member can't close a team,
  -- its church's admin can, and it leaves the lists.
  if not exists (select 1 from jsonb_array_elements(public.directory_unit(NATIONAL) -> 'groups') g
                  where (g ->> 'id')::uuid = v_nat) then
    raise exception '13: directory';
  end if;
  perform set_config('request.jwt.claims', json_build_object('sub', au[2], 'role', 'authenticated')::text, true);
  begin
    perform public.close_team('group', v_boko);
    raise exception '13: member closed a team';
  exception when insufficient_privilege then null;
  end;
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);
  perform public.close_team('group', v_boko);
  if exists (select 1 from jsonb_array_elements(public.unit_teams(BOKO_UNIT) -> 'teams') x where (x ->> 'id')::uuid = v_boko) then
    raise exception '13: still listed';
  end if;
  n := n + 1;

  -- 14b. A team with no leader and no creator still refuses people who
  -- don't manage it (an empty leader must not count as a match).
  perform set_config('request.jwt.claims', json_build_object('sub', au[5], 'role', 'authenticated')::text, true);
  update public.departments set leader_id = null, created_by = null where id = v_ushering;
  begin
    perform public.set_team_membership('department', v_ushering, p[2], true);
    raise exception '14b: outsider added a member';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.set_team_officer('department', v_ushering, p[2], 'leader');
    raise exception '14b: outsider named a leader';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.close_team('department', v_ushering);
    raise exception '14b: outsider closed a team';
  exception when insufficient_privilege then null;
  end;
  perform set_config('request.jwt.claims', json_build_object('sub', au[2], 'role', 'authenticated')::text, true);
  begin
    perform public.set_team_membership('department', v_ushering, p[6], true);
    raise exception '14b: member added someone';
  exception when insufficient_privilege then null;
  end;
  n := n + 1;

  -- 14. Everything is in the audit log.
  if (select count(*) from public.audit_logs where actor_id = any(p)
        and action in ('ministry_saved', 'team_saved', 'team_joined', 'team_join_requested', 'team_request_approved',
                       'team_left', 'team_officer_set', 'team_member_added', 'team_closed')) < 15 then
    raise exception '14: audit';
  end if;
  n := n + 1;

  raise exception 'PASSED % checks', n;
end
$t$;

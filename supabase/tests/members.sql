-- Run: supabase db query --local -f supabase/tests/members.sql
-- Server checks for 20261129090000_members_management, on the sample data
-- (load supabase/sample_live.sql and supabase/sample_live_directory.sql
-- first). One transaction that always ends by raising, so nothing is kept:
-- "PASSED n checks" means every check held.
do $t$
declare
  KLPT constant uuid := '00000000-0000-4000-a000-000000000001';
  NATIONAL constant uuid := '00000000-0000-4000-c000-000000000100';
  BOKO constant uuid := '00000000-0000-4000-d000-000000001001';
  BOKO_UNIT constant uuid := '00000000-0000-4000-c000-000000001001';
  KINONDONI constant uuid := '00000000-0000-4000-d000-000000001002';
  TAG_CHURCH constant uuid := '00000000-0000-4000-d000-000000002001';
  GRACE constant uuid := '00000000-0000-4000-e000-000000000001';
  JOSEPH constant uuid := '00000000-0000-4000-e000-000000000002';
  PETER constant uuid := '00000000-0000-4000-e000-000000000213';
  FRANK constant uuid := '00000000-0000-4000-e000-000000000217';
  names text[] := array['Admin', 'Member', 'Leader', 'Kinadmin', 'Org', 'Outsider', 'Coadmin'];
  au uuid[] := array[gen_random_uuid(), gen_random_uuid(), gen_random_uuid(), gen_random_uuid(),
                     gen_random_uuid(), gen_random_uuid(), gen_random_uuid()];
  p uuid[] := array[]::uuid[];
  v_pid uuid;
  j jsonb;
  n int := 0;
  i int;
  v_err text;
  v_rose uuid;
  v_family uuid;
  v_bethany uuid;
  v_morning uuid;
  v_youth uuid;
  v_req uuid;

begin
  if not exists (select 1 from public.family_units where church_id = BOKO) then
    raise exception 'setup: load supabase/sample_live_directory.sql first';
  end if;
  -- 1 Admin, 2 Member, 3 Leader (leads Bethany), 7 Coadmin: Boko.
  -- 4 Kinadmin: Kinondoni's admin. 5 Org: KLPT's admin. 6 Outsider.
  for i in 1..7 loop
    insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
                            raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
    values ('00000000-0000-0000-0000-000000000000', au[i], 'authenticated', 'authenticated',
            lower(names[i]) || '@members.test', '', now(), '{}', '{}', now(), now());
    insert into public.users (auth_user_id, record_source, first_name, surname, last_name, official_full_name,
                              profile_complete, church_membership_status)
    values (au[i], 'self', names[i], 'Tester', 'Tester', names[i] || ' Tester', true, 'not_connected')
    returning id into v_pid;
    p := p || v_pid;
  end loop;
  insert into public.memberships (user_id, church_id, domain_id, status, is_admin, role_type_id) values
    (p[1], BOKO, KLPT, 'verified', true, (select id from public.role_types where code = 'church_admin')),
    (p[2], BOKO, KLPT, 'verified', false, (select id from public.role_types where code = 'member')),
    (p[3], BOKO, KLPT, 'verified', false, (select id from public.role_types where code = 'member')),
    (p[7], BOKO, KLPT, 'verified', true, (select id from public.role_types where code = 'church_admin')),
    (p[4], KINONDONI, KLPT, 'verified', true, (select id from public.role_types where code = 'church_admin'));
  update public.users set church_id = BOKO, domain_id = KLPT, church_membership_status = 'approved'
   where id in (p[1], p[2], p[3], p[7]);
  update public.users set church_id = KINONDONI, domain_id = KLPT where id = p[4];
  insert into public.org_unit_roles (user_id, unit_id, role_category_id, notes) values (p[5], NATIONAL, 2, 'test');
  select id into v_bethany from public.cells where church_id = BOKO and name = 'Bethany';
  select id into v_morning from public.cells where church_id = BOKO and name = 'Morning Star';
  select id into v_youth from public.groups where unit_id = BOKO_UNIT and name = 'Youth';
  update public.cells set leader_id = p[3] where id = v_bethany;
  select id into v_family from public.family_units where church_id = BOKO and family_name = 'Mollel family';

  -- ── Boko's admin ──
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);

  -- 1. A member as an admin sees them: details, every team with whether
  -- they're in it, their family, and the church's families.
  j := public.church_member(BOKO, GRACE);
  if (j ->> 'has_login')::boolean or j ->> 'status' <> 'verified' or jsonb_array_length(j -> 'teams') <> 14
     or jsonb_array_length(j -> 'family' -> 'members') <> 4 or j -> 'titles' <> '["Elder"]'::jsonb
     or not exists (select 1 from jsonb_array_elements(j -> 'teams') x
                     where x ->> 'name' = 'Morning Star' and (x ->> 'member')::boolean) then
    raise exception '1: %', j;
  end if;
  n := n + 1;

  -- 2. Adding someone who doesn't use the app, into a family as a child:
  -- the family's head becomes their guardian. The same person twice is
  -- flagged unless forced.
  v_rose := public.add_church_member(BOKO, jsonb_build_object(
    'first_name', 'Rose', 'surname', 'Mollel', 'gender', 'female', 'date_of_birth', '2016-05-01',
    'family_id', v_family, 'relationship', 'child'));
  if not exists (select 1 from public.memberships where user_id = v_rose and church_id = BOKO and status = 'verified')
     or not exists (select 1 from public.guardians where guardian_id = GRACE and dependant_id = v_rose) then
    raise exception '2: not added';
  end if;
  begin
    perform public.add_church_member(BOKO, jsonb_build_object('first_name', 'Rose', 'surname', 'Mollel'));
    raise exception '2: duplicate not flagged';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'possible_duplicate' then raise; end if;
  end;
  perform public.add_church_member(BOKO, jsonb_build_object('first_name', 'Rose', 'surname', 'Mollel', 'force', true));
  n := n + 1;

  -- 3. Editing: a record's details are the church's; someone who uses the
  -- app owns theirs (only the member number and join date change).
  perform public.update_church_member(BOKO, v_rose, jsonb_build_object('phone', '+255700111222', 'middle_name', 'Neema'));
  if (select official_full_name from public.users where id = v_rose) <> 'Rose Neema Mollel' then
    raise exception '3: record not edited';
  end if;
  perform public.update_church_member(BOKO, p[2], jsonb_build_object('member_number', 'BK-042'));
  begin
    perform public.update_church_member(BOKO, p[2], jsonb_build_object('first_name', 'Changed'));
    raise exception '3: edited an app user';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'owns_profile' then raise; end if;
  end;
  n := n + 1;

  -- 4. Teams: a group; a cell is one at a time.
  perform public.set_team_membership('group', v_youth, GRACE, true);
  perform public.set_team_membership('cell', v_bethany, GRACE, true);
  if exists (select 1 from public.cell_members where cell_id = v_morning and user_id = GRACE)
     or not exists (select 1 from public.group_members where group_id = v_youth and user_id = GRACE) then
    raise exception '4: teams';
  end if;
  n := n + 1;

  -- 5. A cell's leader adds people to their own cell only, and can't be
  -- taken out of it.
  perform set_config('request.jwt.claims', json_build_object('sub', au[3], 'role', 'authenticated')::text, true);
  perform public.set_team_membership('cell', v_bethany, p[2], true);
  begin
    perform public.set_team_membership('cell', v_morning, p[2], true);
    raise exception '5: another cell';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.set_team_membership('cell', v_bethany, p[3], false);
    raise exception '5: leader taken out';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'team_leader' then raise; end if;
  end;
  n := n + 1;

  -- 6. Families: a new one; a person is in one family per church.
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);
  v_pid := public.save_family(BOKO, null, 'Swai family');
  perform public.set_family_member(v_pid, PETER, 'head');
  perform public.set_family_member(v_pid, FRANK, 'child');
  if exists (select 1 from public.family_members where family_id = v_family and user_id = FRANK)
     or (select head_id from public.family_units where id = v_pid) <> PETER
     or not exists (select 1 from public.guardians where guardian_id = PETER and dependant_id = FRANK) then
    raise exception '6: families';
  end if;
  n := n + 1;

  -- 7. Suspending needs a reason; the suspended can't see members; they
  -- come back. Not yourself; not another admin.
  begin
    perform public.set_member_status(BOKO, p[2], 'suspended');
    raise exception '7: no reason';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'reason_required' then raise; end if;
  end;
  perform public.set_member_status(BOKO, p[2], 'suspended', 'Asked to step back for now');
  if not exists (select 1 from jsonb_array_elements(public.church_people(BOKO) -> 'suspended') s
                  where (s ->> 'person_id')::uuid = p[2]) then
    raise exception '7: not listed as suspended';
  end if;
  perform set_config('request.jwt.claims', json_build_object('sub', au[2], 'role', 'authenticated')::text, true);
  begin
    perform public.directory_members(BOKO);
    raise exception '7: suspended saw members';
  exception when insufficient_privilege then null;
  end;
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);
  perform public.set_member_status(BOKO, p[2], 'verified');
  begin
    perform public.set_member_status(BOKO, p[1], 'left');
    raise exception '7: yourself';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'not_yourself' then raise; end if;
  end;
  begin
    perform public.set_member_status(BOKO, p[7], 'suspended', 'Testing the rule');
    raise exception '7: another admin';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'is_admin' then raise; end if;
  end;
  n := n + 1;

  -- 7b. Unverifying sends them back to "Waiting to join"; approving there
  -- verifies them again.
  perform public.set_member_status(BOKO, p[2], 'unverified');
  if not exists (select 1 from jsonb_array_elements(public.church_people(BOKO) -> 'joining') x
                  where (x ->> 'person_id')::uuid = p[2]) then
    raise exception '7b: not waiting';
  end if;
  perform public.decide_membership((select id from public.memberships where user_id = p[2] and church_id = BOKO), true);
  if (select status from public.memberships where user_id = p[2] and church_id = BOKO) <> 'verified' then
    raise exception '7b: not verified again';
  end if;
  n := n + 1;

  -- 8. Leaving ends their roles and teams at the church.
  perform public.set_member_status(BOKO, p[2], 'left');
  if exists (select 1 from public.cell_members where user_id = p[2])
     or (select church_id from public.users where id = p[2]) is not null
     or (select status from public.memberships where user_id = p[2] and church_id = BOKO) <> 'left' then
    raise exception '8: left';
  end if;
  n := n + 1;

  -- 9. Transfers: a real reason, a church in the same organisation, one at
  -- a time.
  begin
    perform public.request_member_transfer(BOKO, GRACE, KINONDONI, 'Moving');
    raise exception '9: short reason';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'reason_too_short' then raise; end if;
  end;
  begin
    perform public.request_member_transfer(BOKO, GRACE, TAG_CHURCH, 'Moving to Mwenge for work');
    raise exception '9: another organisation';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'church_not_allowed' then raise; end if;
  end;
  v_req := public.request_member_transfer(BOKO, GRACE, KINONDONI, 'Moving to Kinondoni for work');
  begin
    perform public.request_member_transfer(BOKO, GRACE, KINONDONI, 'Moving to Kinondoni for work');
    raise exception '9: twice';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'transfer_pending' then raise; end if;
  end;
  if not exists (select 1 from jsonb_array_elements(public.church_people(BOKO) -> 'transfers_out') x
                  where (x ->> 'id')::uuid = v_req and x ->> 'to' = 'KLPT Kinondoni') then
    raise exception '9: not listed going out';
  end if;
  begin
    perform public.decide_member_transfer(v_req, true);
    raise exception '9: source accepted its own transfer';
  exception when insufficient_privilege then null;
  end;
  n := n + 1;

  -- 10. The target church sees it, needs a reason to decline, and on
  -- accepting the member moves: verified there at once, roles at the old
  -- church ended.
  perform set_config('request.jwt.claims', json_build_object('sub', au[4], 'role', 'authenticated')::text, true);
  if not exists (select 1 from jsonb_array_elements(public.church_people(KINONDONI) -> 'transfers_in') x
                  where (x ->> 'id')::uuid = v_req and x ->> 'from' = 'KLPT Bethelehemu Boko') then
    raise exception '10: not listed coming in';
  end if;
  begin
    perform public.decide_member_transfer(v_req, false);
    raise exception '10: declined without reason';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'reason_required' then raise; end if;
  end;
  perform public.decide_member_transfer(v_req, true);
  if (select status from public.memberships where user_id = GRACE and church_id = BOKO) <> 'transferred_out'
     or (select status from public.memberships where user_id = GRACE and church_id = KINONDONI) <> 'verified'
     or (select church_id from public.users where id = GRACE) <> KINONDONI
     or exists (select 1 from public.leadership_assignments a where a.user_id = GRACE and a.unit_id = BOKO_UNIT and a.is_current)
     or exists (select 1 from public.cell_members where user_id = GRACE) then
    raise exception '10: not moved';
  end if;
  n := n + 1;

  -- 11. A transfer can be cancelled before it's accepted.
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);
  v_req := public.request_member_transfer(BOKO, JOSEPH, KINONDONI, 'Joining his mother at Kinondoni');
  perform public.cancel_member_transfer(v_req);
  if (select status from public.member_transfer_requests where id = v_req) <> 'cancelled' then
    raise exception '11: not cancelled';
  end if;
  n := n + 1;

  -- 12. Members choose who sees their details.
  perform set_config('request.jwt.claims', json_build_object('sub', au[3], 'role', 'authenticated')::text, true);
  j := public.my_privacy();
  if jsonb_array_length(j) <> 13 or not exists (select 1 from jsonb_array_elements(j) x
                                                where x ->> 'field' = 'phone' and x ->> 'level' = 'members') then
    raise exception '12: %', j;
  end if;
  update public.users set phone = '+255700333444' where id = p[3];
  perform public.set_my_privacy('phone', 'private');
  perform set_config('request.jwt.claims', json_build_object('sub', au[7], 'role', 'authenticated')::text, true);
  if public.directory_person(p[3]) ? 'phone' then raise exception '12: private phone shown'; end if;
  n := n + 1;

  -- 13. Nobody else can do any of it; the organisation's admin can, even
  -- for another admin; and it's all in the audit log.
  perform set_config('request.jwt.claims', json_build_object('sub', au[6], 'role', 'authenticated')::text, true);
  begin
    perform public.church_member(BOKO, PETER);
    raise exception '13: outsider';
  exception when insufficient_privilege then null;
  end;
  perform set_config('request.jwt.claims', json_build_object('sub', au[5], 'role', 'authenticated')::text, true);
  perform public.set_member_status(BOKO, p[7], 'suspended', 'Organisation decision');
  if (select count(*) from public.audit_logs where actor_id = any(p)
        and action in ('member_added', 'member_updated', 'team_member_added', 'family_member_set', 'family_saved',
                       'member_suspended', 'member_verified', 'member_left', 'transfer_requested',
                       'transfer_approved', 'transfer_cancelled')) < 15 then
    raise exception '13: audit';
  end if;
  n := n + 1;

  raise exception 'PASSED % checks', n;
end
$t$;

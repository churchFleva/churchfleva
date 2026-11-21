-- Run: supabase db query --local -f supabase/tests/committees.sql
-- Server checks for 20261207090000_committees, on the sample data. One
-- transaction that always ends by raising, so nothing is kept:
-- "PASSED n checks" means every check held.
do $t$
declare
  KLPT constant uuid := '00000000-0000-4000-a000-000000000001';
  NATIONAL constant uuid := '00000000-0000-4000-c000-000000000100';
  BOKO_UNIT constant uuid := '00000000-0000-4000-c000-000000001001';
  BOKO constant uuid := '00000000-0000-4000-d000-000000001001';
  KINONDONI constant uuid := '00000000-0000-4000-d000-000000001002';
  GRACE constant uuid := '00000000-0000-4000-e000-000000000001';
  PETER constant uuid := '00000000-0000-4000-e000-000000000213';
  names text[] := array['Admin', 'Member', 'Outsider'];
  au uuid[] := array[gen_random_uuid(), gen_random_uuid(), gen_random_uuid()];
  p uuid[] := array[]::uuid[];
  v_pid uuid;
  j jsonb;
  n int := 0;
  i int;
  v_c uuid;
  v_chair uuid;
  v_sec uuid;
  v_member uuid;
  v_seat uuid;
begin
  for i in 1..3 loop
    insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
                            raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
    values ('00000000-0000-0000-0000-000000000000', au[i], 'authenticated', 'authenticated',
            lower(names[i]) || '@committees.test', '', now(), '{}', '{}', now(), now());
    insert into public.users (auth_user_id, record_source, first_name, surname, last_name, official_full_name,
                              profile_complete, church_membership_status)
    values (au[i], 'self', names[i], 'Tester', 'Tester', names[i] || ' Tester', true, 'not_connected')
    returning id into v_pid;
    p := p || v_pid;
  end loop;
  insert into public.memberships (user_id, church_id, domain_id, status, is_admin, role_type_id) values
    (p[1], BOKO, KLPT, 'verified', true, (select id from public.role_types where code = 'church_admin')),
    (p[2], BOKO, KLPT, 'verified', false, (select id from public.role_types where code = 'member')),
    (p[3], KINONDONI, KLPT, 'verified', false, (select id from public.role_types where code = 'member'));
  select id into v_chair from public.committee_titles where domain_id = KLPT and committee_id is null and title_category = 'chairman';
  select id into v_sec from public.committee_titles where domain_id = KLPT and committee_id is null and title_category = 'secretary';
  select id into v_member from public.committee_titles where domain_id = KLPT and committee_id is null and name = 'Member';

  -- ── The church's admin ──
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);

  -- 1. A committee at the church; the standard titles are there.
  v_c := public.save_committee(BOKO_UNIT, '{"name": "Finance committee", "type": "finance"}');
  j := public.committee(v_c);
  if jsonb_array_length(j -> 'titles') < 5 or not (j ->> 'can_manage')::boolean or j ->> 'type' <> 'finance' then
    raise exception '1: %', j;
  end if;
  begin
    perform public.save_committee(BOKO_UNIT, '{"name": "finance committee"}');
    raise exception '1: same name';
  exception when sqlstate '22023' then
    if sqlerrm <> 'name_taken' then raise; end if;
  end;
  n := n + 1;

  -- 2. Seats: a chairman, a secretary and two members.
  perform public.set_committee_seat(v_c, GRACE, v_chair);
  perform public.set_committee_seat(v_c, PETER, v_sec);
  perform public.set_committee_seat(v_c, p[1], v_member);
  perform public.set_committee_seat(v_c, p[2], v_member);
  j := public.committee(v_c);
  if jsonb_array_length(j -> 'seats') <> 4 or j -> 'seats' -> 0 ->> 'category' <> 'chairman'
     or j -> 'seats' -> 0 ->> 'name' <> 'Grace Anna Mollel' then
    raise exception '2: %', j;
  end if;
  -- Candidates: people of the church not on it yet.
  if jsonb_array_length(public.committee_candidates(v_c, 'grace')) <> 0
     or jsonb_array_length(public.committee_candidates(v_c)) < 1 then
    raise exception '2: candidates';
  end if;
  n := n + 1;

  -- 3. A new chairman: Grace steps down into the history; Peter moving to
  -- chairman leaves the secretary's seat.
  perform public.set_committee_seat(v_c, PETER, v_chair);
  j := public.committee(v_c);
  if jsonb_array_length(j -> 'seats') <> 3
     or (select count(*) from jsonb_array_elements(j -> 'seats') x where x ->> 'category' = 'chairman') <> 1
     or j -> 'seats' -> 0 ->> 'name' <> 'Peter Swai'
     or jsonb_array_length(j -> 'history') <> 2 then
    raise exception '3: %', j;
  end if;
  n := n + 1;

  -- 4. Only people of the unit sit on its committees.
  begin
    perform public.set_committee_seat(v_c, p[3], v_member);
    raise exception '4: an outsider sat';
  exception when sqlstate '22023' then
    if sqlerrm <> 'not_member' then raise; end if;
  end;
  n := n + 1;

  -- 5. Ending a seat keeps it in the history.
  v_seat := (select id from public.committee_members where committee_id = v_c and user_id = p[2] and is_current);
  perform public.end_committee_seat(v_seat);
  j := public.committee(v_c);
  if jsonb_array_length(j -> 'seats') <> 2 or jsonb_array_length(j -> 'history') <> 3 then
    raise exception '5: %', j;
  end if;
  n := n + 1;

  -- ── A member of the church ──
  perform set_config('request.jwt.claims', json_build_object('sub', au[2], 'role', 'authenticated')::text, true);

  -- 6. Sees the church's committees, can't change them.
  j := public.unit_committees(BOKO_UNIT);
  if (j ->> 'can_manage')::boolean or j -> 'committees' -> 0 ->> 'chair' <> 'Peter Swai'
     or (j -> 'committees' -> 0 ->> 'members')::int <> 2 then
    raise exception '6: %', j;
  end if;
  begin
    perform public.set_committee_seat(v_c, p[2], v_member);
    raise exception '6: member sat themselves';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.save_committee(BOKO_UNIT, '{"name": "Mine"}');
    raise exception '6: member made a committee';
  exception when insufficient_privilege then null;
  end;
  n := n + 1;

  -- 7. Someone from another church sees nothing; the national office's
  -- committees are open to every member below it.
  perform set_config('request.jwt.claims', json_build_object('sub', au[3], 'role', 'authenticated')::text, true);
  begin
    perform public.committee(v_c);
    raise exception '7: outsider saw';
  exception when insufficient_privilege then null;
  end;
  if (public.unit_committees(NATIONAL) ->> 'can_manage')::boolean then
    raise exception '7: national';
  end if;
  n := n + 1;

  -- 8. Closing ends every seat.
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);
  perform public.set_committee_active(v_c, false);
  if exists (select 1 from public.committee_members where committee_id = v_c and is_current) then
    raise exception '8: close';
  end if;
  begin
    perform public.set_committee_seat(v_c, GRACE, v_chair);
    raise exception '8: sat on a closed committee';
  exception when sqlstate '22023' then
    if sqlerrm <> 'committee_closed' then raise; end if;
  end;
  n := n + 1;

  raise exception 'PASSED % checks', n;
end
$t$;

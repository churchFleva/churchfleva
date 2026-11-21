-- Run: supabase db query --local -f supabase/tests/households.sql
-- Server checks for 20261205090000_households, on the sample data. One
-- transaction that always ends by raising, so nothing is kept:
-- "PASSED n checks" means every check held.
do $t$
declare
  KLPT constant uuid := '00000000-0000-4000-a000-000000000001';
  BOKO constant uuid := '00000000-0000-4000-d000-000000001001';
  GRACE constant uuid := '00000000-0000-4000-e000-000000000001';
  PETER constant uuid := '00000000-0000-4000-e000-000000000213';
  names text[] := array['Admin', 'Member'];
  au uuid[] := array[gen_random_uuid(), gen_random_uuid()];
  p uuid[] := array[]::uuid[];
  v_pid uuid;
  j jsonb;
  n int := 0;
  i int;
  v_err text;
  v_swai uuid;
  v_mollel uuid;
  v_wife uuid;
  v_kid uuid;
  v_entry uuid;
begin
  for i in 1..2 loop
    insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
                            raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
    values ('00000000-0000-0000-0000-000000000000', au[i], 'authenticated', 'authenticated',
            lower(names[i]) || '@households.test', '', now(), '{}', '{}', now(), now());
    insert into public.users (auth_user_id, record_source, first_name, surname, last_name, official_full_name,
                              profile_complete, church_membership_status)
    values (au[i], 'self', names[i], 'Tester', 'Tester', names[i] || ' Tester', true, 'not_connected')
    returning id into v_pid;
    p := p || v_pid;
  end loop;
  insert into public.memberships (user_id, church_id, domain_id, status, is_admin, role_type_id) values
    (p[1], BOKO, KLPT, 'verified', true, (select id from public.role_types where code = 'church_admin')),
    (p[2], BOKO, KLPT, 'verified', false, (select id from public.role_types where code = 'member'));
  select id into v_mollel from public.family_units where church_id = BOKO and family_name = 'Mollel family';

  -- ── The church's admin ──
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);

  -- 1. The register, and searching it by anyone in a household.
  j := public.church_households(BOKO);
  if not exists (select 1 from jsonb_array_elements(j) x where x ->> 'name' = 'Mollel family' and (x ->> 'people')::int = 4) then
    raise exception '1: %', j;
  end if;
  if jsonb_array_length(public.church_households(BOKO, 'zawadi')) <> 1 then raise exception '1: search'; end if;
  n := n + 1;

  -- 2. A household: its head first, and who is a member.
  j := public.household(v_mollel);
  if j -> 'people' -> 0 ->> 'name' <> 'Grace Anna Mollel' or not (j -> 'people' -> 0 ->> 'is_head')::boolean
     or not (j ->> 'can_manage')::boolean
     or exists (select 1 from jsonb_array_elements(j -> 'people') x where not (x ->> 'is_member')::boolean) then
    raise exception '2: %', j;
  end if;
  n := n + 1;

  -- 3. A new household, with its head (a member), a wife who isn't a
  -- member, and a child: the head and wife become the child's guardians.
  v_swai := public.save_household(BOKO, '{"name": "Swai family", "area": "Bunju B", "phone": "+255700000777"}');
  perform public.add_household_member(v_swai, PETER, 'husband');
  perform public.set_household_relationship((select id from public.family_members where family_id = v_swai and user_id = PETER), 'head');
  v_wife := public.add_household_relative(v_swai, '{"name": "Esther Swai", "relationship": "wife", "phone": "+255700000778"}');
  v_kid := public.add_household_relative(v_swai, '{"name": "Baraka Peter Swai", "relationship": "son"}');
  j := public.household(v_swai);
  if j -> 'people' -> 0 ->> 'name' <> 'Peter Swai' or (select head_id from public.family_units where id = v_swai) <> PETER
     or not exists (select 1 from jsonb_array_elements(j -> 'people') x
                     where x ->> 'name' = 'Esther Swai' and not (x ->> 'is_member')::boolean and x ->> 'phone' = '+255700000778')
     or not exists (select 1 from public.guardians where guardian_id = PETER and dependant_id = v_kid)
     or not exists (select 1 from public.guardians where guardian_id = v_wife and dependant_id = v_kid)
     or exists (select 1 from public.memberships where user_id = v_wife) then
    raise exception '3: %', j;
  end if;
  if (select official_full_name from public.users where id = v_kid) <> 'Baraka Peter Swai'
     or (select middle_name from public.users where id = v_kid) <> 'Peter' then
    raise exception '3: names';
  end if;
  n := n + 1;

  -- 4. A new head replaces the old one; changing the son to "other" ends
  -- his guardians.
  perform public.set_household_relationship((select id from public.family_members where family_id = v_swai and user_id = v_wife), 'head');
  perform public.set_household_relationship((select id from public.family_members where family_id = v_swai and user_id = v_kid), 'other');
  if (select head_id from public.family_units where id = v_swai) <> v_wife
     or exists (select 1 from public.family_members where family_id = v_swai and user_id = PETER and is_head)
     or exists (select 1 from public.guardians where dependant_id = v_kid) then
    raise exception '4: head / guardians';
  end if;
  n := n + 1;

  -- 5. Taking someone out keeps their record.
  perform public.remove_household_entry((select id from public.family_members where family_id = v_swai and user_id = v_kid));
  if exists (select 1 from public.family_members where user_id = v_kid) or not exists (select 1 from public.users where id = v_kid) then
    raise exception '5: remove';
  end if;
  n := n + 1;

  -- ── A member ──
  perform set_config('request.jwt.claims', json_build_object('sub', au[2], 'role', 'authenticated')::text, true);

  -- 6. Can't see the register or someone else's household, or change one.
  begin
    perform public.church_households(BOKO);
    raise exception '6: member saw the register';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.household(v_mollel);
    raise exception '6: member saw another household';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.add_household_relative(v_mollel, '{"name": "Someone"}');
    raise exception '6: member added a relative';
  exception when insufficient_privilege then null;
  end;
  n := n + 1;

  -- 7. ...but sees their own, without phone numbers.
  insert into public.family_members (family_id, user_id, full_name, relationship_type) values (v_swai, p[2], 'Member Tester', 'brother');
  j := public.household(v_swai);
  if (j ->> 'can_manage')::boolean or exists (select 1 from jsonb_array_elements(j -> 'people') x where x ->> 'phone' <> '') then
    raise exception '7: %', j;
  end if;
  n := n + 1;

  -- 8. Closing a household: everyone leaves it, their records stay.
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);
  perform public.close_household(v_swai);
  if exists (select 1 from public.family_units where id = v_swai) or exists (select 1 from public.family_members where family_id = v_swai)
     or not exists (select 1 from public.users where id = v_wife) then
    raise exception '8: close';
  end if;
  n := n + 1;

  raise exception 'PASSED % checks', n;
end
$t$;

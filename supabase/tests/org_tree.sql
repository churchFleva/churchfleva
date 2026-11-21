-- Run: supabase db query --local -f supabase/tests/org_tree.sql
-- Server checks for 20261206090000_org_tree, on the sample data. One
-- transaction that always ends by raising, so nothing is kept:
-- "PASSED n checks" means every check held.
do $t$
declare
  KLPT constant uuid := '00000000-0000-4000-a000-000000000001';
  NATIONAL constant uuid := '00000000-0000-4000-c000-000000000100';
  DAR constant uuid := '00000000-0000-4000-c000-000000000101';
  PWANI constant uuid := '00000000-0000-4000-c000-000000000102';
  MOROGORO constant uuid := '00000000-0000-4000-c000-000000000103';
  BOKO_UNIT constant uuid := '00000000-0000-4000-c000-000000001001';
  BOKO constant uuid := '00000000-0000-4000-d000-000000001001';
  names text[] := array['Org', 'Dar', 'Church'];
  au uuid[] := array[gen_random_uuid(), gen_random_uuid(), gen_random_uuid()];
  p uuid[] := array[]::uuid[];
  v_pid uuid;
  j jsonb;
  n int := 0;
  i int;
  v_new uuid;
  v_level uuid;
begin
  for i in 1..3 loop
    insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
                            raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
    values ('00000000-0000-0000-0000-000000000000', au[i], 'authenticated', 'authenticated',
            lower(names[i]) || '@tree.test', '', now(), '{}', '{}', now(), now());
    insert into public.users (auth_user_id, record_source, first_name, surname, last_name, official_full_name,
                              profile_complete, church_membership_status)
    values (au[i], 'self', names[i], 'Tester', 'Tester', names[i] || ' Tester', true, 'not_connected')
    returning id into v_pid;
    p := p || v_pid;
  end loop;
  insert into public.org_unit_roles (user_id, unit_id, role_category_id, notes) values
    (p[1], NATIONAL, 2, 'test'),
    (p[2], DAR, 3, 'test');
  insert into public.memberships (user_id, church_id, domain_id, status, is_admin, role_type_id) values
    (p[3], BOKO, KLPT, 'verified', true, (select id from public.role_types where code = 'church_admin'));

  -- ── The organisation's admin ──
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);

  -- 1. The top: three levels, and the national unit below nothing.
  j := public.org_structure(KLPT);
  if jsonb_array_length(j -> 'levels') <> 3 or not (j ->> 'can_rename_levels')::boolean
     or j -> 'children' -> 0 ->> 'name' <> 'KLPT Tanzania' or (j -> 'children' -> 0 ->> 'units')::int < 5 then
    raise exception '1: %', j;
  end if;
  n := n + 1;

  -- 2. Renaming a level.
  v_level := (select id from public.org_levels where domain_id = KLPT and level_num = 2);
  perform public.rename_level(v_level, 'Diocese', 'Dayosisi');
  if (select label from public.org_levels where id = v_level) <> 'Diocese' then
    raise exception '2: rename';
  end if;
  n := n + 1;

  -- 3. A new diocese under the national unit; not a church below it.
  v_new := public.save_unit(KLPT, jsonb_build_object('parent_id', NATIONAL, 'name', 'Tanga', 'location', 'Tanga'));
  if (select level_id from public.org_units where id = v_new) <> v_level then
    raise exception '3: level';
  end if;
  begin
    perform public.save_unit(KLPT, jsonb_build_object('parent_id', v_new, 'name', 'A church'));
    raise exception '3: made a church';
  exception when sqlstate '22023' then
    if sqlerrm <> 'church_level' then raise; end if;
  end;
  n := n + 1;

  -- 4. A church moves to another diocese; the wrong level is refused.
  perform public.move_unit(BOKO_UNIT, PWANI);
  if (select parent_unit_id from public.org_units where id = BOKO_UNIT) <> PWANI then
    raise exception '4: move';
  end if;
  begin
    perform public.move_unit(BOKO_UNIT, NATIONAL);
    raise exception '4: wrong level';
  exception when sqlstate '22023' then
    if sqlerrm <> 'wrong_level' then raise; end if;
  end;
  perform public.move_unit(BOKO_UNIT, DAR);
  n := n + 1;

  -- 5. Closing: refused while churches are below, and for a church.
  begin
    perform public.close_unit(DAR);
    raise exception '5: closed a unit with churches';
  exception when sqlstate '22023' then
    if sqlerrm <> 'has_units' then raise; end if;
  end;
  begin
    perform public.close_unit(BOKO_UNIT);
    raise exception '5: closed a church';
  exception when sqlstate '22023' then
    if sqlerrm <> 'is_church' then raise; end if;
  end;
  perform public.close_unit(v_new);
  if (select is_active from public.org_units where id = v_new) then raise exception '5: close'; end if;
  perform public.reopen_unit(v_new);
  n := n + 1;

  -- ── Dar es Salaam's admin ──
  perform set_config('request.jwt.claims', json_build_object('sub', au[2], 'role', 'authenticated')::text, true);

  -- 6. Sees and runs Dar, not the top or the levels; can't move its
  -- churches to a diocese they don't run, or move Dar itself.
  if not exists (select 1 from jsonb_array_elements(public.my_admin_roles() -> 'units') x where (x ->> 'id')::uuid = DAR) then
    raise exception '6: roles';
  end if;
  j := public.org_structure(KLPT, DAR);
  if (j ->> 'can_rename_levels')::boolean or (j -> 'unit' ->> 'can_move')::boolean
     or not exists (select 1 from jsonb_array_elements(j -> 'children') x where x ->> 'name' = 'KLPT Bethelehemu Boko') then
    raise exception '6: %', j;
  end if;
  begin
    perform public.org_structure(KLPT);
    raise exception '6: saw the top';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.move_unit(BOKO_UNIT, MOROGORO);
    raise exception '6: moved out';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.rename_level(v_level, 'Region');
    raise exception '6: renamed a level';
  exception when insufficient_privilege then null;
  end;
  if jsonb_array_length(public.unit_move_targets(BOKO_UNIT)) <> 0 then
    raise exception '6: targets';
  end if;
  n := n + 1;

  -- ── A church's admin ──
  perform set_config('request.jwt.claims', json_build_object('sub', au[3], 'role', 'authenticated')::text, true);

  -- 7. Can't see or change the tree.
  begin
    perform public.org_structure(KLPT, DAR);
    raise exception '7: saw Dar';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.save_unit(KLPT, jsonb_build_object('parent_id', DAR, 'name', 'X'));
    raise exception '7: added';
  exception when insufficient_privilege then null;
  end;
  n := n + 1;

  raise exception 'PASSED % checks', n;
end
$t$;

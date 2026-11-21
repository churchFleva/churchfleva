-- Run: supabase db query --local -f supabase/tests/directory_search.sql
-- Server checks for 20261209090000_directory_search, on the sample data. One
-- transaction that always ends by raising, so nothing is kept:
-- "PASSED n checks" means every check held.
do $t$
declare
  KLPT constant uuid := '00000000-0000-4000-a000-000000000001';
  BOKO constant uuid := '00000000-0000-4000-d000-000000001001';
  KINONDONI constant uuid := '00000000-0000-4000-d000-000000001002';
  MOROGORO_MJINI constant uuid := '00000000-0000-4000-d000-000000001005';
  names text[] := array['Boko', 'Kinondoni', 'Seeker'];
  au uuid[] := array[gen_random_uuid(), gen_random_uuid(), gen_random_uuid()];
  p uuid[] := array[]::uuid[];
  v_pid uuid;
  j jsonb;
  n int := 0;
  i int;
begin
  for i in 1..3 loop
    insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
                            raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
    values ('00000000-0000-0000-0000-000000000000', au[i], 'authenticated', 'authenticated',
            lower(names[i]) || '@search.test', '', now(), '{}', '{}', now(), now());
    insert into public.users (auth_user_id, record_source, first_name, surname, last_name, official_full_name,
                              profile_complete, church_membership_status)
    values (au[i], 'self', names[i], 'Tester', 'Tester', names[i] || ' Tester', true, 'not_connected')
    returning id into v_pid;
    p := p || v_pid;
  end loop;
  insert into public.memberships (user_id, church_id, domain_id, status, is_admin, role_type_id) values
    (p[1], BOKO, KLPT, 'verified', false, (select id from public.role_types where code = 'member')),
    (p[2], KINONDONI, KLPT, 'verified', false, (select id from public.role_types where code = 'member'));

  -- ── A member of Boko ──
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);

  -- 1. Churches by name or town, their own church first; places by name.
  j := public.directory_search('boko');
  if j -> 'churches' -> 0 ->> 'name' <> 'KLPT Bethelehemu Boko' or not (j -> 'churches' -> 0 ->> 'is_mine')::boolean then
    raise exception '1: %', j;
  end if;
  j := public.directory_search('dar');
  if not exists (select 1 from jsonb_array_elements(j -> 'places') x where x ->> 'name' = 'Dar es Salaam' and x ->> 'level' = 'Province') then
    raise exception '1: places %', j;
  end if;
  n := n + 1;

  -- 2. Leaders by name, by title, and by title with place, one row each.
  j := public.directory_search('samson');
  if j -> 'leaders' -> 0 ->> 'title' <> 'Senior Pastor' or j -> 'leaders' -> 0 ->> 'unit' <> 'KLPT Bethelehemu Boko' then
    raise exception '2: %', j;
  end if;
  j := public.directory_search('pastor boko');
  if jsonb_array_length(j -> 'leaders') < 1
     or exists (select 1 from jsonb_array_elements(j -> 'leaders') x where x ->> 'unit' <> 'KLPT Bethelehemu Boko') then
    raise exception '2: pastor boko %', j;
  end if;
  j := public.directory_search('bishop');
  if jsonb_array_length(j -> 'leaders') < 2 then
    raise exception '2: bishops %', j;
  end if;
  n := n + 1;

  -- 3. Words in any order; members of their own church who hold no title.
  j := public.directory_search('mollel grace');
  if not exists (select 1 from jsonb_array_elements(j -> 'leaders') x where x ->> 'name' = 'Grace Anna Mollel') then
    raise exception '3: words %', j;
  end if;
  j := public.directory_search('peter');
  if not exists (select 1 from jsonb_array_elements(j -> 'members') x where x ->> 'name' = 'Peter Swai') then
    raise exception '3: members %', j;
  end if;
  n := n + 1;

  -- 4. Not an ordinary member of another church, and not an unverified
  -- church.
  j := public.directory_search('esther');
  if exists (select 1 from jsonb_array_elements(j -> 'members') x where x ->> 'name' ilike 'Esther Wambura%') then
    raise exception '4: another church %', j;
  end if;
  j := public.directory_search('morogoro');
  if exists (select 1 from jsonb_array_elements(j -> 'churches') x where (x ->> 'church_id')::uuid = MOROGORO_MJINI) then
    raise exception '4: unverified %', j;
  end if;
  n := n + 1;

  -- ── A member of Kinondoni ──
  perform set_config('request.jwt.claims', json_build_object('sub', au[2], 'role', 'authenticated')::text, true);

  -- 5. Finds Boko's leaders, but not Boko's ordinary members.
  j := public.directory_search('swai');
  if not exists (select 1 from jsonb_array_elements(j -> 'leaders') x where x ->> 'name' = 'Daudi Swai')
     or exists (select 1 from jsonb_array_elements(j -> 'members') x where x ->> 'name' = 'Peter Swai') then
    raise exception '5: %', j;
  end if;
  n := n + 1;

  -- ── Someone with no church ──
  perform set_config('request.jwt.claims', json_build_object('sub', au[3], 'role', 'authenticated')::text, true);

  -- 6. Searches every organisation for churches; no members; too short a
  -- query finds nothing.
  j := public.directory_search('kinondoni');
  if j ->> 'scope' <> 'all' or jsonb_array_length(j -> 'churches') < 1 or jsonb_array_length(j -> 'members') <> 0 then
    raise exception '6: %', j;
  end if;
  j := public.directory_search('k');
  if jsonb_array_length(j -> 'churches') + jsonb_array_length(j -> 'leaders') <> 0 then
    raise exception '6: short %', j;
  end if;
  n := n + 1;

  raise exception 'PASSED % checks', n;
end
$t$;

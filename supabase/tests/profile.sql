-- Run: supabase db query --local -f supabase/tests/profile.sql
-- Server checks for 20261202090000_profile, on the sample data (load
-- sample_live.sql, sample_live_directory.sql and sample_live_profiles.sql
-- first). One transaction that always ends by raising, so nothing is kept:
-- "PASSED n checks" means every check held.
do $t$
declare
  KLPT constant uuid := '00000000-0000-4000-a000-000000000001';
  BOKO constant uuid := '00000000-0000-4000-d000-000000001001';
  GIDEON constant uuid := '00000000-0000-4000-e000-000000000201';
  DAUDI constant uuid := '00000000-0000-4000-e000-000000000208';
  BARAKA constant uuid := '00000000-0000-4000-e000-000000000211';
  PETER constant uuid := '00000000-0000-4000-e000-000000000213';
  FRANK constant uuid := '00000000-0000-4000-e000-000000000217';
  names text[] := array['Member', 'Outsider'];
  au uuid[] := array[gen_random_uuid(), gen_random_uuid()];
  p uuid[] := array[]::uuid[];
  v_pid uuid;
  j jsonb;
  n int := 0;
  i int;
begin
  if not exists (select 1 from public.user_employment where user_id = DAUDI) then
    raise exception 'setup: load supabase/sample_live_profiles.sql first';
  end if;
  for i in 1..2 loop
    insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
                            raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
    values ('00000000-0000-0000-0000-000000000000', au[i], 'authenticated', 'authenticated',
            lower(names[i]) || '@profile.test', '', now(), '{}', '{}', now(), now());
    insert into public.users (auth_user_id, record_source, first_name, surname, last_name, official_full_name,
                              profile_complete, church_membership_status)
    values (au[i], 'self', names[i], 'Tester', 'Tester', names[i] || ' Tester', true, 'not_connected')
    returning id into v_pid;
    p := p || v_pid;
  end loop;
  insert into public.memberships (user_id, church_id, domain_id, status, role_type_id)
  values (p[1], BOKO, KLPT, 'verified', (select id from public.role_types where code = 'member'));

  -- ── A Boko member ──
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);

  -- 1. A fellow member's full profile: about, marriage, work, education,
  -- gifts, skills with talents, hobbies, and since when they're a member.
  j := public.directory_person(DAUDI);
  if j ->> 'bio' not like 'Worship leader%' or j -> 'marital_status' ->> 'code' <> 'married'
     or j ->> 'anniversary' <> '17 August' or j -> 'work' -> 0 ->> 'occupation' <> 'Music teacher'
     or j -> 'education' -> 0 ->> 'institution' <> 'Bagamoyo College of Arts'
     or not (j -> 'gifts') ? 'Serving' or not (j -> 'skills') ? 'Keyboard' or not (j -> 'skills') ? 'Songwriting'
     or not (j -> 'hobbies') ? 'Composing' or j ->> 'member_since' is null
     or not (j ->> 'verified_member')::boolean then
    raise exception '1: %', j;
  end if;
  n := n + 1;

  -- 2. Roles at every level: a church title and the team they lead.
  if not exists (select 1 from jsonb_array_elements(j -> 'roles') r where r ->> 'title' = 'Elder' and r ->> 'level' = 'Church')
     or not exists (select 1 from jsonb_array_elements(j -> 'roles') r
                     where r ->> 'title' = 'Leader' and r ->> 'where' = 'Worship & Music' and r ->> 'team_kind' = 'department')
     or (j ->> 'teams_count')::int < 2 then
    raise exception '2: % / %', j -> 'roles', j ->> 'teams_count';
  end if;
  n := n + 1;

  -- 3. Private details stay out, and are counted: Peter keeps his phone,
  -- birthday, address, work, marriage and anniversary to himself.
  j := public.directory_person(PETER);
  if j ? 'work' or j ? 'marital_status' or j ? 'anniversary' or j ? 'phone'
     or (j ->> 'hidden')::int <> 6 or not j ? 'education' then
    raise exception '3: %', j;
  end if;
  n := n + 1;

  -- ── Someone with no church ──
  perform set_config('request.jwt.claims', json_build_object('sub', au[2], 'role', 'authenticated')::text, true);

  -- 4. A leader's profile opens; public details show, members-only ones
  -- don't.
  j := public.directory_person(GIDEON);
  if j -> 'work' -> 0 ->> 'occupation' <> 'Presiding Bishop' or not (j -> 'gifts') ? 'Leadership'
     or j -> 'marital_status' ->> 'code' <> 'married' or j ? 'anniversary' or j ? 'skills'
     or j -> 'roles' -> 0 ->> 'title' <> 'Presiding Bishop' or j -> 'roles' -> 0 ->> 'level' <> 'National' then
    raise exception '4: %', j;
  end if;
  n := n + 1;

  -- 5. Baraka (a team leader) shares his work and skills with everyone,
  -- not his gifts.
  j := public.directory_person(BARAKA);
  if j -> 'work' -> 0 ->> 'employer' <> 'Selcom' or not (j -> 'skills') ? 'Livestreaming'
     or not (j -> 'hobbies') ? 'Photography' or j ? 'gifts' then
    raise exception '5: %', j;
  end if;
  n := n + 1;

  -- 6. An ordinary member's profile still doesn't open for outsiders.
  begin
    perform public.directory_person(FRANK);
    raise exception '6: outsider opened a member';
  exception when insufficient_privilege then n := n + 1;
  end;

  -- 7. Not signed in: nothing.
  perform set_config('request.jwt.claims', '{}', true);
  begin
    perform public.directory_person(GIDEON);
    raise exception '7: anonymous';
  exception when others then
    if sqlerrm <> 'not_signed_in' then raise; end if;
    n := n + 1;
  end;

  raise exception 'PASSED % checks', n;
end
$t$;

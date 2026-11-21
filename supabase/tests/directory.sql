-- Run: supabase db query --local -f supabase/tests/directory.sql
-- Server checks for 20261127090000_directory, on the sample data (load
-- supabase/sample_live.sql and supabase/sample_live_directory.sql first).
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
  GRACE constant uuid := '00000000-0000-4000-e000-000000000001';
  GIDEON constant uuid := '00000000-0000-4000-e000-000000000201';
  HALIMA constant uuid := '00000000-0000-4000-e000-000000000212';
  PETER constant uuid := '00000000-0000-4000-e000-000000000213';
  REHEMA constant uuid := '00000000-0000-4000-e000-000000000214';
  FRANK constant uuid := '00000000-0000-4000-e000-000000000217';
  names text[] := array['Member', 'Outsider', 'Admin', 'Kinondoni'];
  au uuid[] := array[gen_random_uuid(), gen_random_uuid(), gen_random_uuid(), gen_random_uuid()];
  p uuid[] := array[]::uuid[];
  v_pid uuid;
  j jsonb;
  n int := 0;
  i int;
begin
  if not exists (select 1 from public.leadership_assignments a join public.org_units u on u.id = a.unit_id
                  where u.domain_id = KLPT) then
    raise exception 'setup: load supabase/sample_live_directory.sql first';
  end if;
  -- 1 Member: a verified Boko member. 2 Outsider: signed in, no church.
  -- 3 Admin: Boko's church admin. 4 Kinondoni: a member of another church.
  for i in 1..4 loop
    insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
                            raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
    values ('00000000-0000-0000-0000-000000000000', au[i], 'authenticated', 'authenticated',
            lower(names[i]) || '@directory.test', '', now(), '{}', '{}', now(), now());
    insert into public.users (auth_user_id, record_source, first_name, surname, last_name, official_full_name,
                              profile_complete, church_membership_status)
    values (au[i], 'self', names[i], 'Viewer', 'Viewer', names[i] || ' Viewer', true, 'not_connected')
    returning id into v_pid;
    p := p || v_pid;
  end loop;
  insert into public.memberships (user_id, church_id, domain_id, status, is_admin, role_type_id) values
    (p[1], BOKO, KLPT, 'verified', false, (select id from public.role_types where code = 'member')),
    (p[3], BOKO, KLPT, 'verified', true, (select id from public.role_types where code = 'church_admin')),
    (p[4], KINONDONI, KLPT, 'verified', false, (select id from public.role_types where code = 'member'));
  update public.users set church_id = BOKO, domain_id = KLPT where id in (p[1], p[3]);
  update public.users set church_id = KINONDONI, domain_id = KLPT where id = p[4];
  -- Rehema keeps her birthday for the Senior Pastor only.
  insert into public.user_privacy_settings (user_id, field_id, privacy_level_id)
  values (REHEMA, (select id from public.privacy_fields where code = 'date_of_birth'),
          (select id from public.privacy_levels where code = 'senior_pastor'))
  on conflict (user_id, field_id) do update set privacy_level_id = excluded.privacy_level_id;

  -- ── A Boko member ──
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);

  -- 1. Home: their church, KLPT's top unit, and they may see members.
  j := public.directory_home();
  if (j ->> 'church_id')::uuid <> BOKO or (j ->> 'top_unit_id')::uuid <> NATIONAL
     or not (j ->> 'can_see_members')::boolean then
    raise exception '1: %', j;
  end if;
  n := n + 1;

  -- 2. Their church: path from the top, its leaders in title order, its
  -- departments with leaders, and cells with where they meet.
  j := public.directory_unit(BOKO_UNIT);
  if j -> 'path' -> 0 ->> 'name' <> 'KLPT Tanzania' or j -> 'path' -> 1 ->> 'name' <> 'Dar es Salaam' then
    raise exception '2: path %', j -> 'path';
  end if;
  if j -> 'leaders' -> 0 ->> 'title' <> 'Senior Pastor'
     or jsonb_array_length(j -> 'leaders') <> 7 then
    raise exception '2: leaders %', j -> 'leaders';
  end if;
  if not (j -> 'church' ->> 'is_member')::boolean or jsonb_array_length(j -> 'departments') <> 5
     or not exists (select 1 from jsonb_array_elements(j -> 'departments') d
                     where d ->> 'name' = 'Worship & Music' and d -> 'leaders' -> 0 ->> 'name' = 'Daudi Swai') then
    raise exception '2: church/departments %', j -> 'departments';
  end if;
  if not exists (select 1 from jsonb_array_elements(j -> 'cells') c
                  where c ->> 'name' = 'Morning Star' and c ->> 'address' <> '' and c ->> 'schedule' = 'Tuesday 18:00') then
    raise exception '2: cells %', j -> 'cells';
  end if;
  n := n + 1;

  -- 3. Members A to Z, with titles; searching narrows it.
  j := public.directory_members(BOKO);
  if jsonb_array_length(j) < 17
     or not exists (select 1 from jsonb_array_elements(j) m
                     where (m ->> 'person_id')::uuid = GRACE and m -> 'titles' = '["Elder"]'::jsonb) then
    raise exception '3: members %', jsonb_array_length(j);
  end if;
  if (select count(*) from jsonb_array_elements(public.directory_members(BOKO, 'mollel'))) < 4 then
    raise exception '3: search';
  end if;
  n := n + 1;

  -- 4. A fellow member's profile: what members may see, and not more.
  j := public.directory_person(GRACE);
  if j ->> 'birthday' <> '14 March' or j ->> 'phone' is null
     or jsonb_array_length(j -> 'family') <> 3 or j -> 'titles' -> 0 ->> 'title' <> 'Elder' then
    raise exception '4: grace %', j;
  end if;
  j := public.directory_person(PETER);
  if j ? 'phone' or j ? 'birthday' or j ? 'area' or (j ->> 'hidden')::int < 3 then  -- more with sample_live_profiles.sql
    raise exception '4: peter %', j;
  end if;
  j := public.directory_person(HALIMA);
  if j ? 'phone' or (j ->> 'hidden')::int <> 1 then
    raise exception '4: halima (leaders only) %', j;
  end if;
  n := n + 1;

  -- ── Boko's church admin ──
  perform set_config('request.jwt.claims', json_build_object('sub', au[3], 'role', 'authenticated')::text, true);

  -- 5. Leaders-only details are visible to the church's admin, but the
  -- Senior Pastor's are not.
  if not (public.directory_person(HALIMA) ? 'phone') then raise exception '5: admin cannot see halima'; end if;
  if public.directory_person(REHEMA) ? 'birthday' then raise exception '5: admin saw senior-pastor-only'; end if;
  n := n + 1;

  -- ── Signed in, no church ──
  perform set_config('request.jwt.claims', json_build_object('sub', au[2], 'role', 'authenticated')::text, true);

  -- 6. The national level: its leaders and provinces, with church counts;
  -- no members.
  j := public.directory_unit(NATIONAL);
  if jsonb_array_length(j -> 'leaders') <> 3 or j -> 'leaders' -> 0 ->> 'title' <> 'Presiding Bishop'
     or jsonb_array_length(j -> 'children') <> 5
     or not exists (select 1 from jsonb_array_elements(j -> 'children') c
                     where c ->> 'name' = 'Dar es Salaam' and (c ->> 'churches')::int = 3) then
    raise exception '6: %', j;
  end if;
  if j ? 'church' and j -> 'church' <> 'null'::jsonb then raise exception '6: church on a level'; end if;
  n := n + 1;

  -- 7. A province lists its churches with their Senior Pastors.
  j := public.directory_unit(DAR);
  if not exists (select 1 from jsonb_array_elements(j -> 'children') c
                  where c ->> 'name' = 'KLPT Kinondoni' and c ->> 'senior_pastor' = 'Daniel Mushi'
                    and (c ->> 'church_id')::uuid = KINONDONI) then
    raise exception '7: %', j -> 'children';
  end if;
  n := n + 1;

  -- 8. A church's page shows no cell addresses, and no member list.
  j := public.directory_unit(BOKO_UNIT);
  if exists (select 1 from jsonb_array_elements(j -> 'cells') c where c ->> 'address' <> '')
     or (j -> 'church' ->> 'can_see_members')::boolean then
    raise exception '8: %', j -> 'cells';
  end if;
  begin
    perform public.directory_members(BOKO);
    raise exception '8: outsider listed members';
  exception when insufficient_privilege then null;
  end;
  n := n + 1;

  -- 9. Leaders are public figures: their profile opens, with public details
  -- only.
  j := public.directory_person(GIDEON);
  if j ->> 'phone' is null or j ->> 'email' is null or j -> 'socials' ->> 'facebook' is null
     or j ? 'birthday' or j -> 'belongs_to' <> '[]'::jsonb then
    raise exception '9: %', j;
  end if;
  n := n + 1;

  -- 10. An ordinary member's profile doesn't open for outsiders.
  begin
    perform public.directory_person(FRANK);
    raise exception '10: outsider opened a member';
  exception when insufficient_privilege then n := n + 1;
  end;

  -- ── A member of another church in the same organisation ──
  perform set_config('request.jwt.claims', json_build_object('sub', au[4], 'role', 'authenticated')::text, true);

  -- 11. Can't list another church's members, and sees a Boko leader's
  -- members-only details as hidden.
  begin
    perform public.directory_members(BOKO);
    raise exception '11: listed another church';
  exception when insufficient_privilege then null;
  end;
  j := public.directory_person(GRACE);
  if j ? 'phone' or j ? 'birthday' or j ? 'family' or (j ->> 'hidden')::int < 3 then  -- more with sample_live_profiles.sql
    raise exception '11: %', j;
  end if;
  n := n + 1;

  -- 12. Not signed in: nothing.
  perform set_config('request.jwt.claims', '{}', true);
  begin
    perform public.directory_unit(NATIONAL);
    raise exception '12: anonymous read the tree';
  exception when others then
    if sqlerrm <> 'not_signed_in' then raise; end if;
    n := n + 1;
  end;

  raise exception 'PASSED % checks', n;
end
$t$;

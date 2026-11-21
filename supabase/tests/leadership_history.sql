-- Run: supabase db query --local -f supabase/tests/leadership_history.sql
-- Server checks for 20261201090000_leadership_history, on the sample data
-- (load supabase/sample_live.sql and supabase/sample_live_directory.sql
-- first). One transaction that always ends by raising, so nothing is kept:
-- "PASSED n checks" means every check held.
do $t$
declare
  KLPT constant uuid := '00000000-0000-4000-a000-000000000001';
  BOKO constant uuid := '00000000-0000-4000-d000-000000001001';
  BOKO_UNIT constant uuid := '00000000-0000-4000-c000-000000001001';
  KINONDONI constant uuid := '00000000-0000-4000-d000-000000001002';
  DAUDI constant uuid := '00000000-0000-4000-e000-000000000208';
  NEEMA constant uuid := '00000000-0000-4000-e000-000000000209';
  HALIMA constant uuid := '00000000-0000-4000-e000-000000000212';
  REHEMA constant uuid := '00000000-0000-4000-e000-000000000214';
  names text[] := array['Admin', 'Outsider', 'Kinadmin'];
  au uuid[] := array[gen_random_uuid(), gen_random_uuid(), gen_random_uuid()];
  p uuid[] := array[]::uuid[];
  v_pid uuid;
  j jsonb;
  n int := 0;
  i int;
  v_worship uuid;
  v_media uuid;
  v_bethany uuid;
  v_req uuid;
begin
  for i in 1..3 loop
    insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
                            raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
    values ('00000000-0000-0000-0000-000000000000', au[i], 'authenticated', 'authenticated',
            lower(names[i]) || '@history.test', '', now(), '{}', '{}', now(), now());
    insert into public.users (auth_user_id, record_source, first_name, surname, last_name, official_full_name,
                              profile_complete, church_membership_status)
    values (au[i], 'self', names[i], 'Tester', 'Tester', names[i] || ' Tester', true, 'not_connected')
    returning id into v_pid;
    p := p || v_pid;
  end loop;
  insert into public.memberships (user_id, church_id, domain_id, status, is_admin, role_type_id) values
    (p[1], BOKO, KLPT, 'verified', true, (select id from public.role_types where code = 'church_admin')),
    (p[3], KINONDONI, KLPT, 'verified', true, (select id from public.role_types where code = 'church_admin'));
  select id into v_worship from public.departments where unit_id = BOKO_UNIT and name = 'Worship & Music';
  select id into v_media from public.departments where unit_id = BOKO_UNIT and name = 'Media & Tech';
  select id into v_bethany from public.cells where church_id = BOKO and name = 'Bethany';

  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);

  -- 1. Today's leaders have a recorded term (from the migration).
  if not exists (select 1 from public.team_officer_terms where kind = 'department' and team_id = v_worship
                    and user_id = DAUDI and role = 'leader' and ended_at is null) then
    raise exception '1: existing leader not recorded';
  end if;
  n := n + 1;

  -- 2. A new leader: the old term ends, the new one starts.
  perform public.set_team_officer('department', v_worship, HALIMA, 'leader');
  j := public.team_leadership_history('department', v_worship);
  if j -> 'groups' -> 0 ->> 'title' <> 'leader'
     or j -> 'groups' -> 0 -> 'holders' -> 0 ->> 'name' <> 'Halima Juma'
     or not (j -> 'groups' -> 0 -> 'holders' -> 0 ->> 'current')::boolean
     or j -> 'groups' -> 0 -> 'holders' -> 1 ->> 'name' <> 'Daudi Swai'
     or (j -> 'groups' -> 0 -> 'holders' -> 1 ->> 'until') is null then
    raise exception '2: %', j;
  end if;
  n := n + 1;

  -- 3. Officers too: a secretary named, then replaced.
  perform public.set_team_officer('department', v_media, REHEMA, 'secretary');
  perform public.set_team_officer('department', v_media, REHEMA, 'none');
  if (select count(*) from public.team_officer_terms where team_id = v_media and role = 'secretary'
        and user_id = REHEMA and ended_at is not null) <> 1 then
    raise exception '3: secretary term not ended';
  end if;
  n := n + 1;

  -- 4. Taking an officer out of the team ends their term.
  perform public.set_team_officer('department', v_worship, NEEMA, 'treasurer');
  perform public.set_team_membership('department', v_worship, NEEMA, false);
  if exists (select 1 from public.team_officer_terms where team_id = v_worship and user_id = NEEMA
               and role = 'treasurer' and ended_at is null) then
    raise exception '4: treasurer still open';
  end if;
  n := n + 1;

  -- 5. A cell's leader moves on when they leave the church.
  perform public.set_member_status(BOKO, NEEMA, 'left');
  if exists (select 1 from public.team_officer_terms where kind = 'cell' and team_id = v_bethany
               and user_id = NEEMA and ended_at is null) then
    raise exception '5: cell leader still open after leaving';
  end if;
  n := n + 1;

  -- 6. A transfer ends their terms at the old church.
  v_req := public.request_member_transfer(BOKO, HALIMA, KINONDONI, 'Moving to Kinondoni with her family');
  perform set_config('request.jwt.claims', json_build_object('sub', au[3], 'role', 'authenticated')::text, true);
  perform public.decide_member_transfer(v_req, true);
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);
  if exists (select 1 from public.team_officer_terms where user_id = HALIMA and team_id = v_worship and ended_at is null) then
    raise exception '6: still leading after the transfer';
  end if;
  n := n + 1;

  -- 7. Closing a team ends every open term, and its history stays readable.
  perform public.set_team_officer('department', v_media, REHEMA, 'leader');
  perform public.close_team('department', v_media);
  if exists (select 1 from public.team_officer_terms where team_id = v_media and ended_at is null)
     or jsonb_array_length(public.team_leadership_history('department', v_media) -> 'groups') < 2 then
    raise exception '7: closed team';
  end if;
  n := n + 1;

  -- 8. A title's history at a church: replacing the Senior Pastor keeps the
  -- previous one, newest first, with the note for managers.
  perform public.assign_leader(BOKO_UNIT, (select id from public.leadership_titles where domain_id = KLPT and title = 'Senior Pastor'),
                               '00000000-0000-4000-e000-000000000207', null, true);
  update public.leadership_assignments set notes = 'Retired' where unit_id = BOKO_UNIT and not is_current;
  j := public.unit_leadership_history(BOKO_UNIT);
  if not exists (select 1 from jsonb_array_elements(j -> 'groups') g
                  where g ->> 'title' = 'Senior Pastor'
                    and g -> 'holders' -> 0 ->> 'name' = 'Ruth Mbwambo' and (g -> 'holders' -> 0 ->> 'current')::boolean
                    and g -> 'holders' -> 1 ->> 'until' is not null and g -> 'holders' -> 1 ->> 'note' = 'Retired') then
    raise exception '8: %', j;
  end if;
  n := n + 1;

  -- 9. A person's profile lists their past roles.
  if not exists (select 1 from jsonb_array_elements(public.directory_person(DAUDI) -> 'past_roles') r
                  where r ->> 'title' = 'Leader' and r ->> 'unit' = 'Worship & Music') then
    raise exception '9: past roles %', public.directory_person(DAUDI) -> 'past_roles';
  end if;
  n := n + 1;

  -- 10. Anyone signed in can read history, without managers' notes; not
  -- signed in, nothing.
  perform set_config('request.jwt.claims', json_build_object('sub', au[2], 'role', 'authenticated')::text, true);
  j := public.unit_leadership_history(BOKO_UNIT);
  if exists (select 1 from jsonb_array_elements(j -> 'groups') g, jsonb_array_elements(g -> 'holders') h
              where h ->> 'note' <> '') then
    raise exception '10: outsider saw notes';
  end if;
  if jsonb_array_length(public.team_leadership_history('department', v_worship) -> 'groups') = 0 then
    raise exception '10: outsider saw no team history';
  end if;
  perform set_config('request.jwt.claims', '{}', true);
  begin
    perform public.unit_leadership_history(BOKO_UNIT);
    raise exception '10: anonymous read history';
  exception when others then
    if sqlerrm <> 'not_signed_in' then raise; end if;
  end;
  n := n + 1;

  raise exception 'PASSED % checks', n;
end
$t$;

-- Run: supabase db query --local -f supabase/tests/church_people.sql
-- Server checks for 20261126090000_church_people, on the sample church
-- KLPT Bethelehemu Boko (load supabase/sample_live.sql first). One
-- transaction that always ends by raising, so nothing is kept:
-- "PASSED n checks" means every check held.
do $t$
declare
  KLPT constant uuid := '00000000-0000-4000-a000-000000000001';
  BOKO constant uuid := '00000000-0000-4000-d000-000000001001';
  names text[] := array['Asha', 'Bakari', 'Juma', 'Kaaya', 'Xavier', 'Dotto', 'Rose', 'Claimer'];
  au uuid[] := array[]::uuid[];
  p uuid[] := array[]::uuid[];
  v_auth uuid;
  v_pid uuid;
  v_top uuid;
  v_join uuid;
  j jsonb;
  n int := 0;
  i int;
  v_err text;
begin
  -- 1 Asha: Boko admin. 2 Bakari: Boko member. 3 Juma: wants to join.
  -- 4 Kaaya: KLPT admin. 5 Xavier: nobody. 6 Dotto: Juma's child (no login).
  -- 7 Rose: a Boko member record nobody signs in with. 8 Claimer: says a
  -- record is them.
  for i in 1..8 loop
    v_auth := null;
    if i not in (6, 7) then
      v_auth := gen_random_uuid();
      insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
                              raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
      values ('00000000-0000-0000-0000-000000000000', v_auth, 'authenticated', 'authenticated',
              lower(names[i]) || '@people.test', '', now(), '{}', '{}', now(), now());
    end if;
    au := au || v_auth;
    if i = 8 then
      p := p || null::uuid; -- signed in, no profile yet: that is what a claim is
      continue;
    end if;
    insert into public.users (auth_user_id, record_source, first_name, surname, last_name,
                              official_full_name, email, profile_complete, church_membership_status)
    values (v_auth, case when v_auth is null then 'church' else 'self' end, names[i], 'Test', 'Test',
            names[i] || ' Test', case when v_auth is null then null else lower(names[i]) || '@people.test' end,
            true, 'not_connected')
    returning id into v_pid;
    p := p || v_pid;
  end loop;

  -- Only Asha is Boko's admin for this test.
  update public.memberships set is_admin = false where church_id = BOKO;
  insert into public.memberships (user_id, church_id, domain_id, status, is_admin, role_type_id) values
    (p[1], BOKO, KLPT, 'verified', true, (select id from public.role_types where code = 'church_admin')),
    (p[2], BOKO, KLPT, 'verified', false, (select id from public.role_types where code = 'member')),
    (p[7], BOKO, KLPT, 'verified', false, (select id from public.role_types where code = 'member'));
  insert into public.guardians (guardian_id, dependant_id) values (p[3], p[6]);
  insert into public.memberships (user_id, church_id, domain_id, status, role_type_id)
  values (p[6], BOKO, KLPT, 'unverified', (select id from public.role_types where code = 'member'));

  select u.id into v_top from public.org_units u join public.org_levels l on l.id = u.level_id
   where u.domain_id = KLPT order by l.level_num, u.created_at limit 1;
  insert into public.org_unit_roles (user_id, unit_id, role_category_id, notes) values (p[4], v_top, 2, 'test');

  -- Juma asks to join; Claimer says Rose's record is them.
  perform set_config('request.jwt.claims', json_build_object('sub', au[3], 'role', 'authenticated')::text, true);
  v_join := public.request_to_join(BOKO);
  insert into public.account_link_requests (record_id, auth_user_id, church_id, claimant_profile, check_used, matched)
  values (p[7], au[8], BOKO, '{"first_name":"Rose","middle_name":"","surname":"Claimer"}', 'none',
          '{"names":true,"check":"none","gender":true,"verified_phone":false}');

  -- 1. The admin sees Juma waiting, with his child under him (not apart).
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);
  j := public.church_people(BOKO);
  if not exists (select 1 from jsonb_array_elements(j -> 'joining') e
                  where (e ->> 'person_id')::uuid = p[3] and e -> 'dependants' = '["Dotto Test"]'::jsonb
                    and e ->> 'contact' = 'juma@people.test') then
    raise exception '1: joining %', j -> 'joining';
  end if;
  if exists (select 1 from jsonb_array_elements(j -> 'joining') e where (e ->> 'person_id')::uuid = p[6]) then
    raise exception '1: dependant listed on their own';
  end if;
  if (j ->> 'can_remove_last')::boolean then raise exception '1: church admin may remove last'; end if;
  n := n + 1;

  -- 2. The claim shows what the claimant typed.
  if not exists (select 1 from jsonb_array_elements(j -> 'claims') e
                  where e ->> 'record_name' = 'Rose Test' and e ->> 'claimant_name' = 'Rose Claimer'
                    and e ->> 'claimant_contact' = 'claimer@people.test') then
    raise exception '2: claims %', j -> 'claims';
  end if;
  n := n + 1;

  -- 3. Members: admins first, and who is me.
  if (j -> 'members' -> 0 ->> 'person_id')::uuid <> p[1]
     or not (j -> 'members' -> 0 ->> 'is_me')::boolean then
    raise exception '3: members %', j -> 'members';
  end if;
  n := n + 1;

  -- 4. Nobody else can see a church's people.
  perform set_config('request.jwt.claims', json_build_object('sub', au[5], 'role', 'authenticated')::text, true);
  begin
    perform public.church_people(BOKO);
    raise exception '4: outsider saw people';
  exception when insufficient_privilege then n := n + 1;
  end;

  -- 5. Approving Juma approves his child too, and both become members.
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);
  perform public.decide_membership(v_join, true);
  j := public.church_people(BOKO);
  if jsonb_array_length(j -> 'joining') <> 0
     or (select count(*) from jsonb_array_elements(j -> 'members') e
          where (e ->> 'person_id')::uuid in (p[3], p[6])) <> 2 then
    raise exception '5: %', j;
  end if;
  n := n + 1;

  -- 6. The admin makes Bakari an admin.
  perform public.set_church_admin(BOKO, p[2], true);
  if not exists (select 1 from public.memberships where church_id = BOKO and user_id = p[2] and is_admin
                    and role_type_id = (select id from public.role_types where code = 'church_admin')) then
    raise exception '6: not admin';
  end if;
  n := n + 1;

  -- 7. A record nobody signs in with can't be made an admin.
  begin
    perform public.set_church_admin(BOKO, p[7], true);
    raise exception '7: record made admin';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'no_login' then raise; end if;
    n := n + 1;
  end;

  -- 8. Nor someone who isn't a member.
  begin
    perform public.set_church_admin(BOKO, p[5], true);
    raise exception '8: outsider made admin';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'not_member' then raise; end if;
    n := n + 1;
  end;

  -- 9. Bakari removes Asha; then can't remove himself, the last admin.
  perform set_config('request.jwt.claims', json_build_object('sub', au[2], 'role', 'authenticated')::text, true);
  perform public.set_church_admin(BOKO, p[1], false);
  begin
    perform public.set_church_admin(BOKO, p[2], false);
    raise exception '9: removed the last admin';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'last_admin' then raise; end if;
    n := n + 1;
  end;

  -- 10. Asha, no longer an admin, can't see the People screen.
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);
  begin
    perform public.church_people(BOKO);
    raise exception '10: former admin saw people';
  exception when insufficient_privilege then n := n + 1;
  end;

  -- 11. KLPT's admin can remove Boko's last admin, then appoint another.
  perform set_config('request.jwt.claims', json_build_object('sub', au[4], 'role', 'authenticated')::text, true);
  if not (public.church_people(BOKO) ->> 'can_remove_last')::boolean then
    raise exception '11: organisation admin flag';
  end if;
  perform public.set_church_admin(BOKO, p[2], false);
  perform public.set_church_admin(BOKO, p[3], true);
  if (select count(*) from public.memberships where church_id = BOKO and is_admin) <> 1 then
    raise exception '11: admins';
  end if;
  n := n + 1;

  -- 12. Every change is in the audit log.
  if (select count(*) from public.audit_logs
       where action in ('church_admin_added', 'church_admin_removed') and actor_id = any(p)) <> 4 then
    raise exception '12: audit rows';
  end if;
  n := n + 1;

  raise exception 'PASSED % checks', n;
end
$t$;

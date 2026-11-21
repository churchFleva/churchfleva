-- Run: supabase db query --local -f supabase/tests/transfer_escalation.sql
-- Server checks for 20261203090000_transfer_escalation, on the sample data.
-- One transaction that always ends by raising, so nothing is kept:
-- "PASSED n checks" means every check held.
do $t$
declare
  KLPT constant uuid := '00000000-0000-4000-a000-000000000001';
  NATIONAL constant uuid := '00000000-0000-4000-c000-000000000100';
  BOKO constant uuid := '00000000-0000-4000-d000-000000001001';
  KINONDONI constant uuid := '00000000-0000-4000-d000-000000001002';
  GRACE constant uuid := '00000000-0000-4000-e000-000000000001';
  JOSEPH constant uuid := '00000000-0000-4000-e000-000000000002';
  names text[] := array['Bokoadmin', 'Kinadmin', 'Org'];
  au uuid[] := array[gen_random_uuid(), gen_random_uuid(), gen_random_uuid()];
  p uuid[] := array[]::uuid[];
  v_pid uuid;
  j jsonb;
  n int := 0;
  i int;
  v_err text;
  v_late uuid;
  v_fresh uuid;
begin
  for i in 1..3 loop
    insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
                            raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
    values ('00000000-0000-0000-0000-000000000000', au[i], 'authenticated', 'authenticated',
            lower(names[i]) || '@escalation.test', '', now(), '{}', '{}', now(), now());
    insert into public.users (auth_user_id, record_source, first_name, surname, last_name, official_full_name,
                              profile_complete, church_membership_status)
    values (au[i], 'self', names[i], 'Tester', 'Tester', names[i] || ' Tester', true, 'not_connected')
    returning id into v_pid;
    p := p || v_pid;
  end loop;
  insert into public.memberships (user_id, church_id, domain_id, status, is_admin, role_type_id) values
    (p[1], BOKO, KLPT, 'verified', true, (select id from public.role_types where code = 'church_admin')),
    (p[2], KINONDONI, KLPT, 'verified', true, (select id from public.role_types where code = 'church_admin'));
  insert into public.org_unit_roles (user_id, unit_id, role_category_id, notes) values (p[3], NATIONAL, 2, 'test');

  -- Two transfers from Boko to Kinondoni: one three days old, one new.
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);
  v_late := public.request_member_transfer(BOKO, GRACE, KINONDONI, 'Moving to Kinondoni for work');
  v_fresh := public.request_member_transfer(BOKO, JOSEPH, KINONDONI, 'Joining his mother at Kinondoni');
  update public.member_transfer_requests
     set created_at = now() - interval '3 days', escalation_deadline = now() - interval '1 day'
   where id = v_late;

  -- 1. A new request gets its 48-hour deadline.
  if (select escalation_deadline from public.member_transfer_requests where id = v_fresh)
     not between now() + interval '47 hours' and now() + interval '49 hours' then
    raise exception '1: deadline';
  end if;
  n := n + 1;

  -- 2. Both churches see which one is overdue.
  j := public.church_people(BOKO);
  if not exists (select 1 from jsonb_array_elements(j -> 'transfers_out') x
                  where (x ->> 'id')::uuid = v_late and (x ->> 'overdue')::boolean)
     or exists (select 1 from jsonb_array_elements(j -> 'transfers_out') x
                 where (x ->> 'id')::uuid = v_fresh and (x ->> 'overdue')::boolean) then
    raise exception '2: %', j -> 'transfers_out';
  end if;
  n := n + 1;

  -- 3. The organisation's admins see the overdue one only, and only they.
  perform set_config('request.jwt.claims', json_build_object('sub', au[3], 'role', 'authenticated')::text, true);
  j := public.organisation_transfers(KLPT);
  if jsonb_array_length(j -> 'overdue') <> 1 or (j -> 'overdue' -> 0 ->> 'id')::uuid <> v_late
     or (j -> 'overdue' -> 0 ->> 'hours')::int < 48 then
    raise exception '3: %', j;
  end if;
  perform set_config('request.jwt.claims', json_build_object('sub', au[2], 'role', 'authenticated')::text, true);
  begin
    perform public.organisation_transfers(KLPT);
    raise exception '3: church admin saw the organisation list';
  exception when insufficient_privilege then null;
  end;
  n := n + 1;

  -- 4. The organisation accepts the overdue transfer.
  perform set_config('request.jwt.claims', json_build_object('sub', au[3], 'role', 'authenticated')::text, true);
  perform public.decide_member_transfer(v_late, true);
  if (select church_id from public.users where id = GRACE) <> KINONDONI then raise exception '4: not moved'; end if;
  n := n + 1;

  -- 5. Kinondoni declines the other; the organisation overrides it.
  perform set_config('request.jwt.claims', json_build_object('sub', au[2], 'role', 'authenticated')::text, true);
  perform public.decide_member_transfer(v_fresh, false, 'We have no space this month');
  begin
    perform public.override_member_transfer(v_fresh);
    raise exception '5: church admin overrode';
  exception when insufficient_privilege then null;
  end;
  perform set_config('request.jwt.claims', json_build_object('sub', au[3], 'role', 'authenticated')::text, true);
  j := public.organisation_transfers(KLPT);
  if (j -> 'declined' -> 0 ->> 'decline_reason') <> 'We have no space this month' then raise exception '5: %', j; end if;
  perform public.override_member_transfer(v_fresh, 'He lives next to Kinondoni');
  if (select church_id from public.users where id = JOSEPH) <> KINONDONI
     or not (select domain_override from public.member_transfer_requests where id = v_fresh) then
    raise exception '5: override did not complete';
  end if;
  if jsonb_array_length(public.organisation_transfers(KLPT) -> 'declined') <> 0 then raise exception '5: still listed'; end if;
  n := n + 1;

  -- 6. Only a declined transfer can be overridden.
  begin
    perform public.override_member_transfer(v_late);
    raise exception '6: overrode an accepted transfer';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'not_declined' then raise; end if;
    n := n + 1;
  end;

  raise exception 'PASSED % checks', n;
end
$t$;

-- Run: supabase db query --local -f supabase/tests/organisation_admins.sql
-- Server checks for 20261125090000_organisation_admins. Runs in one
-- transaction and always ends by raising, so nothing it does is kept:
-- "PASSED n checks" means every check held.
do $t$
declare
  VCC constant uuid := '00000000-0000-4000-a000-000000000004';
  KLPT constant uuid := '00000000-0000-4000-a000-000000000001';
  v_top uuid;
  au uuid[] := array[gen_random_uuid(), gen_random_uuid(), gen_random_uuid(), gen_random_uuid()];
  p uuid[] := array[]::uuid[];
  v_pid uuid;
  j jsonb;
  n int := 0;
  i int;
  v_err text;
  names text[] := array['Staff', 'Amina', 'Baraka', 'Chausiku'];
begin
  -- People: 1 staff, 2 and 3 admins of VCC, 4 an ordinary member.
  for i in 1..4 loop
    insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
                            raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
    values ('00000000-0000-0000-0000-000000000000', au[i], 'authenticated', 'authenticated',
            lower(names[i]) || '@orgadmins.test', '', now(), '{}', '{}', now(), now());
    insert into public.users (auth_user_id, record_source, first_name, surname, last_name,
                              official_full_name, email, profile_complete, church_membership_status)
    values (au[i], 'self', names[i], 'Test', 'Test', names[i] || ' Test',
            lower(names[i]) || '@orgadmins.test', true, 'not_connected')
    returning id into v_pid;
    p := p || v_pid;
  end loop;

  insert into public.system_role_assignments (user_id, system_role_id)
  select p[1], id from public.system_roles
   where is_active and (can_manage_churches or can_manage_domains) limit 1;
  if not found then raise exception 'setup: no platform system role locally'; end if;

  select u.id into v_top from public.org_units u join public.org_levels l on l.id = u.level_id
   where u.domain_id = VCC order by l.level_num, u.created_at limit 1;
  -- Only our two people are VCC admins for this test.
  update public.org_unit_roles r set is_active = false from public.org_units u
   where u.id = r.unit_id and u.domain_id = VCC and r.role_category_id in (1, 2);
  insert into public.org_unit_roles (user_id, unit_id, role_category_id, notes)
  values (p[2], v_top, 2, 'test'), (p[3], v_top, 2, 'test');

  -- 1. An admin sees the organisation's admins, and which one is them.
  perform set_config('request.jwt.claims', json_build_object('sub', au[2], 'role', 'authenticated')::text, true);
  j := public.organisation_admins(VCC);
  if jsonb_array_length(j) <> 2 then raise exception '1: expected 2 admins, got %', j; end if;
  if not exists (select 1 from jsonb_array_elements(j) e
                  where (e ->> 'id')::uuid = p[2] and (e ->> 'is_me')::boolean
                    and e ->> 'contact' = 'amina@orgadmins.test') then
    raise exception '1: is_me or contact wrong: %', j;
  end if;
  n := n + 1;

  -- 2. An ordinary member can't see them.
  perform set_config('request.jwt.claims', json_build_object('sub', au[4], 'role', 'authenticated')::text, true);
  begin
    perform public.organisation_admins(VCC);
    raise exception '2: member listed admins';
  exception when insufficient_privilege then n := n + 1;
  end;

  -- 3. An organisation admin appoints another admin by email.
  perform set_config('request.jwt.claims', json_build_object('sub', au[2], 'role', 'authenticated')::text, true);
  j := public.appoint_organisation_admin(VCC, 'Chausiku@OrgAdmins.test');
  if j ->> 'name' <> 'Chausiku Test' then raise exception '3: %', j; end if;
  if jsonb_array_length(public.organisation_admins(VCC)) <> 3 then raise exception '3: not 3 admins'; end if;
  n := n + 1;

  -- 4. ...but not to an organisation they don't administer.
  begin
    perform public.appoint_organisation_admin(KLPT, 'chausiku@orgadmins.test');
    raise exception '4: appointed to KLPT';
  exception when insufficient_privilege then n := n + 1;
  end;

  -- 5. The new admin removes another admin.
  perform set_config('request.jwt.claims', json_build_object('sub', au[4], 'role', 'authenticated')::text, true);
  perform public.remove_organisation_admin(VCC, p[2]);
  if exists (select 1 from jsonb_array_elements(public.organisation_admins(VCC)) e
              where (e ->> 'id')::uuid = p[2]) then
    raise exception '5: still listed';
  end if;
  n := n + 1;

  -- 6. Removing someone who isn't an admin.
  begin
    perform public.remove_organisation_admin(VCC, p[2]);
    raise exception '6: removed twice';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'not_admin' then raise; end if;
    n := n + 1;
  end;

  -- 7. Removing yourself is fine while another admin is left.
  perform public.remove_organisation_admin(VCC, p[4]);
  if public.fn_is_domain_admin(VCC) then raise exception '7: still admin'; end if;
  n := n + 1;

  -- 8. ...and once removed, you can't manage admins any more.
  begin
    perform public.remove_organisation_admin(VCC, p[3]);
    raise exception '8: removed while not an admin';
  exception when insufficient_privilege then n := n + 1;
  end;

  -- 9. The last admin can't be removed by the organisation itself.
  perform set_config('request.jwt.claims', json_build_object('sub', au[3], 'role', 'authenticated')::text, true);
  begin
    perform public.remove_organisation_admin(VCC, p[3]);
    raise exception '9: removed the last admin';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'last_admin' then raise; end if;
    n := n + 1;
  end;

  -- 10. ChurchFleva can, and the organisation is left with none.
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);
  if jsonb_array_length(public.organisation_admins(VCC)) <> 1 then raise exception '10: staff list'; end if;
  perform public.remove_organisation_admin(VCC, p[3]);
  if jsonb_array_length(public.organisation_admins(VCC)) <> 0 then raise exception '10: not empty'; end if;
  if not exists (select 1 from jsonb_array_elements(public.organisations_overview()) o
                  where (o ->> 'id')::uuid = VCC and jsonb_array_length(o -> 'admins') = 0) then
    raise exception '10: overview still shows admins';
  end if;
  n := n + 1;

  -- 11. ChurchFleva appoints again, reusing the removed role.
  perform public.appoint_organisation_admin(VCC, 'baraka@orgadmins.test');
  if jsonb_array_length(public.organisation_admins(VCC)) <> 1 then raise exception '11: not re-appointed'; end if;
  n := n + 1;

  -- 12. Every removal is in the audit log.
  if (select count(*) from public.audit_logs
       where action = 'organisation_admin_removed' and target_id = VCC
         and actor_id = any(p)) <> 3 then
    raise exception '12: audit rows %', (select count(*) from public.audit_logs
       where action = 'organisation_admin_removed' and target_id = VCC);
  end if;
  n := n + 1;

  raise exception 'PASSED % checks', n;
end
$t$;

-- Run: supabase db query --local -f supabase/tests/directory_more.sql
-- Server checks for 20261208090000_directory_more, on the sample data. One
-- transaction that always ends by raising, so nothing is kept:
-- "PASSED n checks" means every check held.
do $t$
declare
  KLPT constant uuid := '00000000-0000-4000-a000-000000000001';
  NATIONAL constant uuid := '00000000-0000-4000-c000-000000000100';
  DAR constant uuid := '00000000-0000-4000-c000-000000000101';
  BOKO_UNIT constant uuid := '00000000-0000-4000-c000-000000001001';
  BOKO constant uuid := '00000000-0000-4000-d000-000000001001';
  au uuid := gen_random_uuid();
  v_pid uuid;
  j jsonb;
  n int := 0;
begin
  insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
                          raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
  values ('00000000-0000-0000-0000-000000000000', au, 'authenticated', 'authenticated',
          'member@directory-more.test', '', now(), '{}', '{}', now(), now());
  insert into public.users (auth_user_id, record_source, first_name, surname, last_name, official_full_name,
                            profile_complete, church_membership_status)
  values (au, 'self', 'Member', 'Tester', 'Tester', 'Member Tester', true, 'not_connected')
  returning id into v_pid;
  insert into public.memberships (user_id, church_id, domain_id, status, is_admin, role_type_id) values
    (v_pid, BOKO, KLPT, 'verified', false, (select id from public.role_types where code = 'member'));
  perform set_config('request.jwt.claims', json_build_object('sub', au, 'role', 'authenticated')::text, true);

  -- 1. Churches under Dar es Salaam come with their coordinates, and so
  -- does a church's own page; what was there before is kept.
  j := public.directory_unit(DAR);
  if not exists (select 1 from jsonb_array_elements(j -> 'children') c
                  where c ->> 'name' = 'KLPT Bethelehemu Boko' and (c ->> 'latitude')::float < -6
                    and c ? 'senior_pastor')
     or not (j ? 'leaders') then
    raise exception '1: %', j;
  end if;
  j := public.directory_unit(BOKO_UNIT);
  if (j ->> 'latitude') is null or (j ->> 'longitude') is null then
    raise exception '1: church %', j;
  end if;
  n := n + 1;

  -- 2. Every pastor in the organisation, with where they serve; only
  -- pastors.
  j := public.directory_leaders(NATIONAL, 'pastoral_position');
  if jsonb_array_length(j -> 'leaders') < 2
     or exists (select 1 from jsonb_array_elements(j -> 'leaders') x where x ->> 'title' not ilike '%pastor%')
     or not exists (select 1 from jsonb_array_elements(j -> 'leaders') x where x ->> 'unit' = 'KLPT Bethelehemu Boko') then
    raise exception '2: %', j;
  end if;
  n := n + 1;

  -- 3. A province holds fewer than the whole organisation; bishops sit
  -- above churches.
  if jsonb_array_length(public.directory_leaders(DAR, 'pastoral_position') -> 'leaders')
     > jsonb_array_length(public.directory_leaders(NATIONAL, 'pastoral_position') -> 'leaders')
     or jsonb_array_length(public.directory_leaders(NATIONAL, 'oversight_episcopal') -> 'leaders') < 1 then
    raise exception '3';
  end if;
  begin
    perform public.directory_leaders(NATIONAL, 'church_admin');
    raise exception '3: any category';
  exception when sqlstate '22023' then
    if sqlerrm <> 'category_required' then raise; end if;
  end;
  n := n + 1;

  raise exception 'PASSED % checks', n;
end
$t$;

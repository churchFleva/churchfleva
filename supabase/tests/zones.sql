-- Run: supabase db query --local -f supabase/tests/zones.sql
-- Server checks for 20261204090000_cells_zones, on the sample data. One
-- transaction that always ends by raising, so nothing is kept:
-- "PASSED n checks" means every check held.
do $t$
declare
  KLPT constant uuid := '00000000-0000-4000-a000-000000000001';
  BOKO constant uuid := '00000000-0000-4000-d000-000000001001';
  HALIMA constant uuid := '00000000-0000-4000-e000-000000000212';
  PETER constant uuid := '00000000-0000-4000-e000-000000000213';
  GRACE constant uuid := '00000000-0000-4000-e000-000000000001';
  JOSEPH constant uuid := '00000000-0000-4000-e000-000000000002';
  UPENDO constant uuid := '00000000-0000-4000-e000-000000000216';
  names text[] := array['Admin', 'Zoner', 'Member'];
  au uuid[] := array[gen_random_uuid(), gen_random_uuid(), gen_random_uuid()];
  p uuid[] := array[]::uuid[];
  v_pid uuid;
  j jsonb;
  n int := 0;
  i int;
  v_err text;
  v_north uuid;
  v_morning uuid;
  v_corner uuid;
  v_new uuid;
begin
  for i in 1..3 loop
    insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
                            raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
    values ('00000000-0000-0000-0000-000000000000', au[i], 'authenticated', 'authenticated',
            lower(names[i]) || '@zones.test', '', now(), '{}', '{}', now(), now());
    insert into public.users (auth_user_id, record_source, first_name, surname, last_name, official_full_name,
                              profile_complete, church_membership_status)
    values (au[i], 'self', names[i], 'Tester', 'Tester', names[i] || ' Tester', true, 'not_connected')
    returning id into v_pid;
    p := p || v_pid;
  end loop;
  insert into public.memberships (user_id, church_id, domain_id, status, is_admin, role_type_id) values
    (p[1], BOKO, KLPT, 'verified', true, (select id from public.role_types where code = 'church_admin')),
    (p[2], BOKO, KLPT, 'verified', false, (select id from public.role_types where code = 'member')),
    (p[3], BOKO, KLPT, 'verified', false, (select id from public.role_types where code = 'member'));
  select id into v_morning from public.cells where church_id = BOKO and name = 'Morning Star';
  select id into v_corner from public.cells where church_id = BOKO and name = 'Cornerstone';

  -- ── The church's admin ──
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);

  -- 1. A zone, with two cells and a leader; the same name twice is refused.
  v_north := public.save_zone(BOKO, '{"name": "North"}');
  perform public.set_cell_zone(v_morning, v_north);
  perform public.set_cell_zone(v_corner, v_north);
  perform public.set_zone_leader(v_north, p[2]);
  begin
    perform public.save_zone(BOKO, '{"name": "north"}');
    raise exception '1: duplicate';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'name_taken' then raise; end if;
  end;
  j := public.church_zones(BOKO);
  if jsonb_array_length(j -> 'zones') <> 1 or jsonb_array_length(j -> 'zones' -> 0 -> 'cells') <> 2
     or j -> 'zones' -> 0 -> 'leader' ->> 'name' <> 'Zoner Tester' or jsonb_array_length(j -> 'unzoned') <> 2 then
    raise exception '1: %', j;
  end if;
  n := n + 1;

  -- 2. A cell's page says its zone; the zone leader's term is recorded.
  if public.team_detail('cell', v_morning) -> 'zone' ->> 'name' <> 'North'
     or not exists (select 1 from public.team_officer_terms where kind = 'zone' and team_id = v_north
                      and user_id = p[2] and ended_at is null) then
    raise exception '2: zone on the page / leader term';
  end if;
  n := n + 1;

  -- ── The zone's leader ──
  perform set_config('request.jwt.claims', json_build_object('sub', au[2], 'role', 'authenticated')::text, true);

  -- 3. Manages the cells in their zone (adds a member), not others, and
  -- can't manage zones themselves.
  perform public.set_team_membership('cell', v_morning, p[3], true);
  begin
    perform public.set_team_membership('cell', (select id from public.cells where church_id = BOKO and name = 'Bethany'), p[3], true);
    raise exception '3: managed a cell outside the zone';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.save_zone(BOKO, '{"name": "South"}');
    raise exception '3: zone leader made a zone';
  exception when insufficient_privilege then null;
  end;
  n := n + 1;

  -- 4. Splits a cell that has grown: chosen members and a new leader move;
  -- the new cell stays in the zone.
  begin
    perform public.split_cell(v_morning, 'Morning Star 2', array[GRACE, JOSEPH], UPENDO);
    raise exception '4: leader not among the members';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'leader_required' then raise; end if;
  end;
  begin
    perform public.split_cell(v_morning, 'Morning Star 2', array[GRACE, HALIMA], GRACE);
    raise exception '4: moved the old leader';
  exception when others then
    get stacked diagnostics v_err = message_text;
    if v_err <> 'not_in_cell' then raise; end if;
  end;
  v_new := public.split_cell(v_morning, 'Morning Star 2', array[GRACE, JOSEPH], GRACE);
  if (select zone_id from public.cells where id = v_new) <> v_north
     or (select leader_id from public.cells where id = v_new) <> GRACE
     or exists (select 1 from public.cell_members where cell_id = v_morning and user_id in (GRACE, JOSEPH))
     or (select count(*) from public.cell_members where cell_id = v_new) <> 2 then
    raise exception '4: split';
  end if;
  n := n + 1;

  -- ── A plain member ──
  perform set_config('request.jwt.claims', json_build_object('sub', au[3], 'role', 'authenticated')::text, true);

  -- 5. Sees the zones; can't split or manage.
  if jsonb_array_length(public.church_zones(BOKO) -> 'zones' -> 0 -> 'cells') <> 3
     or (public.church_zones(BOKO) ->> 'can_manage')::boolean then
    raise exception '5: member view';
  end if;
  begin
    perform public.split_cell(v_corner, 'Corner 2', array[PETER], PETER);
    raise exception '5: member split a cell';
  exception when insufficient_privilege then null;
  end;
  n := n + 1;

  -- 6. Closing a zone keeps its cells, in no zone, and ends the leader's
  -- term.
  perform set_config('request.jwt.claims', json_build_object('sub', au[1], 'role', 'authenticated')::text, true);
  perform public.close_zone(v_north);
  if exists (select 1 from public.cells where zone_id = v_north)
     or jsonb_array_length(public.church_zones(BOKO) -> 'unzoned') <> 5
     or exists (select 1 from public.team_officer_terms where kind = 'zone' and team_id = v_north and ended_at is null) then
    raise exception '6: close';
  end if;
  n := n + 1;

  raise exception 'PASSED % checks', n;
end
$t$;

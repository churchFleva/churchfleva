-- Sample data for the Directory (docs/directory.md), for trying the app
-- against the live project before launch. Load after supabase/sample_live.sql
-- (and, optionally, supabase/sample_live_accounts.sql: if those sign-ins
-- exist, Rev. Samson Mollel becomes Boko's Senior Pastor and Elias Kaaya the
-- Bishop of Dar es Salaam).
--
-- KLPT's leadership titles; leaders at national, province and church level;
-- more Boko members with mixed privacy settings; department, group and cell
-- leaders; and the Mollel family. Everything hangs off the sample
-- organisations and the 00000000-0000-4000-e000- person range, so
-- supabase/sample_live_remove.sql removes it too.
-- One statement (the Supabase query runner takes one), all or nothing.
do $sample$
declare
  KLPT constant uuid := '00000000-0000-4000-a000-000000000001';
  NATIONAL constant uuid := '00000000-0000-4000-c000-000000000100';
  DAR constant uuid := '00000000-0000-4000-c000-000000000101';
  PWANI constant uuid := '00000000-0000-4000-c000-000000000102';
  MOROGORO constant uuid := '00000000-0000-4000-c000-000000000103';
  BOKO constant uuid := '00000000-0000-4000-d000-000000001001';
  BOKO_UNIT constant uuid := '00000000-0000-4000-c000-000000001001';
  GRACE constant uuid := '00000000-0000-4000-e000-000000000001';
  JOSEPH constant uuid := '00000000-0000-4000-e000-000000000002';
  r record;
  v_id uuid;
  v_samson uuid;
  v_elias uuid;
  v_family uuid;
begin
  if not exists (select 1 from public.churches where id = BOKO) then
    raise exception 'Load supabase/sample_live.sql first';
  end if;

  -- People. No login: they are records the churches keep. Phone numbers are
  -- made up (+255 754 0003xx).
  for r in select * from (values
    -- n, first, surname, gender, born, church (suffix), area, city
    (201, 'Gideon', 'Mwakalinga', 1, date '1961-05-02', '1002', 'Kinondoni', 'Dar es Salaam'),
    (202, 'Lucy', 'Temba', 2, date '1972-09-18', '1003', 'Mbezi Beach', 'Dar es Salaam'),
    (203, 'Abel', 'Nyirenda', 1, date '1968-01-25', '1004', 'Kibaha', 'Pwani'),
    (204, 'Mary', 'Lyimo', 2, date '1979-11-07', '1002', 'Kinondoni', 'Dar es Salaam'),
    (205, 'Thomas', 'Mrema', 1, date '1965-03-30', '1004', 'Kibaha', 'Pwani'),
    (206, 'Paulo', 'Mwita', 1, date '1963-07-12', '1005', 'Kihonda', 'Morogoro'),
    (207, 'Ruth', 'Mbwambo', 2, date '1984-02-14', '1001', 'Boko', 'Dar es Salaam'),
    (208, 'Daudi', 'Swai', 1, date '1975-06-21', '1001', 'Bunju', 'Dar es Salaam'),
    (209, 'Neema', 'Kileo', 2, date '1988-12-03', '1001', 'Boko', 'Dar es Salaam'),
    (210, 'Agnes', 'Mushi', 2, date '1982-04-09', '1001', 'Tegeta', 'Dar es Salaam'),
    (211, 'Baraka', 'Minja', 1, date '1996-08-15', '1001', 'Boko', 'Dar es Salaam'),
    (212, 'Halima', 'Juma', 2, date '1990-10-28', '1001', 'Boko', 'Dar es Salaam'),
    (213, 'Peter', 'Swai', 1, date '1986-01-19', '1001', 'Bunju', 'Dar es Salaam'),
    (214, 'Rehema', 'Kisanga', 2, date '1993-05-05', '1001', 'Mbweni', 'Dar es Salaam'),
    (215, 'Isaac', 'Lyimo', 1, date '1981-09-09', '1001', 'Tegeta', 'Dar es Salaam'),
    (216, 'Upendo', 'Massawe', 2, date '1991-03-22', '1001', 'Boko', 'Dar es Salaam'),
    (217, 'Frank', 'Mollel', 1, date '2009-07-01', '1001', 'Boko', 'Dar es Salaam'),
    (218, 'Zawadi', 'Mollel', 2, date '2013-02-17', '1001', 'Boko', 'Dar es Salaam'),
    (219, 'Daniel', 'Mushi', 1, date '1970-08-08', '1002', 'Kinondoni', 'Dar es Salaam'),
    (220, 'Ruth', 'Kimaro', 2, date '1977-04-26', '1003', 'Mbezi Beach', 'Dar es Salaam'),
    (221, 'Peter', 'Massawe', 1, date '1969-10-10', '1004', 'Kibaha', 'Pwani'),
    (222, 'John', 'Shirima', 1, date '1966-12-12', '1005', 'Morogoro', 'Morogoro'))
    as t(n, first_name, surname, gender, born, church, area, city)
  loop
    v_id := ('00000000-0000-4000-e000-000000000' || r.n)::uuid;
    insert into public.users (id, record_source, is_manual_member, first_name, surname, last_name,
                              official_full_name, gender_id, date_of_birth, phone, church_id, domain_id,
                              church_membership_status, home_area, city, profile_complete)
    values (v_id, 'church', true, r.first_name, r.surname, r.surname, r.first_name || ' ' || r.surname,
            r.gender, r.born, '+255754000' || (r.n + 100), ('00000000-0000-4000-d000-00000000' || r.church)::uuid,
            KLPT, 'approved', r.area, r.city, true);
    insert into public.memberships (user_id, church_id, domain_id, status, role_type_id, joined_at)
    values (v_id, ('00000000-0000-4000-d000-00000000' || r.church)::uuid, KLPT, 'verified',
            (select id from public.role_types where code = 'member'), current_date - (r.n * 7));
  end loop;

  -- Some details, for the profile pages.
  update public.users set email = 'baraka.minja@example.com', social_instagram = 'barakaminja.media',
                          social_youtube = 'BokoMediaTeam'
   where id = '00000000-0000-4000-e000-000000000211';
  update public.users set social_facebook = 'BishopGideonMwakalinga', email = 'presiding.bishop@example.com'
   where id = '00000000-0000-4000-e000-000000000201';
  update public.users set social_instagram = 'daudi.swai.worship' where id = '00000000-0000-4000-e000-000000000208';
  update public.users set email = 'secretary.boko@example.com' where id = '00000000-0000-4000-e000-000000000210';

  -- The sample sign-ins, if loaded; otherwise records with their names.
  select p.id into v_samson from public.users p join auth.users a on a.id = p.auth_user_id
   where a.email = 'admin.boko@churchfleva.test';
  if v_samson is null then
    v_samson := '00000000-0000-4000-e000-000000000224';
    insert into public.users (id, record_source, is_manual_member, first_name, surname, last_name,
                              official_full_name, gender_id, phone, church_id, domain_id, church_membership_status)
    values (v_samson, 'church', true, 'Samson', 'Mollel', 'Mollel', 'Samson Mollel', 1, '+255754000324',
            BOKO, KLPT, 'approved');
    insert into public.memberships (user_id, church_id, domain_id, status, role_type_id)
    values (v_samson, BOKO, KLPT, 'verified', (select id from public.role_types where code = 'member'));
  end if;
  select p.id into v_elias from public.users p join auth.users a on a.id = p.auth_user_id
   where a.email = 'bishop.klpt@churchfleva.test';
  if v_elias is null then
    v_elias := '00000000-0000-4000-e000-000000000223';
    insert into public.users (id, record_source, is_manual_member, first_name, surname, last_name,
                              official_full_name, gender_id, phone, domain_id, church_membership_status)
    values (v_elias, 'church', true, 'Elias', 'Kaaya', 'Kaaya', 'Elias Kaaya', 1, '+255754000323',
            KLPT, 'not_connected');
  end if;
  update public.users set phone = coalesce(phone, '+255754000324') where id = v_samson;
  update public.users set phone = coalesce(phone, '+255754000323') where id = v_elias;

  -- Privacy (no row = members only). Leaders share their phone publicly;
  -- others keep things closer.
  insert into public.user_privacy_settings (user_id, field_id, privacy_level_id)
  select ('00000000-0000-4000-e000-000000000' || n)::uuid,
         (select id from public.privacy_fields where code = f),
         (select id from public.privacy_levels where code = l)
    from (values
      (201, 'phone', 'public'), (201, 'email', 'public'), (201, 'social_links', 'public'),
      (202, 'phone', 'public'), (205, 'phone', 'public'), (206, 'phone', 'public'),
      (207, 'phone', 'public'), (208, 'social_links', 'public'),
      (211, 'email', 'public'), (211, 'social_links', 'public'),
      (212, 'phone', 'leaders'),
      (213, 'phone', 'private'), (213, 'date_of_birth', 'private'), (213, 'address', 'private'),
      (219, 'phone', 'public'), (220, 'phone', 'public'), (221, 'phone', 'public'), (222, 'phone', 'public'))
      as t(n, f, l);
  insert into public.user_privacy_settings (user_id, field_id, privacy_level_id)
  select x, (select id from public.privacy_fields where code = 'phone'),
         (select id from public.privacy_levels where code = 'public')
    from unnest(array[v_samson, v_elias]) x
  on conflict do nothing;

  -- KLPT's leadership titles (docs/leadership.md): six for levels above the
  -- church, five for a church.
  insert into public.leadership_titles (domain_id, title, title_sw, level_num, sort_order,
                                        platform_category_id, level_scope)
  select KLPT, t, sw, lvl, so, (select id from public.platform_role_categories where code = cat), scope
    from (values
      ('Presiding Bishop', 'Askofu Mkuu', 1, 1, 'oversight_episcopal', 'above_church'),
      ('General Secretary', 'Katibu Mkuu', 1, 2, 'administrative', 'above_church'),
      ('National Treasurer', 'Mweka Hazina wa Taifa', 1, 3, 'administrative', 'above_church'),
      ('Bishop', 'Askofu', 2, 10, 'oversight_episcopal', 'above_church'),
      ('Province Secretary', 'Katibu wa Jimbo', 2, 11, 'administrative', 'above_church'),
      ('Senior Pastor', 'Mchungaji Kiongozi', 3, 20, 'pastoral_position', 'local_church'),
      ('Assistant Pastor', 'Mchungaji Msaidizi', 3, 21, 'pastoral_position', 'local_church'),
      ('Elder', 'Mzee wa Kanisa', 3, 22, 'elder', 'local_church'),
      ('Deacon', 'Shemasi', 3, 23, 'deacon', 'local_church'),
      ('Church Secretary', 'Katibu wa Kanisa', 3, 24, 'administrative', 'local_church'))
      as v(t, sw, lvl, so, cat, scope);
  -- One holder at a time (20261128090000 adds is_singular).
  if exists (select 1 from information_schema.columns
              where table_schema = 'public' and table_name = 'leadership_titles' and column_name = 'is_singular') then
    execute $u$update public.leadership_titles set is_singular = true
                where domain_id = '00000000-0000-4000-a000-000000000001'
                  and title in ('Presiding Bishop', 'General Secretary', 'National Treasurer', 'Bishop',
                                'Province Secretary', 'Senior Pastor', 'Church Secretary')$u$;
  end if;

  insert into public.leadership_assignments (unit_id, title_id, user_id, assigned_at, is_current)
  select u, (select id from public.leadership_titles where domain_id = KLPT and title = t), p, current_date - 400, true
    from (values
      (NATIONAL, 'Presiding Bishop', '00000000-0000-4000-e000-000000000201'::uuid),
      (NATIONAL, 'General Secretary', '00000000-0000-4000-e000-000000000202'::uuid),
      (NATIONAL, 'National Treasurer', '00000000-0000-4000-e000-000000000203'::uuid),
      (DAR, 'Bishop', v_elias),
      (DAR, 'Province Secretary', '00000000-0000-4000-e000-000000000204'::uuid),
      (PWANI, 'Bishop', '00000000-0000-4000-e000-000000000205'::uuid),
      (MOROGORO, 'Bishop', '00000000-0000-4000-e000-000000000206'::uuid),
      (BOKO_UNIT, 'Senior Pastor', v_samson),
      (BOKO_UNIT, 'Assistant Pastor', '00000000-0000-4000-e000-000000000207'::uuid),
      (BOKO_UNIT, 'Elder', GRACE),
      (BOKO_UNIT, 'Elder', '00000000-0000-4000-e000-000000000208'::uuid),
      (BOKO_UNIT, 'Deacon', JOSEPH),
      (BOKO_UNIT, 'Deacon', '00000000-0000-4000-e000-000000000209'::uuid),
      (BOKO_UNIT, 'Church Secretary', '00000000-0000-4000-e000-000000000210'::uuid),
      ('00000000-0000-4000-c000-000000001002', 'Senior Pastor', '00000000-0000-4000-e000-000000000219'::uuid),
      ('00000000-0000-4000-c000-000000001003', 'Senior Pastor', '00000000-0000-4000-e000-000000000220'::uuid),
      ('00000000-0000-4000-c000-000000001004', 'Senior Pastor', '00000000-0000-4000-e000-000000000221'::uuid),
      ('00000000-0000-4000-c000-000000001005', 'Senior Pastor', '00000000-0000-4000-e000-000000000222'::uuid))
      as v(u, t, p);

  -- Boko's departments, groups and cells: leaders and some members.
  for r in select * from (values
    ('Worship & Music', 208, array[209, 214, 218]), ('Children Ministry', 216, array[218, 210]),
    ('Ushering', 215, array[213, 212]), ('Media & Tech', 211, array[217]),
    ('Evangelism', 207, array[212, 214, 1]))
    as t(name, leader, members)
  loop
    update public.departments set leader_id = ('00000000-0000-4000-e000-000000000' || r.leader)::uuid
     where unit_id = BOKO_UNIT and name = r.name returning id into v_id;
    insert into public.department_members (department_id, user_id, role)
    values (v_id, ('00000000-0000-4000-e000-000000000' || r.leader)::uuid, 'chairman');
    insert into public.department_members (department_id, user_id, role)
    select v_id, ('00000000-0000-4000-e000-' || lpad(m::text, 12, '0'))::uuid, 'member' from unnest(r.members) m;
  end loop;
  update public.department_members set role = 'secretary'
   where user_id = '00000000-0000-4000-e000-000000000209'
     and department_id = (select id from public.departments where unit_id = BOKO_UNIT and name = 'Worship & Music');

  for r in select * from (values
    ('Women''s Fellowship', 210), ('Men''s Fellowship', 215), ('Youth', 211), ('Choir', 208), ('Intercession', 209))
    as t(name, leader)
  loop
    update public.groups set leader_id = ('00000000-0000-4000-e000-000000000' || r.leader)::uuid
     where unit_id = BOKO_UNIT and name = r.name returning id into v_id;
    insert into public.group_members (group_id, user_id, role)
    values (v_id, ('00000000-0000-4000-e000-000000000' || r.leader)::uuid, 'leader');
  end loop;

  for r in select * from (values
    ('Morning Star', 212, 'Tuesday 18:00', 'Boko, near the market', array[1, 2, 216]),
    ('Cornerstone', 213, 'Wednesday 18:30', 'Bunju B, Swai home', array[208, 215]),
    ('New Life', 214, 'Thursday 18:00', 'Mbweni, Kisanga home', array[211, 210]),
    ('Bethany', 209, 'Friday 17:30', 'Boko Basihaya', array[207, 217, 218]))
    as t(name, leader, schedule, address, members)
  loop
    update public.cells set leader_id = ('00000000-0000-4000-e000-000000000' || r.leader)::uuid,
                            meeting_schedule = r.schedule, meeting_address = r.address
     where church_id = BOKO and name = r.name returning id into v_id;
    insert into public.cell_members (cell_id, user_id, is_leader)
    values (v_id, ('00000000-0000-4000-e000-000000000' || r.leader)::uuid, true);
    insert into public.cell_members (cell_id, user_id, is_leader)
    select v_id, ('00000000-0000-4000-e000-' || lpad(m::text, 12, '0'))::uuid, false from unnest(r.members) m;
    update public.cells set member_count = cardinality(r.members) + 1 where id = v_id;
  end loop;

  -- The Mollel family: Grace, her son Joseph, and Frank and Zawadi.
  insert into public.family_units (church_id, family_name, head_id, description)
  values (BOKO, 'Mollel family', GRACE, 'Boko') returning id into v_family;
  insert into public.family_members (family_id, user_id, full_name, relationship_type, is_head, is_guardian)
  values (v_family, GRACE, 'Grace Anna Mollel', 'head', true, true),
         (v_family, JOSEPH, 'Joseph Mollel', 'child', false, false),
         (v_family, '00000000-0000-4000-e000-000000000217', 'Frank Mollel', 'child', false, false),
         (v_family, '00000000-0000-4000-e000-000000000218', 'Zawadi Mollel', 'child', false, false);

  update public.churches c set member_count = greatest(c.member_count, (
    select count(*) from public.memberships m where m.church_id = c.id and m.status = 'verified'))
   where c.domain_id = KLPT;
end
$sample$;

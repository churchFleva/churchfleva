-- Sample data for trying the app against the LIVE project (chosen by the
-- owner on 2026-11-20). Organisations, churches, member records without
-- logins, and module settings, copied from supabase/seed.sql. No sign-in
-- accounts: people sign up in the app and are given roles separately.
--
-- Every row uses ids starting 00000000-0000-4000-, and the hymn book key is
-- klpt_hymnal. Remove it all with supabase/sample_live_remove.sql, and do so
-- before loading KLPT's real data (the sample KLPT uses the slug 'klpt').
-- One statement (the Supabase query runner takes one), all or nothing.
do $sample$
begin
-- Denominations ---------------------------------------------------------------
insert into public.domains (id, slug, name, short_name, description, allow_guest) values
  ('00000000-0000-4000-a000-000000000001', 'klpt', 'Kanisa la Pentekoste Tanzania', 'KLPT', 'Pentecostal churches across Tanzania', true),
  ('00000000-0000-4000-a000-000000000002', 'tag', 'Tanzania Assemblies of God', 'TAG', 'Assemblies of God churches in Tanzania', true),
  ('00000000-0000-4000-a000-000000000003', 'eagt', 'Evangelistic Assemblies of God', 'EAGT', 'Members only, no guest browsing', false);

-- Levels: national (1) > province/region (2) > local church (3).
insert into public.org_levels (id, domain_id, level_num, label, label_sw, is_local_church_level, is_lowest_level) values
  ('00000000-0000-4000-b000-000000000011', '00000000-0000-4000-a000-000000000001', 1, 'National', 'Taifa', false, false),
  ('00000000-0000-4000-b000-000000000012', '00000000-0000-4000-a000-000000000001', 2, 'Province', 'Jimbo', false, false),
  ('00000000-0000-4000-b000-000000000013', '00000000-0000-4000-a000-000000000001', 3, 'Church', 'Kanisa', true, true),
  ('00000000-0000-4000-b000-000000000021', '00000000-0000-4000-a000-000000000002', 1, 'National', 'Taifa', false, false),
  ('00000000-0000-4000-b000-000000000022', '00000000-0000-4000-a000-000000000002', 2, 'Region', 'Mkoa', false, false),
  ('00000000-0000-4000-b000-000000000023', '00000000-0000-4000-a000-000000000002', 3, 'Local church', 'Kanisa la mtaa', true, true),
  ('00000000-0000-4000-b000-000000000031', '00000000-0000-4000-a000-000000000003', 1, 'National', 'Taifa', false, false),
  ('00000000-0000-4000-b000-000000000032', '00000000-0000-4000-a000-000000000003', 2, 'Zone', 'Kanda', false, false),
  ('00000000-0000-4000-b000-000000000033', '00000000-0000-4000-a000-000000000003', 3, 'Church', 'Kanisa', true, true);

insert into public.domain_church_config (domain_id, use_parent_church, filter_level_num) values
  ('00000000-0000-4000-a000-000000000001', true, 2),
  ('00000000-0000-4000-a000-000000000002', false, 2),
  ('00000000-0000-4000-a000-000000000003', false, 2);

insert into public.church_statuses (domain_id, label, label_sw, parent_required, sort_order) values
  ('00000000-0000-4000-a000-000000000001', 'Parish', 'Parokia', false, 0),
  ('00000000-0000-4000-a000-000000000001', 'Branch', 'Tawi', true, 1);

insert into public.domain_setup_suggestions (domain_id, kind, name, sort_order) values
  ('00000000-0000-4000-a000-000000000001', 'department', 'Worship & Music', 0),
  ('00000000-0000-4000-a000-000000000001', 'department', 'Children Ministry', 1),
  ('00000000-0000-4000-a000-000000000001', 'department', 'Ushering', 2),
  ('00000000-0000-4000-a000-000000000001', 'department', 'Evangelism', 3),
  ('00000000-0000-4000-a000-000000000001', 'department', 'Media & Tech', 4),
  ('00000000-0000-4000-a000-000000000001', 'group', 'Women''s Fellowship', 0),
  ('00000000-0000-4000-a000-000000000001', 'group', 'Men''s Fellowship', 1),
  ('00000000-0000-4000-a000-000000000001', 'group', 'Youth', 2),
  ('00000000-0000-4000-a000-000000000001', 'group', 'Choir', 3);

-- National units, provinces/regions ------------------------------------------
insert into public.org_units (id, domain_id, level_id, parent_unit_id, name) values
  ('00000000-0000-4000-c000-000000000100', '00000000-0000-4000-a000-000000000001', '00000000-0000-4000-b000-000000000011', null, 'KLPT Tanzania'),
  ('00000000-0000-4000-c000-000000000101', '00000000-0000-4000-a000-000000000001', '00000000-0000-4000-b000-000000000012', '00000000-0000-4000-c000-000000000100', 'Dar es Salaam'),
  ('00000000-0000-4000-c000-000000000102', '00000000-0000-4000-a000-000000000001', '00000000-0000-4000-b000-000000000012', '00000000-0000-4000-c000-000000000100', 'Pwani'),
  ('00000000-0000-4000-c000-000000000103', '00000000-0000-4000-a000-000000000001', '00000000-0000-4000-b000-000000000012', '00000000-0000-4000-c000-000000000100', 'Morogoro'),
  ('00000000-0000-4000-c000-000000000104', '00000000-0000-4000-a000-000000000001', '00000000-0000-4000-b000-000000000012', '00000000-0000-4000-c000-000000000100', 'Dodoma'),
  ('00000000-0000-4000-c000-000000000105', '00000000-0000-4000-a000-000000000001', '00000000-0000-4000-b000-000000000012', '00000000-0000-4000-c000-000000000100', 'Arusha'),
  ('00000000-0000-4000-c000-000000000200', '00000000-0000-4000-a000-000000000002', '00000000-0000-4000-b000-000000000021', null, 'TAG Tanzania'),
  ('00000000-0000-4000-c000-000000000201', '00000000-0000-4000-a000-000000000002', '00000000-0000-4000-b000-000000000022', '00000000-0000-4000-c000-000000000200', 'Dar es Salaam'),
  ('00000000-0000-4000-c000-000000000202', '00000000-0000-4000-a000-000000000002', '00000000-0000-4000-b000-000000000022', '00000000-0000-4000-c000-000000000200', 'Mbeya');

-- Local churches (an org unit at the church level, plus its churches row).
insert into public.org_units (id, domain_id, level_id, parent_unit_id, name, code, location, latitude, longitude) values
  ('00000000-0000-4000-c000-000000001001', '00000000-0000-4000-a000-000000000001', '00000000-0000-4000-b000-000000000013', '00000000-0000-4000-c000-000000000101', 'KLPT Bethelehemu Boko', 'KLPT-BOKO', 'Boko Magengeni, near the market', -6.6420, 39.1580),
  ('00000000-0000-4000-c000-000000001002', '00000000-0000-4000-a000-000000000001', '00000000-0000-4000-b000-000000000013', '00000000-0000-4000-c000-000000000101', 'KLPT Kinondoni', 'KLPT-KINO', 'Kinondoni Mkwajuni', -6.7735, 39.2470),
  ('00000000-0000-4000-c000-000000001003', '00000000-0000-4000-a000-000000000001', '00000000-0000-4000-b000-000000000013', '00000000-0000-4000-c000-000000000101', 'KLPT Mbezi Beach', 'KLPT-MBEZ', 'Mbezi Beach, Africana', -6.7208, 39.2210),
  ('00000000-0000-4000-c000-000000001004', '00000000-0000-4000-a000-000000000001', '00000000-0000-4000-b000-000000000013', '00000000-0000-4000-c000-000000000102', 'KLPT Kibaha', 'KLPT-KIBA', 'Kibaha Mjini', -6.7670, 38.9210),
  ('00000000-0000-4000-c000-000000001005', '00000000-0000-4000-a000-000000000001', '00000000-0000-4000-b000-000000000013', '00000000-0000-4000-c000-000000000103', 'KLPT Morogoro Mjini', 'KLPT-MORO', 'Morogoro town centre', -6.8210, 37.6610),
  ('00000000-0000-4000-c000-000000002001', '00000000-0000-4000-a000-000000000002', '00000000-0000-4000-b000-000000000023', '00000000-0000-4000-c000-000000000201', 'TAG Mwenge', 'TAG-MWEN', 'Mwenge', -6.7680, 39.2240);

insert into public.churches (id, unit_id, domain_id, city, address, phone, senior_pastor_name, member_count,
                             service_times, is_verified, about) values
  ('00000000-0000-4000-d000-000000001001', '00000000-0000-4000-c000-000000001001', '00000000-0000-4000-a000-000000000001', 'Boko, Dar es Salaam', 'Boko Magengeni, near the market', '+255712000101', 'Rev. Samson Mollel', 412, '{"Sunday 08:00","Sunday 10:30","Wednesday 18:00"}', true, 'A family church in Boko.'),
  ('00000000-0000-4000-d000-000000001002', '00000000-0000-4000-c000-000000001002', '00000000-0000-4000-a000-000000000001', 'Kinondoni, Dar es Salaam', 'Kinondoni Mkwajuni', null, 'Rev. Daniel Mushi', 230, '{"Sunday 09:00"}', true, null),
  ('00000000-0000-4000-d000-000000001003', '00000000-0000-4000-c000-000000001003', '00000000-0000-4000-a000-000000000001', 'Mbezi Beach, Dar es Salaam', 'Mbezi Beach, Africana', null, 'Rev. Ruth Kimaro', 180, '{"Sunday 09:00"}', true, null),
  ('00000000-0000-4000-d000-000000001004', '00000000-0000-4000-c000-000000001004', '00000000-0000-4000-a000-000000000001', 'Kibaha, Pwani', 'Kibaha Mjini', null, 'Rev. Peter Massawe', 95, '{"Sunday 10:00"}', true, null),
  ('00000000-0000-4000-d000-000000001005', '00000000-0000-4000-c000-000000001005', '00000000-0000-4000-a000-000000000001', 'Morogoro', 'Morogoro town centre', null, 'Rev. John Shirima', 150, '{"Sunday 09:30"}', false, null),
  ('00000000-0000-4000-d000-000000002001', '00000000-0000-4000-c000-000000002001', '00000000-0000-4000-a000-000000000002', 'Mwenge, Dar es Salaam', 'Mwenge', null, 'Rev. Joseph Lema', 300, '{"Sunday 08:30"}', true, null);

update public.churches set pending_verification = true where not is_verified;
update public.churches set church_status_id = (
  select id from public.church_statuses where label = 'Parish') where domain_id = '00000000-0000-4000-a000-000000000001';

insert into public.cells (church_id, name)
select '00000000-0000-4000-d000-000000001001', n from unnest(array['Morning Star', 'Cornerstone', 'New Life', 'Bethany']) n;
insert into public.groups (unit_id, name)
select '00000000-0000-4000-c000-000000001001', n from unnest(array['Women''s Fellowship', 'Men''s Fellowship', 'Youth', 'Choir', 'Intercession']) n;
insert into public.departments (unit_id, name)
select '00000000-0000-4000-c000-000000001001', n from unnest(array['Worship & Music', 'Children Ministry', 'Ushering', 'Media & Tech', 'Evangelism']) n;

-- An independent church with branches (docs/org-structure.md) ---------------
-- Victory Christian Centre: Headquarters > Church > Zone. It calls its cells
-- "Zones" (from its fellowship level) and its Senior Pastor "Bishop".
insert into public.domains (id, slug, name, short_name, kind, description, allow_guest, is_verified) values
  ('00000000-0000-4000-a000-000000000004', 'vcc', 'Victory Christian Centre', 'VCC', 'independent_church',
   'An independent church with branches', true, true);
insert into public.org_levels (id, domain_id, level_num, label, label_sw, is_local_church_level, is_lowest_level) values
  ('00000000-0000-4000-b000-000000000041', '00000000-0000-4000-a000-000000000004', 0, 'Headquarters', 'Makao makuu', false, false),
  ('00000000-0000-4000-b000-000000000042', '00000000-0000-4000-a000-000000000004', 1, 'Church', 'Kanisa', true, false),
  ('00000000-0000-4000-b000-000000000043', '00000000-0000-4000-a000-000000000004', 2, 'Zone', 'Kanda', false, true);
insert into public.domain_church_config (domain_id, use_church_status, use_parent_church) values
  ('00000000-0000-4000-a000-000000000004', true, true);
insert into public.church_statuses (domain_id, label, label_sw, parent_required, sort_order) values
  ('00000000-0000-4000-a000-000000000004', 'Main church', 'Kanisa mama', false, 0),
  ('00000000-0000-4000-a000-000000000004', 'Branch', 'Tawi', true, 1);
insert into public.org_terms (domain_id, term, en_one, en_many, sw_one, sw_many, sw_your) values
  ('00000000-0000-4000-a000-000000000004', 'senior_pastor', 'Bishop', 'Bishops', 'Askofu', 'Maaskofu', 'Askofu wako');
insert into public.org_units (id, domain_id, level_id, parent_unit_id, name, code, location, latitude, longitude) values
  ('00000000-0000-4000-c000-000000000400', '00000000-0000-4000-a000-000000000004', '00000000-0000-4000-b000-000000000041', null, 'Victory Christian Centre', 'VCC-HQ', null, null, null),
  ('00000000-0000-4000-c000-000000004001', '00000000-0000-4000-a000-000000000004', '00000000-0000-4000-b000-000000000042', '00000000-0000-4000-c000-000000000400', 'Victory Christian Centre Mikocheni', 'VCC-MIKO', 'Mikocheni B', -6.7570, 39.2440),
  ('00000000-0000-4000-c000-000000004002', '00000000-0000-4000-a000-000000000004', '00000000-0000-4000-b000-000000000042', '00000000-0000-4000-c000-000000000400', 'Victory Christian Centre Kigamboni', 'VCC-KIGA', 'Kigamboni ferry', -6.8240, 39.3010);
insert into public.churches (id, unit_id, domain_id, city, address, senior_pastor_name, member_count, service_times,
                             is_verified, church_status_id) values
  ('00000000-0000-4000-d000-000000004001', '00000000-0000-4000-c000-000000004001', '00000000-0000-4000-a000-000000000004', 'Mikocheni, Dar es Salaam', 'Mikocheni B', 'Bishop Elias Kweka', 900, '{"Sunday 08:00","Sunday 11:00"}', true,
   (select id from public.church_statuses where domain_id = '00000000-0000-4000-a000-000000000004' and not parent_required)),
  ('00000000-0000-4000-d000-000000004002', '00000000-0000-4000-c000-000000004002', '00000000-0000-4000-a000-000000000004', 'Kigamboni, Dar es Salaam', 'Kigamboni ferry', 'Pastor Anna Mrema', 120, '{"Sunday 09:00"}', true,
   (select id from public.church_statuses where domain_id = '00000000-0000-4000-a000-000000000004' and parent_required));
update public.churches set parent_church_id = '00000000-0000-4000-d000-000000004001'
 where id = '00000000-0000-4000-d000-000000004002';
insert into public.cells (church_id, name)
select '00000000-0000-4000-d000-000000004001', n from unnest(array['Msasani Zone', 'Mikocheni Zone', 'Mwenge Zone']) n;

-- Records with no login (Scenarios 4 to 6) -----------------------------------
-- Grace Anna Mollel: registered by KLPT Boko; check is her date of birth.
-- Joseph Mollel: her son, added by a parent; check is the phone's last 4.
-- Esther Wambura Njau: registered with neither, so "no extra check".
insert into public.users (id, record_source, is_manual_member, public_id, first_name, middle_name, surname, last_name,
                          official_full_name, display_name, gender_id, date_of_birth, phone, church_id,
                          domain_id, church_membership_status) values
  ('00000000-0000-4000-e000-000000000001', 'church', true, 'CF-GRACE1', 'Grace', 'Anna', 'Mollel', 'Mollel',
   'Grace Anna Mollel', 'Grace Anna Mollel', 2, '1990-03-14', '+255754000201',
   '00000000-0000-4000-d000-000000001001', '00000000-0000-4000-a000-000000000001', 'approved'),
  ('00000000-0000-4000-e000-000000000002', 'guardian', true, 'CF-JOSEP2', 'Joseph', null, 'Mollel', 'Mollel',
   'Joseph Mollel', 'Joseph Mollel', 1, null, '+255754000777',
   '00000000-0000-4000-d000-000000001001', '00000000-0000-4000-a000-000000000001', 'approved'),
  ('00000000-0000-4000-e000-000000000003', 'church', true, 'CF-ESTHE3', 'Esther', 'Wambura', 'Njau', 'Njau',
   'Esther Wambura Njau', 'Esther Wambura Njau', 2, null, null,
   '00000000-0000-4000-d000-000000001002', '00000000-0000-4000-a000-000000000001', 'approved');

insert into public.memberships (user_id, church_id, domain_id, status, role_type_id) values
  ('00000000-0000-4000-e000-000000000001', '00000000-0000-4000-d000-000000001001', '00000000-0000-4000-a000-000000000001', 'verified', 9),
  ('00000000-0000-4000-e000-000000000002', '00000000-0000-4000-d000-000000001001', '00000000-0000-4000-a000-000000000001', 'verified', 9),
  ('00000000-0000-4000-e000-000000000003', '00000000-0000-4000-d000-000000001002', '00000000-0000-4000-a000-000000000001', 'verified', 9);

insert into public.guardians (guardian_id, dependant_id) values
  ('00000000-0000-4000-e000-000000000001', '00000000-0000-4000-e000-000000000002');

-- Modules (docs/modules.md) ----------------------------------------------------
-- KLPT keeps the Forum off for all its churches; Victory Christian Centre
-- turns Giving on; KLPT has its own hymn book that others can ask for.
insert into public.feature_settings (feature_key, domain_id, church_id, enabled, policy) values
  ('forum', '00000000-0000-4000-a000-000000000001', null, false, 'always_off'),
  ('giving', '00000000-0000-4000-a000-000000000004', null, true, 'church_decides');
insert into public.features (key, name_en, name_sw, description_en, description_sw, icon, category,
                             default_on, owner_domain_id, is_listed, sort_order) values
  ('klpt_hymnal', 'Hymn book', 'Kitabu cha nyimbo', 'Tenzi za Rohoni with words and tunes',
   'Tenzi za Rohoni pamoja na maneno na sauti', 'music_note', 'special', true,
   '00000000-0000-4000-a000-000000000001', true, 200);

end
$sample$;

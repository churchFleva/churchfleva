-- Sample data for teams (docs/teams.md), for trying the app against the
-- live project before launch. Load after supabase/sample_live.sql and
-- supabase/sample_live_directory.sql, once migration 20261130090000 is on.
--
-- KLPT's ministries, linked to Boko's existing teams; Youth and Women at
-- national level and Youth in Dar es Salaam; and a mix of joining rules to
-- try. Removed with the rest by supabase/sample_live_remove.sql (it all
-- hangs off the sample organisations).
-- One statement (the Supabase query runner takes one), all or nothing.
do $sample$
declare
  KLPT constant uuid := '00000000-0000-4000-a000-000000000001';
  NATIONAL constant uuid := '00000000-0000-4000-c000-000000000100';
  DAR constant uuid := '00000000-0000-4000-c000-000000000101';
  BOKO constant uuid := '00000000-0000-4000-d000-000000001001';
  BOKO_UNIT constant uuid := '00000000-0000-4000-c000-000000001001';
  v_youth uuid;
  v_women uuid;
begin
  if not exists (select 1 from public.departments where unit_id = BOKO_UNIT) then
    raise exception 'Load supabase/sample_live.sql and sample_live_directory.sql first';
  end if;

  insert into public.ministries (domain_id, name, name_sw, kind, description, sort_order) values
    (KLPT, 'Youth', 'Vijana', 'group', 'Young people, 15 to 35', 1),
    (KLPT, 'Women', 'Wanawake', 'group', 'Women''s fellowship', 2),
    (KLPT, 'Men', 'Wanaume', 'group', 'Men''s fellowship', 3),
    (KLPT, 'Worship & Music', 'Sifa na Muziki', 'department', null, 4),
    (KLPT, 'Children', 'Watoto', 'department', 'Sunday school and children''s ministry', 5),
    (KLPT, 'Evangelism', 'Uinjilisti', 'department', null, 6);
  select id into v_youth from public.ministries where domain_id = KLPT and name = 'Youth';
  select id into v_women from public.ministries where domain_id = KLPT and name = 'Women';

  -- Boko's teams join their ministries, with their own joining rules.
  update public.groups g set ministry_id = m.id
    from public.ministries m
   where g.unit_id = BOKO_UNIT and m.domain_id = KLPT
     and m.name = case g.name when 'Youth' then 'Youth' when 'Women''s Fellowship' then 'Women'
                              when 'Men''s Fellowship' then 'Men' end;
  update public.departments d set ministry_id = m.id
    from public.ministries m
   where d.unit_id = BOKO_UNIT and m.domain_id = KLPT
     and m.name = case d.name when 'Worship & Music' then 'Worship & Music' when 'Children Ministry' then 'Children'
                              when 'Evangelism' then 'Evangelism' end;
  update public.groups set allow_self_join = true, join_needs_approval = false, is_open = true,
         meeting_schedule = 'Saturday 16:00', meeting_place = 'Church hall',
         description = 'Young people of Boko, 15 to 35.'
   where unit_id = BOKO_UNIT and name = 'Youth';
  update public.groups set allow_self_join = true, join_needs_approval = true, is_open = true,
         meeting_schedule = 'Thursday 17:00'
   where unit_id = BOKO_UNIT and name = 'Women''s Fellowship';
  update public.groups set allow_self_join = false, is_open = false
   where unit_id = BOKO_UNIT and name in ('Choir', 'Intercession');
  update public.cells set allow_self_join = true, join_needs_approval = false where church_id = BOKO and name = 'Bethany';
  update public.cells set allow_self_join = true, join_needs_approval = true where church_id = BOKO and name <> 'Bethany';

  -- Above the church: national Youth and Women, and Dar es Salaam Youth.
  insert into public.groups (unit_id, name, name_sw, ministry_id, description, is_open, allow_self_join,
                             join_needs_approval, leader_id) values
    (NATIONAL, 'Youth', 'Vijana', v_youth, 'KLPT youth across Tanzania', true, true, true,
     '00000000-0000-4000-e000-000000000202'),
    (NATIONAL, 'Women', 'Wanawake', v_women, 'KLPT women across Tanzania', true, true, true,
     '00000000-0000-4000-e000-000000000202'),
    (DAR, 'Youth', 'Vijana', v_youth, 'Youth of the Dar es Salaam province', true, true, false,
     '00000000-0000-4000-e000-000000000211');
  insert into public.group_members (group_id, user_id, role)
  select g.id, g.leader_id, 'leader' from public.groups g where g.unit_id in (NATIONAL, DAR) and g.leader_id is not null;
  insert into public.group_members (group_id, user_id, role)
  select g.id, u, 'member' from public.groups g,
         unnest(array['00000000-0000-4000-e000-000000000214', '00000000-0000-4000-e000-000000000218']::uuid[]) u
   where g.unit_id = DAR and g.name = 'Youth'
  on conflict do nothing;
end
$sample$;

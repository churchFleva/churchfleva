-- Sample profile details (docs/profile.md) for the people in
-- supabase/sample_live_directory.sql: bios, marriage, work, education,
-- gifts, skills and hobbies, with a few details kept private. Load after
-- sample_live_directory.sql. Removed with the people by
-- supabase/sample_live_remove.sql.
-- One statement (the Supabase query runner takes one), all or nothing.
do $sample$
declare
  r record;
  v_id uuid;
begin
  if not exists (select 1 from public.users where id = '00000000-0000-4000-e000-000000000208') then
    raise exception 'Load supabase/sample_live_directory.sql first';
  end if;

  for r in select * from (values
    -- n, bio, marital, anniversary, status, occupation, employer, level, institution, field, year,
    -- gifts, skills, hobbies
    (1, 'Mother of three, elder at Boko, and a nurse at Mwananyamala hospital.', 'widowed', null::date,
     'employed', 'Nurse', 'Mwananyamala Hospital', 'diploma', 'Muhimbili College of Health', 'Nursing', 2012,
     array['Mercy', 'Healing'], array['First aid', 'Counselling'], array['Gardening']),
    (201, 'Presiding Bishop of KLPT since 2015. Married to Mama Agnes for 34 years.', 'married', date '1990-12-08',
     'employed', 'Presiding Bishop', 'KLPT', 'masters', 'Tumaini University', 'Theology', 2004,
     array['Leadership', 'Teaching', 'Wisdom'], array['Preaching', 'Mentoring'], array['Reading', 'Football']),
    (207, 'Assistant pastor. I love seeing young people grow in faith.', 'married', date '2011-04-23',
     'employed', 'Assistant Pastor', 'KLPT Bethelehemu Boko', 'bachelor', 'Tanzania Assemblies of God College',
     'Divinity', 2009, array['Teaching', 'Encouragement'], array['Youth ministry', 'Guitar'], array['Hiking']),
    (208, 'Worship leader and music teacher. Elder at Boko.', 'married', date '2002-08-17',
     'self', 'Music teacher', 'Swai Music Studio', 'certificate', 'Bagamoyo College of Arts', 'Music', 1998,
     array['Serving', 'Encouragement'], array['Keyboard', 'Choir direction', 'Sound engineering'], array['Composing']),
    (211, 'Media & Tech at Boko. Video, livestream and the church website.', 'single', null,
     'employed', 'Software developer', 'Selcom', 'bachelor', 'University of Dar es Salaam', 'Computer Science', 2019,
     array['Serving', 'Knowledge'], array['Video editing', 'Livestreaming', 'Web design'], array['Photography', 'Basketball']),
    (212, 'Morning Star cell leader. Tailor and small business owner.', 'married', date '2014-06-07',
     'self', 'Tailor', 'Halima Designs', 'secondary', 'Jangwani Secondary School', '', 2008,
     array['Giving', 'Faith'], array['Tailoring'], array['Cooking']),
    (213, 'Cornerstone cell leader.', 'married', date '2010-02-13',
     'employed', 'Accountant', 'CRDB Bank', 'bachelor', 'Institute of Finance Management', 'Accounting', 2008,
     array['Giving'], array['Bookkeeping'], array['Chess']))
    as t(n, bio, marital, anniversary, status, occupation, employer, level, institution, field, year,
         gifts, skills, hobbies)
  loop
    v_id := ('00000000-0000-4000-e000-' || lpad(r.n::text, 12, '0'))::uuid;
    update public.users set bio = r.bio,
           marital_status_id = (select id from public.marital_statuses where code = r.marital),
           marriage_anniversary = r.anniversary
     where id = v_id;
    insert into public.user_employment (user_id, employment_status_id, occupation, employer, is_current)
    values (v_id, (select id from public.employment_statuses where code = r.status), r.occupation, r.employer, true);
    insert into public.user_education (user_id, education_level_id, institution, field_of_study, completed_year, is_current)
    values (v_id, (select id from public.education_levels where code = r.level), r.institution,
            nullif(r.field, ''), r.year, false);
    insert into public.user_spiritual_gifts (user_id, gift_id)
    select v_id, g.id from public.spiritual_gifts g where g.name = any(r.gifts) on conflict do nothing;
    insert into public.user_skills (user_id, skill) select v_id, s from unnest(r.skills) s;
    insert into public.user_hobbies (user_id, hobby) select v_id, h from unnest(r.hobbies) h;
  end loop;

  -- A talent and a custom gift, to show they mix in.
  insert into public.user_talents (user_id, talent) values ('00000000-0000-4000-e000-000000000208', 'Songwriting');
  insert into public.user_custom_gifts (user_id, name) values ('00000000-0000-4000-e000-000000000207', 'Hospitality');

  -- Privacy to try: Peter keeps work and marriage to himself; Baraka shows
  -- his work and skills to everyone; Gideon's profile is open.
  insert into public.user_privacy_settings (user_id, field_id, privacy_level_id)
  select ('00000000-0000-4000-e000-000000000' || n)::uuid,
         (select id from public.privacy_fields where code = f),
         (select id from public.privacy_levels where code = l)
    from (values
      (213, 'employment', 'private'), (213, 'marital_status', 'private'), (213, 'anniversary', 'private'),
      (211, 'employment', 'public'), (211, 'skills_hobbies', 'public'), (211, 'education', 'public'),
      (201, 'employment', 'public'), (201, 'education', 'public'), (201, 'spiritual_gifts', 'public'),
      (201, 'marital_status', 'public'))
      as t(n, f, l)
  on conflict (user_id, field_id) do update set privacy_level_id = excluded.privacy_level_id;
end
$sample$;

-- The full profile (docs/profile.md): everything a person entered on their
-- profile form, each detail behind its own privacy setting, plus their
-- current roles at every level and some counts. Replaces the
-- directory_person wrapper from 20261201 (which added past roles), keeping
-- what it returned.
--
-- Privacy (user_privacy_settings, default 'members'):
--   marital_status → marital status; anniversary → wedding anniversary
--   (day and month); employment → work; education → education;
--   spiritual_gifts → gifts; skills_hobbies → skills, talents and hobbies.
-- A detail the viewer may not see is never sent, and is counted in
-- 'hidden' with the base profile's.

create or replace function public.directory_person(p_person uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_base jsonb := public.fn_directory_person_base(p_person);  -- checks who may see it
  p public.users%rowtype;
  v_church uuid;
  v_hidden int := 0;
  v_extra jsonb := '{}'::jsonb;
  v_months text[] := array['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August',
                           'September', 'October', 'November', 'December'];
begin
  select * into p from public.users where id = p_person;
  v_church := public.fn_person_church(p_person);

  -- Marital status and wedding anniversary.
  if p.marital_status_id is not null then
    if public.fn_may_see(p.id, 'marital_status') then
      v_extra := v_extra || jsonb_build_object('marital_status', (
        select jsonb_build_object('code', code, 'label', label, 'label_sw', label_sw)
          from public.marital_statuses where id = p.marital_status_id));
    else v_hidden := v_hidden + 1; end if;
  end if;
  if p.marriage_anniversary is not null then
    if public.fn_may_see(p.id, 'anniversary') then
      v_extra := v_extra || jsonb_build_object('anniversary',
        to_char(p.marriage_anniversary, 'FMDD') || ' ' || v_months[extract(month from p.marriage_anniversary)]);
    else v_hidden := v_hidden + 1; end if;
  end if;

  -- Work.
  if exists (select 1 from public.user_employment where user_id = p.id) then
    if public.fn_may_see(p.id, 'employment') then
      v_extra := v_extra || jsonb_build_object('work', coalesce((
        select jsonb_agg(jsonb_build_object(
                 'occupation', coalesce(e.occupation, ''), 'employer', coalesce(e.employer, ''),
                 'status', s.label, 'status_sw', s.label_sw, 'current', e.is_current)
                 order by e.is_current desc, e.created_at)
          from public.user_employment e left join public.employment_statuses s on s.id = e.employment_status_id
         where e.user_id = p.id), '[]'::jsonb));
    else v_hidden := v_hidden + 1; end if;
  end if;

  -- Education.
  if exists (select 1 from public.user_education where user_id = p.id) then
    if public.fn_may_see(p.id, 'education') then
      v_extra := v_extra || jsonb_build_object('education', coalesce((
        select jsonb_agg(jsonb_build_object(
                 'level', coalesce(l.label, ''), 'level_sw', coalesce(l.label_sw, ''),
                 'institution', coalesce(e.institution, ''), 'field', coalesce(e.field_of_study, ''),
                 'year', e.completed_year, 'current', e.is_current)
                 order by e.is_current desc, e.completed_year desc nulls last)
          from public.user_education e left join public.education_levels l on l.id = e.education_level_id
         where e.user_id = p.id), '[]'::jsonb));
    else v_hidden := v_hidden + 1; end if;
  end if;

  -- Spiritual gifts.
  if exists (select 1 from public.user_spiritual_gifts where user_id = p.id)
     or exists (select 1 from public.user_custom_gifts where user_id = p.id) then
    if public.fn_may_see(p.id, 'spiritual_gifts') then
      v_extra := v_extra || jsonb_build_object('gifts', coalesce((
        select jsonb_agg(x order by x) from (
          select g.name as x from public.user_spiritual_gifts ug join public.spiritual_gifts g on g.id = ug.gift_id
           where ug.user_id = p.id
          union select name from public.user_custom_gifts where user_id = p.id) q), '[]'::jsonb));
    else v_hidden := v_hidden + 1; end if;
  end if;

  -- Skills, talents and hobbies.
  if exists (select 1 from public.user_skills where user_id = p.id)
     or exists (select 1 from public.user_talents where user_id = p.id)
     or exists (select 1 from public.user_hobbies where user_id = p.id) then
    if public.fn_may_see(p.id, 'skills_hobbies') then
      v_extra := v_extra || jsonb_build_object(
        'skills', coalesce((select jsonb_agg(x order by x) from (
                     select skill as x from public.user_skills where user_id = p.id
                     union select talent from public.user_talents where user_id = p.id) q), '[]'::jsonb),
        'hobbies', coalesce((select jsonb_agg(hobby order by hobby) from public.user_hobbies where user_id = p.id), '[]'::jsonb));
    else v_hidden := v_hidden + 1; end if;
  end if;

  return v_base
    || v_extra
    || jsonb_build_object(
      'hidden', coalesce((v_base ->> 'hidden')::int, 0) + v_hidden,
      'username', coalesce(nullif(p.preferred_username, ''), nullif(p.username, '')),
      'gender', (select code from public.genders where id = p.gender_id),
      'member_since', (select m.joined_at from public.memberships m
                        where m.user_id = p.id and m.church_id = v_church and m.status = 'verified'),
      'verified_member', exists (select 1 from public.memberships m
                                  where m.user_id = p.id and m.church_id = v_church and m.status = 'verified'),
      -- Roles now, at every level: titles, then teams they lead or serve.
      'roles', coalesce((
        select jsonb_agg(r order by (r ->> 'level_num')::int, r ->> 'order', r ->> 'title') from (
          select jsonb_build_object('title', t.title, 'title_sw', coalesce(t.title_sw, t.title),
                                    'where', u.name, 'unit_id', u.id, 'level', l.label,
                                    'level_type', coalesce(l.level_type, ''), 'level_num', l.level_num,
                                    'team_kind', null, 'team_id', null,
                                    'order', lpad(coalesce(t.sort_order, 999)::text, 4, '0')) as r
            from public.leadership_assignments a
            join public.leadership_titles t on t.id = a.title_id
            join public.org_units u on u.id = a.unit_id
            join public.org_levels l on l.id = u.level_id
           where a.user_id = p.id and a.is_current
          union all
          select jsonb_build_object('title', initcap(x.role), 'title_sw', x.role,
                                    'where', coalesce(d.name, g.name, c.name), 'unit_id', ou.id,
                                    'level', 'Team', 'level_type', 'team', 'level_num', 99,
                                    'team_kind', x.kind, 'team_id', x.team_id,
                                    'order', case x.role when 'leader' then '0' when 'vice' then '1'
                                                         when 'secretary' then '2' else '3' end)
            from public.team_officer_terms x
            left join public.departments d on x.kind = 'department' and d.id = x.team_id
            left join public.groups g on x.kind = 'group' and g.id = x.team_id
            left join public.cells c on x.kind = 'cell' and c.id = x.team_id
            left join public.churches ch on ch.id = c.church_id
            left join public.org_units ou on ou.id = coalesce(d.unit_id, g.unit_id, ch.unit_id)
           where x.user_id = p.id and x.ended_at is null) y), '[]'::jsonb),
      'teams_count', (select count(*) from (
          select department_id from public.department_members where user_id = p.id
          union all select group_id from public.group_members where user_id = p.id
          union all select cell_id from public.cell_members where user_id = p.id) q),
      'past_roles', coalesce((
        select jsonb_agg(r order by r ->> 'until' desc) from (
          select jsonb_build_object('title', t.title, 'unit', u.name, 'since', a.assigned_at, 'until', a.ended_at) as r
            from public.leadership_assignments a
            join public.leadership_titles t on t.id = a.title_id
            join public.org_units u on u.id = a.unit_id
           where a.user_id = p_person and not a.is_current
          union all
          select jsonb_build_object('title', initcap(x.role), 'unit', coalesce(d.name, g.name, c.name),
                                    'since', x.started_at, 'until', x.ended_at)
            from public.team_officer_terms x
            left join public.departments d on x.kind = 'department' and d.id = x.team_id
            left join public.groups g on x.kind = 'group' and g.id = x.team_id
            left join public.cells c on x.kind = 'cell' and c.id = x.team_id
           where x.user_id = p_person and x.ended_at is not null
           limit 30) y), '[]'::jsonb));
end;
$$;

revoke execute on function public.directory_person(uuid) from public, anon;
grant execute on function public.directory_person(uuid) to authenticated;

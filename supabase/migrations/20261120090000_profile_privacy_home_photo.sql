-- Profile polish (docs/profiles-and-privacy.md, docs/onboarding.md):
--   * a fifth privacy level, "Senior Pastor only", between Leaders and Only me;
--   * where a member lives, picked on the map like a church's location;
--   * a church photo in church search results (initials when there is none);
--   * more than one phone number or email address per person.

-- Privacy levels, from most open to most closed.
insert into public.privacy_levels (id, code, label) values
  (5, 'senior_pastor', 'Senior Pastor Only')
on conflict do nothing;

-- Where the member lives. home_address keeps the readable line.
alter table public.users
  add column if not exists home_latitude double precision,
  add column if not exists home_longitude double precision,
  add column if not exists home_area text,
  add column if not exists home_region text;

-- Extra phone numbers and emails. The login's own phone and email stay on
-- users (phone, email); these are the others, in the order the person
-- listed them. Written only through save_my_profile.
create table if not exists public.user_contact_methods (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users (id) on delete cascade,
  kind text not null check (kind in ('phone', 'email')),
  value text not null check (btrim(value) <> ''),
  position smallint not null default 0,
  created_at timestamptz not null default now(),
  unique (user_id, kind, value)
);
alter table public.user_contact_methods enable row level security;
revoke all on public.user_contact_methods from anon;
grant select on public.user_contact_methods to authenticated;
drop policy if exists "Read own rows" on public.user_contact_methods;
create policy "Read own rows" on public.user_contact_methods for select to authenticated
  using (user_id = public.current_person_id());

-- Church search results carry the church's photo when it has one.
create or replace function public.fn_church_json(p_church uuid, p_with_options boolean default false)
returns jsonb language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'id', c.id,
    'domain_id', c.domain_id,
    'unit_id', fu.id,
    'unit_name', coalesce(fu.name, ''),
    'name', u.name,
    'code', coalesce(u.code, ''),
    'city', coalesce(c.city, ''),
    'address', coalesce(c.address, u.location, ''),
    'latitude', u.latitude,
    'longitude', u.longitude,
    'country_code', c.country,
    'senior_pastor', coalesce(c.senior_pastor_name, ''),
    'member_count', c.member_count,
    'service_times', to_jsonb(c.service_times),
    'parent_name', pu.name,
    'phone', c.phone,
    'is_verified', c.is_verified,
    'allow_guest', u.allow_guest and d.allow_guest,
    'photo_url', coalesce(nullif(u.cover_image ->> 'url', ''), nullif(u.logo ->> 'url', '')),
    'cells', case when p_with_options then coalesce((
      select jsonb_agg(jsonb_build_object('id', x.id, 'name', x.name) order by x.name)
        from public.cells x where x.church_id = c.id and x.is_active), '[]') end,
    'groups', case when p_with_options then coalesce((
      select jsonb_agg(jsonb_build_object('id', x.id, 'name', x.name) order by x.name)
        from public.groups x where x.unit_id = c.unit_id and x.is_active), '[]') end,
    'departments', case when p_with_options then coalesce((
      select jsonb_agg(jsonb_build_object('id', x.id, 'name', x.name) order by x.name)
        from public.departments x where x.unit_id = c.unit_id and x.is_active), '[]') end
  )
  from public.churches c
  join public.org_units u on u.id = c.unit_id
  join public.domains d on d.id = c.domain_id
  left join public.domain_church_config cfg on cfg.domain_id = c.domain_id
  left join public.org_units fu
    on fu.id = public.fn_unit_at_level(u.parent_unit_id, cfg.filter_level_num)
  left join public.churches pc on pc.id = c.parent_church_id
  left join public.org_units pu on pu.id = pc.unit_id
  where c.id = p_church;
$$;
revoke execute on function public.fn_church_json(uuid, boolean) from public, anon, authenticated;

-- save_my_profile: unchanged except that it also stores the home pin
-- (home_latitude, home_longitude, home_area, home_region and city) and the
-- extra phone numbers and emails (contact_methods).
create or replace function public.save_my_profile(p jsonb)
returns void language plpgsql security definer set search_path = public as $$
declare
  v_person uuid := public.current_person_id();
  v_church uuid;
  v_unit uuid;
  v_verified boolean;
  v_domain uuid;
  v_username text := nullif(lower(btrim(coalesce(p ->> 'preferred_username', ''))), '');
  v_first text := btrim(coalesce(p ->> 'first_name', ''));
  v_middle text := btrim(coalesce(p ->> 'middle_name', ''));
  v_last text := btrim(coalesce(p ->> 'last_name', ''));
  fam jsonb;
  mem jsonb;
  v_family uuid;
  v_member uuid;
  v_parts text[];
  v_rel text;
  x text;
  v_social jsonb := coalesce(p -> 'social_accounts', '{}'::jsonb);
begin
  if v_person is null then
    raise exception 'no_profile' using errcode = '22023';
  end if;
  if v_username is not null and exists (
       select 1 from public.users where lower(preferred_username) = v_username and id <> v_person) then
    raise exception 'username_taken' using errcode = '23505';
  end if;

  select m.church_id, c.unit_id, m.status = 'verified', m.domain_id
    into v_church, v_unit, v_verified, v_domain
    from public.memberships m join public.churches c on c.id = m.church_id
   where m.user_id = v_person and m.status in ('unverified', 'verified')
   order by (m.status = 'verified') desc, m.updated_at desc limit 1;

  update public.users set
    first_name = coalesce(nullif(v_first, ''), first_name),
    middle_name = case when p ? 'middle_name' then nullif(v_middle, '') else middle_name end,
    surname = coalesce(nullif(v_last, ''), surname),
    last_name = coalesce(nullif(v_last, ''), last_name),
    official_full_name = btrim(regexp_replace(concat_ws(' ', coalesce(nullif(v_first, ''), first_name),
                          case when p ? 'middle_name' then nullif(v_middle, '') else middle_name end,
                          coalesce(nullif(v_last, ''), surname)), '\s+', ' ', 'g')),
    preferred_username = coalesce(v_username, preferred_username),
    username = coalesce(v_username, username),
    bio = nullif(btrim(coalesce(p ->> 'bio', '')), ''),
    email = coalesce(email, nullif(btrim(coalesce(p ->> 'email', '')), '')),
    phone = coalesce(phone, nullif(btrim(coalesce(p ->> 'phone_number', '')), '')),
    home_address = nullif(btrim(coalesce(p ->> 'address', '')), ''),
    home_latitude = case when p ? 'home_latitude' then nullif(p ->> 'home_latitude', '')::double precision else home_latitude end,
    home_longitude = case when p ? 'home_longitude' then nullif(p ->> 'home_longitude', '')::double precision else home_longitude end,
    home_area = case when p ? 'home_area' then nullif(btrim(p ->> 'home_area'), '') else home_area end,
    home_region = case when p ? 'home_region' then nullif(btrim(p ->> 'home_region'), '') else home_region end,
    city = case when p ? 'home_city' then nullif(btrim(p ->> 'home_city'), '') else city end,
    date_of_birth = coalesce(nullif(p ->> 'date_of_birth', '')::date, date_of_birth),
    age_group_id = case when coalesce(nullif(p ->> 'date_of_birth', '')::date, date_of_birth) is not null then null
                        else coalesce(public.fn_age_group_id(p ->> 'age_group'), age_group_id) end,
    marriage_anniversary = nullif(p ->> 'marriage_anniversary', '')::date,
    gender_id = coalesce((select id from public.genders where code = p ->> 'gender'), gender_id),
    marital_status_id = (select id from public.marital_statuses where code = p ->> 'marital_status'),
    avatar = case when nullif(p ->> 'profile_image_url', '') is null then avatar
                  else jsonb_build_object('url', p ->> 'profile_image_url') end,
    social_facebook = nullif(btrim(coalesce(v_social ->> 'facebook', '')), ''),
    social_instagram = nullif(btrim(coalesce(v_social ->> 'instagram', '')), ''),
    social_x = nullif(btrim(coalesce(v_social ->> 'twitter', '')), ''),
    social_youtube = nullif(btrim(coalesce(v_social ->> 'youtube', '')), ''),
    social_tiktok = nullif(btrim(coalesce(v_social ->> 'tiktok', '')), ''),
    whatsapp = nullif(btrim(coalesce(v_social ->> 'whatsapp', '')), ''),
    profile_complete = true,
    profile_completed_at = coalesce(profile_completed_at, now()),
    updated_at = now()
  where id = v_person;

  -- Privacy per field.
  insert into public.user_privacy_settings (user_id, field_id, privacy_level_id)
  select v_person, f.id, l.id
    from jsonb_each_text(coalesce(p -> 'visibility_by_field', '{}'::jsonb)) e
    join public.privacy_fields f on f.code = case e.key when 'employment_status' then 'employment' else e.key end
    join public.privacy_levels l on l.code = e.value
  on conflict (user_id, field_id) do update set privacy_level_id = excluded.privacy_level_id;

  -- Extra phone numbers and emails, replaced as a whole when sent.
  if p ? 'contact_methods' then
    delete from public.user_contact_methods where user_id = v_person;
    insert into public.user_contact_methods (user_id, kind, value, position)
    select v_person, e ->> 'kind', btrim(e ->> 'value'), (t.ord - 1)::smallint
      from jsonb_array_elements(p -> 'contact_methods') with ordinality as t(e, ord)
     where e ->> 'kind' in ('phone', 'email')
       and btrim(coalesce(e ->> 'value', '')) <> ''
    on conflict (user_id, kind, value) do nothing;
  end if;

  -- Church: cell, groups and departments of the member's own church.
  if v_church is not null then
    delete from public.cell_members cm using public.cells c
     where cm.cell_id = c.id and c.church_id = v_church and cm.user_id = v_person;
    insert into public.cell_members (cell_id, user_id)
    select c.id, v_person from public.cells c
     where c.church_id = v_church and c.id::text = p ->> 'cell_id'
    on conflict do nothing;

    delete from public.group_members gm using public.groups g
     where gm.group_id = g.id and g.unit_id = v_unit and gm.user_id = v_person;
    insert into public.group_members (group_id, user_id)
    select g.id, v_person from public.groups g
     where g.unit_id = v_unit
       and g.id::text in (select jsonb_array_elements_text(coalesce(p -> 'groups', '[]')))
    on conflict do nothing;

    delete from public.department_members dm using public.departments d
     where dm.department_id = d.id and d.unit_id = v_unit and dm.user_id = v_person;
    insert into public.department_members (department_id, user_id)
    select d.id, v_person from public.departments d
     where d.unit_id = v_unit
       and d.id::text in (select jsonb_array_elements_text(coalesce(p -> 'departments', '[]')))
    on conflict do nothing;
  end if;

  -- Families: each member becomes a person record (Scenario 6).
  if v_church is not null then
    for fam in select * from jsonb_array_elements(coalesce(p -> 'linked_families', '[]')) loop
      v_family := null;
      if nullif(fam ->> 'family_id', '') is not null then
        select id into v_family from public.family_units
         where id::text = fam ->> 'family_id' and church_id = v_church;
      end if;
      if v_family is null then
        select f.id into v_family from public.family_units f
          join public.family_members fm on fm.family_id = f.id and fm.user_id = v_person
         where f.church_id = v_church
           and public.fn_norm_name(f.family_name) = public.fn_norm_name(fam ->> 'family_name')
         limit 1;
      end if;
      if v_family is null then
        continue when btrim(coalesce(fam ->> 'family_name', '')) = '';
        insert into public.family_units (church_id, family_name, description, head_id)
        values (v_church, btrim(fam ->> 'family_name'), nullif(btrim(coalesce(fam ->> 'family_description', '')), ''),
                case when (fam ->> 'is_head')::boolean then v_person end)
        returning id into v_family;
      elsif (fam ->> 'is_head')::boolean then
        update public.family_units set head_id = v_person where id = v_family;
      end if;

      v_rel := case when (fam ->> 'is_head')::boolean then 'head'
                    else coalesce(nullif(fam ->> 'relationship', ''), 'other') end;
      if v_rel not in ('head', 'spouse', 'child', 'parent', 'other', 'father', 'mother', 'son', 'daughter',
                       'husband', 'wife', 'brother', 'sister', 'guardian', 'grandparent', 'grandchild') then
        v_rel := 'other';
      end if;
      insert into public.family_members (family_id, user_id, full_name, relationship_type, is_head)
      values (v_family, v_person, (select official_full_name from public.users where id = v_person),
              v_rel, coalesce((fam ->> 'is_head')::boolean, false))
      on conflict (family_id, user_id) do update
        set relationship_type = excluded.relationship_type, is_head = excluded.is_head;

      for mem in select * from jsonb_array_elements(coalesce(fam -> 'members', '[]')) loop
        continue when btrim(coalesce(mem ->> 'full_name', '')) = '';
        v_rel := coalesce(nullif(mem ->> 'relationship', ''), 'other');
        if v_rel not in ('spouse', 'child', 'parent', 'other', 'father', 'mother', 'son', 'daughter',
                         'husband', 'wife', 'brother', 'sister', 'guardian', 'grandparent', 'grandchild') then
          v_rel := 'other';
        end if;

        -- Reuse the same person when the profile is saved again.
        select fm.user_id into v_member from public.family_members fm
          join public.users u on u.id = fm.user_id
         where fm.family_id = v_family
           and public.fn_norm_name(u.official_full_name) = public.fn_norm_name(mem ->> 'full_name')
         limit 1;

        if v_member is null then
          v_parts := regexp_split_to_array(btrim(mem ->> 'full_name'), '\s+');
          insert into public.users (record_source, created_by, public_id, first_name, middle_name, surname,
                                    last_name, official_full_name, display_name, phone, is_manual_member,
                                    domain_id, church_id, church_membership_status)
          values ('guardian', v_person, public.fn_new_public_id(), v_parts[1],
                  case when array_length(v_parts, 1) > 2
                       then array_to_string(v_parts[2:array_length(v_parts, 1) - 1], ' ') end,
                  case when array_length(v_parts, 1) > 1 then v_parts[array_length(v_parts, 1)] end,
                  case when array_length(v_parts, 1) > 1 then v_parts[array_length(v_parts, 1)] end,
                  btrim(regexp_replace(mem ->> 'full_name', '\s+', ' ', 'g')),
                  btrim(regexp_replace(mem ->> 'full_name', '\s+', ' ', 'g')),
                  nullif(btrim(coalesce(mem ->> 'contact', '')), ''), true, v_domain, v_church,
                  case when v_verified then 'approved' else 'pending' end)
          returning id into v_member;

          insert into public.memberships (user_id, church_id, domain_id, status, role_type_id)
          values (v_member, v_church, v_domain, case when v_verified then 'verified' else 'unverified' end,
                  (select id from public.role_types where code = 'member'))
          on conflict (user_id, church_id) do nothing;
        end if;

        insert into public.family_members (family_id, user_id, full_name, relationship_type)
        values (v_family, v_member, btrim(mem ->> 'full_name'), v_rel)
        on conflict (family_id, user_id) do update set relationship_type = excluded.relationship_type;

        if v_rel in ('son', 'daughter', 'child', 'grandchild') then
          insert into public.guardians (guardian_id, dependant_id) values (v_person, v_member)
          on conflict do nothing;
          update public.family_members set is_guardian = true
           where family_id = v_family and user_id = v_person;
        end if;
        v_member := null;
      end loop;
    end loop;
  end if;

  -- Gifts, skills, talents, hobbies.
  delete from public.user_spiritual_gifts where user_id = v_person;
  delete from public.user_custom_gifts where user_id = v_person;
  for x in select btrim(e) from jsonb_array_elements_text(coalesce(p -> 'spiritual_gifts', '[]')) e loop
    continue when x = '';
    if exists (select 1 from public.spiritual_gifts where lower(name) = lower(x)) then
      insert into public.user_spiritual_gifts (user_id, gift_id)
      select v_person, id from public.spiritual_gifts where lower(name) = lower(x)
      on conflict do nothing;
    else
      insert into public.user_custom_gifts (user_id, name) values (v_person, x);
    end if;
  end loop;

  delete from public.user_skills where user_id = v_person;
  insert into public.user_skills (user_id, skill)
  select distinct v_person, btrim(e) from jsonb_array_elements_text(coalesce(p -> 'skills', '[]')) e where btrim(e) <> '';
  delete from public.user_talents where user_id = v_person;
  insert into public.user_talents (user_id, talent)
  select distinct v_person, btrim(e) from jsonb_array_elements_text(coalesce(p -> 'talents', '[]')) e where btrim(e) <> '';
  delete from public.user_hobbies where user_id = v_person;
  insert into public.user_hobbies (user_id, hobby)
  select distinct v_person, btrim(e) from jsonb_array_elements_text(coalesce(p -> 'hobbies', '[]')) e where btrim(e) <> '';

  -- Education and work.
  delete from public.user_education where user_id = v_person;
  insert into public.user_education (user_id, education_level_id, institution, field_of_study, completed_year, is_current)
  select v_person, l.id, nullif(btrim(coalesce(e ->> 'institution', '')), ''),
         nullif(btrim(coalesce(e ->> 'field_of_study', '')), ''),
         case when coalesce(e ->> 'completion_year', '') ~ '^\d{4}$' then (e ->> 'completion_year')::smallint end,
         coalesce((e ->> 'in_progress')::boolean, false)
    from jsonb_array_elements(coalesce(p -> 'education_records', '[]')) e
    left join public.education_levels l on l.code = e ->> 'level';

  delete from public.user_employment where user_id = v_person;
  insert into public.user_employment (user_id, employment_status_id, occupation, employer, is_current)
  select v_person,
         (select id from public.employment_statuses
           where code = case p ->> 'employment_status' when 'self-employed' then 'self' else p ->> 'employment_status' end),
         nullif(btrim(coalesce(j ->> 'title', '')), ''), nullif(btrim(coalesce(j ->> 'employer', '')), ''),
         coalesce((j ->> 'is_primary')::boolean, false)
    from jsonb_array_elements(coalesce(p -> 'jobs', '[]')) j;
  if jsonb_array_length(coalesce(p -> 'jobs', '[]')) = 0 and nullif(p ->> 'employment_status', '') is not null then
    insert into public.user_employment (user_id, employment_status_id, is_current)
    select v_person, id, true from public.employment_statuses
     where code = case p ->> 'employment_status' when 'self-employed' then 'self' else p ->> 'employment_status' end;
  end if;
end;
$$;

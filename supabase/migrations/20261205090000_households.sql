-- Families as households (docs/households.md): a church's register of
-- households, each with its people, including relatives who aren't members
-- of the church. Every person in a family is a person record (the
-- onboarding rule); a relative who isn't a member gets a record without a
-- membership.
--
-- The church's admins manage households. People in a household can see
-- their own.

alter table public.family_units
  add column if not exists area text,
  add column if not exists phone text,
  add column if not exists updated_at timestamptz not null default now();

-- Guardians follow the family: its head and spouse are the guardians of
-- its children (which lets them answer a child's "Is this you?" claim).
create or replace function public.fn_family_guardians(p_family uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  delete from public.guardians g
   where exists (select 1 from public.family_members a where a.family_id = p_family and a.user_id = g.guardian_id)
     and exists (select 1 from public.family_members b where b.family_id = p_family and b.user_id = g.dependant_id)
     and not exists (
       select 1 from public.family_members a join public.family_members b on b.family_id = a.family_id
        where a.family_id = p_family and a.user_id = g.guardian_id and b.user_id = g.dependant_id
          and a.relationship_type in ('head', 'spouse', 'husband', 'wife', 'guardian')
          and b.relationship_type in ('child', 'son', 'daughter', 'grandchild'));
  insert into public.guardians (guardian_id, dependant_id)
  select a.user_id, b.user_id
    from public.family_members a join public.family_members b on b.family_id = a.family_id
   where a.family_id = p_family and a.user_id <> b.user_id
     and a.relationship_type in ('head', 'spouse', 'husband', 'wife', 'guardian')
     and b.relationship_type in ('child', 'son', 'daughter', 'grandchild')
  on conflict do nothing;
end;
$$;

-- ─── Reading ────────────────────────────────────────────────────────────────

-- A church's households (its admins), matching a search on the family's
-- name or anyone in it.
create or replace function public.church_households(p_church uuid, p_search text default null)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_q text := nullif(btrim(coalesce(p_search, '')), '');
begin
  if not public.fn_is_church_admin(p_church) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object(
             'id', f.id, 'name', f.family_name, 'area', coalesce(f.area, ''),
             'head', public.fn_person_name(f.head_id),
             'people', (select count(*) from public.family_members m where m.family_id = f.id))
           order by f.family_name)
      from public.family_units f
     where f.church_id = p_church
       and (v_q is null or f.family_name ilike '%' || v_q || '%'
            or exists (select 1 from public.family_members m where m.family_id = f.id
                         and coalesce(public.fn_person_name(m.user_id), m.full_name) ilike '%' || v_q || '%'))), '[]'::jsonb);
end;
$$;

-- One household: its details and people. The church's admins, or someone
-- in it.
create or replace function public.household(p_family uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  f public.family_units%rowtype;
  v_manage boolean;
  v_me uuid := public.current_person_id();
begin
  select * into f from public.family_units where id = p_family;
  if not found then
    raise exception 'not_found' using errcode = '22023';
  end if;
  v_manage := public.fn_is_church_admin(f.church_id);
  if not (v_manage or exists (select 1 from public.family_members where family_id = p_family and user_id = v_me)) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  return jsonb_build_object(
    'id', f.id, 'name', f.family_name, 'description', coalesce(f.description, ''),
    'area', coalesce(f.area, ''), 'phone', coalesce(f.phone, ''), 'church_id', f.church_id,
    'can_manage', v_manage,
    'people', coalesce((
      select jsonb_agg(jsonb_build_object(
               'entry_id', m.id, 'person_id', m.user_id,
               'name', coalesce(public.fn_person_name(m.user_id), m.full_name),
               'relationship', m.relationship_type, 'is_head', m.is_head or f.head_id = m.user_id,
               'is_member', exists (select 1 from public.memberships ms where ms.user_id = m.user_id
                                      and ms.church_id = f.church_id and ms.status = 'verified'),
               'has_login', p.auth_user_id is not null,
               'is_me', m.user_id = v_me,
               -- Managers reach relatives who aren't members by phone.
               'phone', case when v_manage then coalesce(p.phone, '') else '' end)
             order by (m.is_head or f.head_id = m.user_id) desc,
                      array_position(array['head', 'spouse', 'husband', 'wife', 'father', 'mother', 'parent',
                                           'guardian', 'son', 'daughter', 'child', 'grandchild', 'grandparent',
                                           'brother', 'sister', 'other'], m.relationship_type),
                      coalesce(public.fn_person_name(m.user_id), m.full_name))
        from public.family_members m left join public.users p on p.id = m.user_id
       where m.family_id = p_family), '[]'::jsonb));
end;
$$;

-- ─── Managing (the church's admins) ─────────────────────────────────────────

-- Creates (no p.id) or edits a household. p: id, name, description, area,
-- phone.
create or replace function public.save_household(p_church uuid, p jsonb)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  v_id uuid := nullif(p ->> 'id', '')::uuid;
  v_name text := btrim(coalesce(p ->> 'name', ''));
begin
  if not public.fn_is_church_admin(p_church) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if v_name = '' then
    raise exception 'name_required' using errcode = '22023';
  end if;
  if v_id is null then
    insert into public.family_units (church_id, family_name, description, area, phone)
    values (p_church, v_name, nullif(btrim(coalesce(p ->> 'description', '')), ''),
            nullif(btrim(coalesce(p ->> 'area', '')), ''), nullif(btrim(coalesce(p ->> 'phone', '')), ''))
    returning id into v_id;
  else
    update public.family_units
       set family_name = v_name, description = nullif(btrim(coalesce(p ->> 'description', '')), ''),
           area = nullif(btrim(coalesce(p ->> 'area', '')), ''), phone = nullif(btrim(coalesce(p ->> 'phone', '')), ''),
           updated_at = now()
     where id = v_id and church_id = p_church;
    if not found then
      raise exception 'not_found' using errcode = '22023';
    end if;
  end if;
  perform public.fn_audit('household_saved', 'family_units', v_id, jsonb_build_object('name', v_name));
  return v_id;
end;
$$;

-- Adds a relative who isn't a member of the church (a record without a
-- membership). p: name, relationship, phone. Returns their person id.
create or replace function public.add_household_relative(p_family uuid, p jsonb)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  f public.family_units%rowtype;
  v_name text := btrim(regexp_replace(coalesce(p ->> 'name', ''), '\s+', ' ', 'g'));
  v_rel text := coalesce(nullif(p ->> 'relationship', ''), 'other');
  v_parts text[];
  v_id uuid;
begin
  select * into f from public.family_units where id = p_family;
  if not found then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if not public.fn_is_church_admin(f.church_id) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if v_name = '' then
    raise exception 'name_required' using errcode = '22023';
  end if;
  if v_rel not in ('spouse', 'child', 'parent', 'other', 'father', 'mother', 'son', 'daughter', 'husband', 'wife',
                   'brother', 'sister', 'guardian', 'grandparent', 'grandchild') then
    raise exception 'relationship_required' using errcode = '22023';
  end if;
  v_parts := regexp_split_to_array(v_name, ' ');
  insert into public.users (record_source, created_by, first_name, middle_name, surname, last_name,
                            official_full_name, display_name, phone, domain_id, church_membership_status)
  values ('church', public.current_person_id(), v_parts[1],
          case when array_length(v_parts, 1) > 2 then array_to_string(v_parts[2:array_length(v_parts, 1) - 1], ' ') end,
          case when array_length(v_parts, 1) > 1 then v_parts[array_length(v_parts, 1)] end,
          case when array_length(v_parts, 1) > 1 then v_parts[array_length(v_parts, 1)] end,
          v_name, v_name, nullif(btrim(coalesce(p ->> 'phone', '')), ''),
          (select domain_id from public.churches where id = f.church_id), 'not_connected')
  returning id into v_id;
  insert into public.family_members (family_id, user_id, full_name, relationship_type)
  values (p_family, v_id, v_name, v_rel);
  perform public.fn_family_guardians(p_family);
  perform public.fn_audit('household_relative_added', 'family_units', p_family,
                          jsonb_build_object('person', v_id, 'relationship', v_rel));
  return v_id;
end;
$$;

-- Changes how someone is related to the household; 'head' makes them its
-- head (one per household).
create or replace function public.set_household_relationship(p_entry uuid, p_relationship text)
returns void language plpgsql security definer set search_path = public as $$
declare
  m public.family_members%rowtype;
  v_church uuid;
begin
  select * into m from public.family_members where id = p_entry;
  if not found then
    raise exception 'not_found' using errcode = '22023';
  end if;
  v_church := (select church_id from public.family_units where id = m.family_id);
  if not public.fn_is_church_admin(v_church) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if p_relationship not in ('head', 'spouse', 'child', 'parent', 'other', 'father', 'mother', 'son', 'daughter',
                            'husband', 'wife', 'brother', 'sister', 'guardian', 'grandparent', 'grandchild') then
    raise exception 'relationship_required' using errcode = '22023';
  end if;
  if p_relationship = 'head' then
    update public.family_members
       set is_head = false, relationship_type = case when relationship_type = 'head' then 'other' else relationship_type end
     where family_id = m.family_id and id <> m.id;
    update public.family_units set head_id = m.user_id, updated_at = now() where id = m.family_id;
  elsif m.is_head or m.relationship_type = 'head' then
    update public.family_units set head_id = null, updated_at = now() where id = m.family_id and head_id = m.user_id;
  end if;
  update public.family_members
     set relationship_type = p_relationship, is_head = p_relationship = 'head',
         is_guardian = p_relationship in ('head', 'spouse', 'husband', 'wife', 'guardian')
   where id = m.id;
  perform public.fn_family_guardians(m.family_id);
  perform public.fn_audit('household_relationship_set', 'family_units', m.family_id,
                          jsonb_build_object('person', m.user_id, 'relationship', p_relationship));
end;
$$;

-- Takes someone out of a household. Their record stays.
create or replace function public.remove_household_entry(p_entry uuid)
returns void language plpgsql security definer set search_path = public as $$
declare
  m public.family_members%rowtype;
begin
  select * into m from public.family_members where id = p_entry;
  if not found then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if not public.fn_is_church_admin((select church_id from public.family_units where id = m.family_id)) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  delete from public.guardians g
   where (g.guardian_id = m.user_id and exists (select 1 from public.family_members b where b.family_id = m.family_id
                                                  and b.user_id = g.dependant_id))
      or (g.dependant_id = m.user_id and exists (select 1 from public.family_members a where a.family_id = m.family_id
                                                   and a.user_id = g.guardian_id));
  delete from public.family_members where id = m.id;
  update public.family_units set head_id = null, updated_at = now() where id = m.family_id and head_id = m.user_id;
  perform public.fn_audit('household_entry_removed', 'family_units', m.family_id, jsonb_build_object('person', m.user_id));
end;
$$;

-- Closes a household: everyone leaves it; their records stay.
create or replace function public.close_household(p_family uuid)
returns void language plpgsql security definer set search_path = public as $$
declare
  v_church uuid := (select church_id from public.family_units where id = p_family);
begin
  if v_church is null then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if not public.fn_is_church_admin(v_church) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  delete from public.guardians g
   where exists (select 1 from public.family_members a where a.family_id = p_family and a.user_id = g.guardian_id)
     and exists (select 1 from public.family_members b where b.family_id = p_family and b.user_id = g.dependant_id);
  perform public.fn_audit('household_closed', 'family_units', p_family,
                          jsonb_build_object('name', (select family_name from public.family_units where id = p_family)));
  delete from public.family_units where id = p_family;  -- its members' rows go with it
end;
$$;

-- Adds a member of the church to a household (out of any other household at
-- the church), with any relationship.
create or replace function public.add_household_member(p_family uuid, p_person uuid, p_relationship text)
returns void language plpgsql security definer set search_path = public as $$
declare
  v_base text := case when p_relationship in ('head', 'spouse', 'child', 'parent') then p_relationship else 'other' end;
begin
  perform public.set_family_member(p_family, p_person, v_base);  -- checks the admin and the membership
  if p_relationship is distinct from v_base then
    perform public.set_household_relationship(
      (select id from public.family_members where family_id = p_family and user_id = p_person), p_relationship);
  else
    perform public.fn_family_guardians(p_family);
  end if;
  update public.family_units set updated_at = now() where id = p_family;
end;
$$;

revoke execute on function public.fn_family_guardians(uuid) from public, anon, authenticated;
revoke execute on function public.church_households(uuid, text), public.household(uuid), public.save_household(uuid, jsonb),
  public.add_household_relative(uuid, jsonb), public.set_household_relationship(uuid, text),
  public.remove_household_entry(uuid), public.close_household(uuid), public.add_household_member(uuid, uuid, text)
  from public, anon;
grant execute on function public.church_households(uuid, text), public.household(uuid), public.save_household(uuid, jsonb),
  public.add_household_relative(uuid, jsonb), public.set_household_relationship(uuid, text),
  public.remove_household_entry(uuid), public.close_household(uuid), public.add_household_member(uuid, uuid, text)
  to authenticated;

-- A church's people, on mobile (docs/modules.md, "Admin tools"): who is
-- waiting to join, who says an existing record is them ("Is this you?"),
-- and the members, with who is an admin. Approving and declining use the
-- existing decide_membership and decide_link.
--
-- A church's admins make members admins and remove them, but can't remove
-- the last one, so the church always has someone to approve its people. Its
-- organisation's admins can, for example to replace an admin who left.

-- Everything the People screen shows. For the church's admins and its
-- organisation's admins (fn_is_church_admin).
create or replace function public.church_people(p_church uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_me uuid := public.current_person_id();
begin
  if not public.fn_is_church_admin(p_church) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  return jsonb_build_object(
    -- Waiting to join. Dependants are decided with the person who added
    -- them, so they are listed under that person.
    'joining', coalesce((
      select jsonb_agg(jsonb_build_object(
               'membership_id', m.id,
               'person_id', p.id,
               'name', coalesce(nullif(btrim(p.official_full_name), ''),
                                btrim(concat_ws(' ', p.first_name, p.surname))),
               'contact', coalesce(nullif(p.phone, ''), nullif(au.phone, ''),
                                   nullif(p.email, ''), nullif(au.email, ''), ''),
               'dependants', coalesce((
                 select jsonb_agg(btrim(concat_ws(' ', d.first_name, d.surname)) order by d.first_name)
                   from public.guardians g
                   join public.users d on d.id = g.dependant_id
                   join public.memberships dm on dm.user_id = d.id and dm.church_id = m.church_id
                                             and dm.status = 'unverified'
                  where g.guardian_id = p.id), '[]'::jsonb),
               'requested_at', m.updated_at) order by m.updated_at)
        from public.memberships m
        join public.users p on p.id = m.user_id
        left join auth.users au on au.id = p.auth_user_id
       where m.church_id = p_church and m.status in ('pending', 'unverified') and not m.is_admin
         and not exists (select 1 from public.guardians g
                           join public.memberships gm on gm.user_id = g.guardian_id
                                                     and gm.church_id = m.church_id
                                                     and gm.status in ('pending', 'unverified', 'verified')
                          where g.dependant_id = m.user_id)), '[]'::jsonb),
    -- "Is this you?": someone signed in says a record the church keeps is
    -- them. What they typed, and what matched.
    'claims', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', r.id,
               'record_name', coalesce(nullif(btrim(rec.official_full_name), ''),
                                       btrim(concat_ws(' ', rec.first_name, rec.surname))),
               'claimant_name', btrim(concat_ws(' ', r.claimant_profile ->> 'first_name',
                                                nullif(r.claimant_profile ->> 'middle_name', ''),
                                                r.claimant_profile ->> 'surname')),
               'claimant_contact', coalesce(nullif(au.phone, ''), nullif(au.email, ''), ''),
               'check_used', r.check_used,
               'gender_matches', (r.matched ->> 'gender')::boolean,
               'verified_phone', coalesce((r.matched ->> 'verified_phone')::boolean, false),
               'requested_at', r.created_at) order by r.created_at)
        from public.account_link_requests r
        join public.users rec on rec.id = r.record_id
        left join auth.users au on au.id = r.auth_user_id
       where r.church_id = p_church and r.status = 'pending'), '[]'::jsonb),
    'members', coalesce((
      select jsonb_agg(x order by (x ->> 'is_admin')::boolean desc, x ->> 'name')
        from (
          select jsonb_build_object(
                   'person_id', p.id,
                   'name', coalesce(nullif(btrim(p.official_full_name), ''),
                                    btrim(concat_ws(' ', p.first_name, p.surname))),
                   'contact', coalesce(nullif(p.phone, ''), nullif(au.phone, ''),
                                       nullif(p.email, ''), nullif(au.email, ''), ''),
                   'is_admin', m.is_admin,
                   'is_me', p.id = v_me,
                   'has_login', p.auth_user_id is not null) as x
            from public.memberships m
            join public.users p on p.id = m.user_id
            left join auth.users au on au.id = p.auth_user_id
           where m.church_id = p_church and m.status = 'verified') y), '[]'::jsonb),
    -- The organisation's admins may remove a church's last admin.
    'can_remove_last', public.fn_is_domain_admin(
                         (select domain_id from public.churches where id = p_church)));
end;
$$;

-- Makes a member an admin of their church, or stops them being one. They
-- stay a member either way.
create or replace function public.set_church_admin(p_church uuid, p_person uuid, p_admin boolean)
returns void language plpgsql security definer set search_path = public as $$
declare
  m public.memberships%rowtype;
  v_admins int;
begin
  if not public.fn_is_church_admin(p_church) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  -- One change at a time per church, so two admins can't remove each other
  -- at once and leave it with none.
  perform 1 from public.churches where id = p_church for update;

  select * into m from public.memberships
   where church_id = p_church and user_id = p_person and status = 'verified';
  if not found then
    raise exception 'not_member' using errcode = '22023';
  end if;

  if p_admin then
    if m.is_admin then
      raise exception 'already_admin' using errcode = '22023';
    end if;
    if not exists (select 1 from public.users where id = p_person and auth_user_id is not null) then
      -- A record nobody signs in with can't manage anything.
      raise exception 'no_login' using errcode = '22023';
    end if;
  else
    if not m.is_admin then
      raise exception 'not_admin' using errcode = '22023';
    end if;
    select count(*) into v_admins from public.memberships
     where church_id = p_church and is_admin and status = 'verified';
    if v_admins <= 1
       and not public.fn_is_domain_admin((select domain_id from public.churches where id = p_church)) then
      raise exception 'last_admin' using errcode = '22023';
    end if;
  end if;

  update public.memberships
     set is_admin = p_admin,
         role_type_id = (select id from public.role_types
                          where code = case when p_admin then 'church_admin' else 'member' end),
         updated_at = now()
   where id = m.id;

  perform public.fn_audit(case when p_admin then 'church_admin_added' else 'church_admin_removed' end,
                          'memberships', m.id, jsonb_build_object('person', p_person));
end;
$$;

revoke execute on function public.church_people(uuid),
  public.set_church_admin(uuid, uuid, boolean) from public, anon;
grant execute on function public.church_people(uuid),
  public.set_church_admin(uuid, uuid, boolean) to authenticated;

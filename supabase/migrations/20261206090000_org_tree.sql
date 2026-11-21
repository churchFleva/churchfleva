-- The tree itself (docs/org-structure.md, "Managing the tree"): an
-- organisation's levels and units. Its admins rename levels; they and the
-- admins of a unit (a province's bishop, say) add units below it, rename
-- them, move them, and close them when empty. A church is a unit at the
-- church level: it moves the same way, between units at the level above.
-- Churches themselves are still added through the church request flow.

-- The level directly above / below a level, in the same organisation.
create or replace function public.fn_level_above(p_level uuid)
returns uuid language sql stable security definer set search_path = public as $$
  select a.id from public.org_levels l join public.org_levels a on a.domain_id = l.domain_id
   where l.id = p_level and a.level_num < l.level_num
   order by a.level_num desc limit 1;
$$;

create or replace function public.fn_level_below(p_level uuid)
returns uuid language sql stable security definer set search_path = public as $$
  select b.id from public.org_levels l join public.org_levels b on b.domain_id = l.domain_id
   where l.id = p_level and b.level_num > l.level_num
   order by b.level_num limit 1;
$$;

-- ─── Reading ────────────────────────────────────────────────────────────────

-- One step of the tree for those who manage it: the organisation's levels,
-- the unit (none: the top, for the organisation's admins), the path to it,
-- and the units directly below it, closed ones included.
create or replace function public.org_structure(p_domain uuid, p_unit uuid default null)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  u public.org_units%rowtype;
  v_child_level uuid;
begin
  if p_unit is null then
    if not public.fn_is_domain_admin(p_domain) then
      raise exception 'not_allowed' using errcode = '42501';
    end if;
    v_child_level := (select id from public.org_levels where domain_id = p_domain order by level_num limit 1);
  else
    select * into u from public.org_units where id = p_unit and domain_id = p_domain;
    if not found then
      raise exception 'not_found' using errcode = '22023';
    end if;
    if not coalesce(public.fn_is_unit_admin(p_unit), false) then
      raise exception 'not_allowed' using errcode = '42501';
    end if;
    v_child_level := public.fn_level_below(u.level_id);
  end if;

  return jsonb_build_object(
    'domain_id', p_domain,
    'can_rename_levels', public.fn_is_domain_admin(p_domain),
    'levels', coalesce((
      select jsonb_agg(jsonb_build_object('id', l.id, 'num', l.level_num, 'label', l.label,
                                          'label_sw', coalesce(l.label_sw, ''),
                                          'is_church_level', l.is_local_church_level,
                                          'units', (select count(*) from public.org_units x
                                                     where x.level_id = l.id and x.is_active))
                       order by l.level_num)
        from public.org_levels l where l.domain_id = p_domain), '[]'::jsonb),
    'unit', case when p_unit is null then null else jsonb_build_object(
      'id', u.id, 'name', u.name, 'name_sw', coalesce(u.name_sw, ''), 'code', coalesce(u.code, ''),
      'location', coalesce(u.location, ''), 'is_active', u.is_active, 'parent_id', u.parent_unit_id,
      'level', (select label from public.org_levels where id = u.level_id),
      'church_id', (select id from public.churches where unit_id = u.id),
      -- Moving it is decided above it.
      'can_move', u.parent_unit_id is not null and coalesce(public.fn_is_unit_admin(u.parent_unit_id), false)) end,
    'path', case when p_unit is null then '[]'::jsonb else coalesce((
      with recursive up as (
        select x.id, x.name, x.parent_unit_id, 0 as depth from public.org_units x where x.id = u.parent_unit_id
        union all
        select x.id, x.name, x.parent_unit_id, up.depth + 1
          from up join public.org_units x on x.id = up.parent_unit_id where up.depth < 12)
      select jsonb_agg(jsonb_build_object('id', id, 'name', name,
                                          'can_open', coalesce(public.fn_is_unit_admin(id), false))
                       order by depth desc) from up), '[]'::jsonb) end,
    'child_level', (select jsonb_build_object('id', l.id, 'label', l.label, 'label_sw', coalesce(l.label_sw, ''),
                                              'is_church_level', l.is_local_church_level)
                      from public.org_levels l where l.id = v_child_level),
    'children', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', c.id, 'name', c.name, 'is_active', c.is_active, 'location', coalesce(c.location, ''),
               'church_id', ch.id,
               'units', (select count(*) from public.org_units x where x.parent_unit_id = c.id and x.is_active),
               'churches', (select count(*) from public.org_units x join public.churches y on y.unit_id = x.id
                             where x.parent_unit_id = c.id and x.is_active))
             order by not c.is_active, c.name)
        from public.org_units c left join public.churches ch on ch.unit_id = c.id
       where c.domain_id = p_domain
         and ((p_unit is null and c.parent_unit_id is null) or c.parent_unit_id = p_unit)), '[]'::jsonb));
end;
$$;

-- Where a unit (or church) may move: active units at the level above it,
-- other than its own, that the viewer also manages.
create or replace function public.unit_move_targets(p_unit uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  u public.org_units%rowtype;
begin
  select * into u from public.org_units where id = p_unit;
  if not found then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if u.parent_unit_id is null or not coalesce(public.fn_is_unit_admin(u.parent_unit_id), false) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object('id', t.id, 'name', t.name,
                                        'parent', (select name from public.org_units where id = t.parent_unit_id))
                     order by t.name)
      from public.org_units t
     where t.level_id = public.fn_level_above(u.level_id) and t.is_active and t.id <> u.parent_unit_id
       and coalesce(public.fn_is_unit_admin(t.id), false)), '[]'::jsonb);
end;
$$;

-- ─── Managing ───────────────────────────────────────────────────────────────

-- Renames a level (the organisation's admins): "Province" to "Diocese".
create or replace function public.rename_level(p_level uuid, p_label text, p_label_sw text default null)
returns void language plpgsql security definer set search_path = public as $$
declare
  l public.org_levels%rowtype;
begin
  select * into l from public.org_levels where id = p_level;
  if not found then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if not public.fn_is_domain_admin(l.domain_id) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if nullif(btrim(coalesce(p_label, '')), '') is null then
    raise exception 'name_required' using errcode = '22023';
  end if;
  update public.org_levels set label = btrim(p_label), label_sw = nullif(btrim(coalesce(p_label_sw, '')), '')
   where id = p_level;
  perform public.fn_audit('level_renamed', 'org_levels', p_level,
                          jsonb_build_object('from', l.label, 'to', btrim(p_label)));
end;
$$;

-- Adds a unit below p.parent_id (none: at the top, the organisation's
-- admins only), or edits one (p.id). p: id, parent_id, name, name_sw, code,
-- location. Not at the church level: churches come through the church
-- request flow.
create or replace function public.save_unit(p_domain uuid, p jsonb)
returns uuid language plpgsql security definer set search_path = public as $$
declare
  v_id uuid := nullif(p ->> 'id', '')::uuid;
  v_parent uuid := nullif(p ->> 'parent_id', '')::uuid;
  v_name text := btrim(coalesce(p ->> 'name', ''));
  v_level uuid;
  u public.org_units%rowtype;
begin
  if v_name = '' then
    raise exception 'name_required' using errcode = '22023';
  end if;
  if v_id is null then
    if v_parent is null then
      if not public.fn_is_domain_admin(p_domain) then
        raise exception 'not_allowed' using errcode = '42501';
      end if;
      v_level := (select id from public.org_levels where domain_id = p_domain order by level_num limit 1);
    else
      select * into u from public.org_units where id = v_parent and domain_id = p_domain;
      if not found then
        raise exception 'not_found' using errcode = '22023';
      end if;
      if not coalesce(public.fn_is_unit_admin(v_parent), false) then
        raise exception 'not_allowed' using errcode = '42501';
      end if;
      if not u.is_active then
        raise exception 'unit_closed' using errcode = '22023';
      end if;
      v_level := public.fn_level_below(u.level_id);
    end if;
    if v_level is null then
      raise exception 'no_level_below' using errcode = '22023';
    end if;
    if (select is_local_church_level from public.org_levels where id = v_level) then
      raise exception 'church_level' using errcode = '22023';
    end if;
    insert into public.org_units (domain_id, level_id, parent_unit_id, name, name_sw, code, location)
    values (p_domain, v_level, v_parent, v_name, nullif(btrim(coalesce(p ->> 'name_sw', '')), ''),
            nullif(btrim(coalesce(p ->> 'code', '')), ''), nullif(btrim(coalesce(p ->> 'location', '')), ''))
    returning id into v_id;
    perform public.fn_audit('unit_added', 'org_units', v_id, jsonb_build_object('name', v_name, 'parent', v_parent));
  else
    select * into u from public.org_units where id = v_id and domain_id = p_domain;
    if not found then
      raise exception 'not_found' using errcode = '22023';
    end if;
    if not coalesce(public.fn_is_unit_admin(v_id), false) then
      raise exception 'not_allowed' using errcode = '42501';
    end if;
    update public.org_units
       set name = v_name, name_sw = nullif(btrim(coalesce(p ->> 'name_sw', '')), ''),
           code = nullif(btrim(coalesce(p ->> 'code', '')), ''),
           location = nullif(btrim(coalesce(p ->> 'location', '')), '')
     where id = v_id;
    perform public.fn_audit('unit_edited', 'org_units', v_id, jsonb_build_object('from', u.name, 'to', v_name));
  end if;
  return v_id;
end;
$$;

-- Moves a unit, or a church, under another unit at the level above it.
-- The viewer must manage both where it is and where it goes.
create or replace function public.move_unit(p_unit uuid, p_parent uuid)
returns void language plpgsql security definer set search_path = public as $$
declare
  u public.org_units%rowtype;
  t public.org_units%rowtype;
begin
  select * into u from public.org_units where id = p_unit;
  if not found then
    raise exception 'not_found' using errcode = '22023';
  end if;
  select * into t from public.org_units where id = p_parent;
  if not found or t.domain_id <> u.domain_id then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if u.parent_unit_id is null
     or not coalesce(public.fn_is_unit_admin(u.parent_unit_id), false)
     or not coalesce(public.fn_is_unit_admin(p_parent), false) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if t.level_id is distinct from public.fn_level_above(u.level_id) then
    raise exception 'wrong_level' using errcode = '22023';
  end if;
  if not t.is_active then
    raise exception 'unit_closed' using errcode = '22023';
  end if;
  if t.id = u.parent_unit_id then
    return;
  end if;
  update public.org_units set parent_unit_id = p_parent where id = p_unit;
  perform public.fn_audit(case when exists (select 1 from public.churches where unit_id = p_unit)
                               then 'church_moved' else 'unit_moved' end,
                          'org_units', p_unit,
                          jsonb_build_object('from', u.parent_unit_id, 'to', p_parent));
end;
$$;

-- Closes a unit with nothing active below it. Not a church: a church's
-- status is its own.
create or replace function public.close_unit(p_unit uuid)
returns void language plpgsql security definer set search_path = public as $$
declare
  u public.org_units%rowtype;
begin
  select * into u from public.org_units where id = p_unit;
  if not found then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if not coalesce(public.fn_is_unit_admin(coalesce(u.parent_unit_id, u.id)), false)
     or (u.parent_unit_id is null and not public.fn_is_domain_admin(u.domain_id)) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if exists (select 1 from public.churches where unit_id = p_unit) then
    raise exception 'is_church' using errcode = '22023';
  end if;
  if exists (select 1 from public.org_units where parent_unit_id = p_unit and is_active) then
    raise exception 'has_units' using errcode = '22023';
  end if;
  update public.org_units set is_active = false where id = p_unit;
  perform public.fn_audit('unit_closed', 'org_units', p_unit, jsonb_build_object('name', u.name));
end;
$$;

create or replace function public.reopen_unit(p_unit uuid)
returns void language plpgsql security definer set search_path = public as $$
declare
  u public.org_units%rowtype;
begin
  select * into u from public.org_units where id = p_unit;
  if not found then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if not coalesce(public.fn_is_unit_admin(coalesce(u.parent_unit_id, u.id)), false)
     or (u.parent_unit_id is null and not public.fn_is_domain_admin(u.domain_id)) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if u.parent_unit_id is not null and not (select is_active from public.org_units where id = u.parent_unit_id) then
    raise exception 'unit_closed' using errcode = '22023';
  end if;
  update public.org_units set is_active = true where id = p_unit;
  perform public.fn_audit('unit_reopened', 'org_units', p_unit, jsonb_build_object('name', u.name));
end;
$$;

-- ─── Who runs a unit ────────────────────────────────────────────────────────

-- my_admin_roles gains 'units': units (not churches) the viewer runs in an
-- organisation they don't administer, so a province's admins find its tree.
create or replace function public.my_admin_roles()
returns jsonb language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'staff', public.fn_is_staff(),
    'platform', public.fn_is_platform_admin(),
    'verifies_new', public.fn_is_platform_verifier(),
    'church_ids', coalesce((
      select jsonb_agg(m.church_id) from public.memberships m
       where m.user_id = public.current_person_id() and m.is_admin
         and m.status in ('unverified', 'verified')), '[]'::jsonb),
    'domains', coalesce((
      select jsonb_agg(jsonb_build_object('id', d.id, 'short_name', coalesce(d.short_name, upper(d.slug)),
                                          'kind', d.kind) order by d.name)
        from public.domains d
       where d.is_active and public.fn_is_domain_admin(d.id)), '[]'::jsonb),
    'units', coalesce((
      select jsonb_agg(distinct jsonb_build_object('id', u.id, 'name', u.name, 'domain_id', u.domain_id))
        from public.org_unit_roles r join public.org_units u on u.id = r.unit_id
       where r.user_id = public.current_person_id() and r.is_active and r.role_category_id in (1, 2, 3)
         and (r.expires_at is null or r.expires_at > now()) and u.is_active
         and not exists (select 1 from public.churches c where c.unit_id = u.id)
         and not public.fn_is_domain_admin(u.domain_id)), '[]'::jsonb));
$$;

revoke execute on function public.fn_level_above(uuid), public.fn_level_below(uuid) from public, anon, authenticated;
revoke execute on function public.org_structure(uuid, uuid), public.unit_move_targets(uuid),
  public.rename_level(uuid, text, text), public.save_unit(uuid, jsonb), public.move_unit(uuid, uuid),
  public.close_unit(uuid), public.reopen_unit(uuid) from public, anon;
grant execute on function public.org_structure(uuid, uuid), public.unit_move_targets(uuid),
  public.rename_level(uuid, text, text), public.save_unit(uuid, jsonb), public.move_unit(uuid, uuid),
  public.close_unit(uuid), public.reopen_unit(uuid) to authenticated;

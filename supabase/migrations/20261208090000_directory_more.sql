-- Directory (docs/directory.md): where churches are, for "how far is it",
-- and leaders of one kind across part of the tree ("all pastors in a
-- province").

-- ─── Coordinates ────────────────────────────────────────────────────────────

-- directory_unit gains the unit's own coordinates and its children's, so
-- the app can show the distance from the phone to each church.
alter function public.directory_unit(uuid) rename to fn_directory_unit_v2;
revoke execute on function public.fn_directory_unit_v2(uuid) from public, anon, authenticated;

create or replace function public.directory_unit(p_unit uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  j jsonb := public.fn_directory_unit_v2(p_unit);  -- its refusals stand
begin
  j := j || jsonb_build_object(
         'latitude', (select latitude from public.org_units where id = p_unit),
         'longitude', (select longitude from public.org_units where id = p_unit));
  if jsonb_typeof(j -> 'children') = 'array' then
    j := j || jsonb_build_object('children', coalesce((
           select jsonb_agg(c || jsonb_build_object('latitude', u.latitude, 'longitude', u.longitude) order by ord)
             from jsonb_array_elements(j -> 'children') with ordinality as x(c, ord)
             left join public.org_units u on u.id = (c ->> 'id')::uuid), '[]'::jsonb));
  end if;
  return j;
end;
$$;

-- ─── Leaders by kind ────────────────────────────────────────────────────────

-- Current leaders of one kind (pastoral_position, elder, deacon,
-- oversight_episcopal, administrative) at a unit and everywhere below it,
-- with where they serve. Leaders are public in the directory; unverified
-- churches are left out, as in directory_unit.
create or replace function public.directory_leaders(p_unit uuid, p_category text)
returns jsonb language plpgsql stable security definer set search_path = public as $$
begin
  if auth.uid() is null then
    raise exception 'not_signed_in' using errcode = '28000';
  end if;
  if not exists (select 1 from public.org_units where id = p_unit and is_active) then
    raise exception 'not_found' using errcode = '22023';
  end if;
  if p_category not in ('pastoral_position', 'elder', 'deacon', 'oversight_episcopal', 'administrative') then
    raise exception 'category_required' using errcode = '22023';
  end if;
  return jsonb_build_object(
    'unit', (select name from public.org_units where id = p_unit),
    'category', p_category,
    'leaders', coalesce((
      with recursive down as (
        select p_unit as id, 0 as depth
        union all
        select u.id, down.depth + 1 from down join public.org_units u on u.parent_unit_id = down.id
         where down.depth < 12 and u.is_active)
      select jsonb_agg(jsonb_build_object(
               'person_id', a.user_id,
               'name', coalesce(public.fn_person_name(a.user_id), o.full_name),
               'title', t.title, 'title_sw', coalesce(t.title_sw, t.title),
               'unit_id', u.id, 'unit', u.name, 'church_id', ch.id,
               'level', l.label,
               'external', a.user_id is null)
             order by l.level_num, t.sort_order nulls last, u.name,
                      coalesce(public.fn_person_name(a.user_id), o.full_name))
        from down
        join public.org_units u on u.id = down.id
        join public.org_levels l on l.id = u.level_id
        join public.leadership_assignments a on a.unit_id = u.id and a.is_current
        join public.leadership_titles t on t.id = a.title_id
        join public.platform_role_categories pc on pc.id = t.platform_category_id and pc.code = p_category
        left join public.churches ch on ch.unit_id = u.id
        left join public.external_officers o on o.id = a.external_officer_id
       where ch.id is null or ch.is_verified), '[]'::jsonb));
end;
$$;

revoke execute on function public.directory_unit(uuid), public.directory_leaders(uuid, text) from public, anon;
grant execute on function public.directory_unit(uuid), public.directory_leaders(uuid, text) to authenticated;

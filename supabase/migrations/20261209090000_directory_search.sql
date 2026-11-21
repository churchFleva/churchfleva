-- Directory search (docs/directory.md, "Search"): one box that finds
-- churches, places in the tree, leaders and, for a church's own members,
-- the people of their church. Searches the viewer's organisation; someone
-- with no organisation yet searches every organisation, to find a church.
--
-- It follows the Directory's rules: leaders are public within the
-- organisation, ordinary members are found only by people of their own
-- church, and unverified churches only by their own members and admins.

-- All words of a query appear in the text, in any order ("mollel grace").
create or replace function public.fn_matches_all(p_text text, p_words text[])
returns boolean language sql immutable as $$
  select not exists (select 1 from unnest(p_words) w where position(w in lower(coalesce(p_text, ''))) = 0);
$$;

-- A church the viewer may see in the Directory.
create or replace function public.fn_may_see_church(p_church uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.churches where id = p_church and is_verified)
      or public.fn_is_church_member(p_church) or coalesce(public.fn_is_church_admin(p_church), false);
$$;

create or replace function public.directory_search(p_query text)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_me uuid := public.current_person_id();
  v_words text[];
  v_church uuid;
  v_domain uuid;
  v_mine boolean;
begin
  if auth.uid() is null then
    raise exception 'not_signed_in' using errcode = '28000';
  end if;
  v_words := array(select w from unnest(regexp_split_to_array(lower(btrim(coalesce(p_query, ''))), '\s+')) w
                    where w <> '' limit 6);
  v_church := public.fn_person_church(v_me);
  select coalesce(c.domain_id, p.domain_id) into v_domain
    from public.users p left join public.churches c on c.id = v_church where p.id = v_me;
  v_mine := v_church is not null
            and (public.fn_is_church_member(v_church) or coalesce(public.fn_is_church_admin(v_church), false));

  if coalesce(length(array_to_string(v_words, '')), 0) < 2 then
    return jsonb_build_object('query', coalesce(p_query, ''), 'places', '[]'::jsonb, 'churches', '[]'::jsonb,
                              'leaders', '[]'::jsonb, 'members', '[]'::jsonb);
  end if;

  return jsonb_build_object(
    'query', p_query,
    'scope', case when v_domain is null then 'all' else 'organisation' end,

    -- Levels above a church: a province, a diocese, the national office.
    'places', coalesce((
      select jsonb_agg(x order by (x ->> 'starts')::boolean desc, x ->> 'name')
        from (
          select jsonb_build_object(
                   'id', u.id, 'name', u.name, 'level', l.label,
                   'parent', (select name from public.org_units where id = u.parent_unit_id),
                   'organisation', coalesce(d.short_name, upper(d.slug)),
                   'starts', lower(u.name) like v_words[1] || '%') x
            from public.org_units u
            join public.org_levels l on l.id = u.level_id
            join public.domains d on d.id = u.domain_id
           where u.is_active and d.is_active and not l.is_local_church_level
             and not exists (select 1 from public.churches c where c.unit_id = u.id)
             and (v_domain is null or u.domain_id = v_domain)
             and public.fn_matches_all(concat_ws(' ', u.name, u.name_sw, u.location), v_words)
           limit 15) s), '[]'::jsonb),

    -- Churches, by name or where they are.
    'churches', coalesce((
      select jsonb_agg(x order by (x ->> 'is_mine')::boolean desc, (x ->> 'starts')::boolean desc, x ->> 'name')
        from (
          select jsonb_build_object(
                   'unit_id', u.id, 'church_id', c.id, 'name', u.name,
                   'city', coalesce(nullif(c.city, ''), nullif(c.area, ''), nullif(c.region, ''), ''),
                   'parent', (select name from public.org_units where id = u.parent_unit_id),
                   'organisation', coalesce(d.short_name, upper(d.slug)),
                   'is_verified', c.is_verified,
                   'is_mine', c.id = v_church,
                   'starts', lower(u.name) like v_words[1] || '%') x
            from public.churches c
            join public.org_units u on u.id = c.unit_id
            join public.domains d on d.id = c.domain_id
           where u.is_active and d.is_active
             and (v_domain is null or c.domain_id = v_domain)
             and public.fn_may_see_church(c.id)
             and public.fn_matches_all(concat_ws(' ', u.name, u.name_sw, c.city, c.area, c.region, u.location), v_words)
           limit 20) s), '[]'::jsonb),

    -- People holding a title anywhere in the organisation, by name, title
    -- or where they serve ("pastor boko"). One row per person.
    'leaders', coalesce((
      select jsonb_agg(x order by (x ->> 'starts')::boolean desc, x ->> 'name')
        from (
          select jsonb_build_object(
                   'person_id', a.user_id,
                   'name', public.fn_person_name(a.user_id),
                   'title', (array_agg(t.title order by l.level_num, t.sort_order nulls last))[1],
                   'title_sw', (array_agg(coalesce(t.title_sw, t.title) order by l.level_num, t.sort_order nulls last))[1],
                   'unit', (array_agg(u.name order by l.level_num, t.sort_order nulls last))[1],
                   'unit_id', (array_agg(u.id order by l.level_num, t.sort_order nulls last))[1],
                   'more', count(*) - 1,
                   'avatar', (select avatar ->> 'url' from public.users where id = a.user_id),
                   'starts', lower(public.fn_person_name(a.user_id)) like v_words[1] || '%') x
            from public.leadership_assignments a
            join public.leadership_titles t on t.id = a.title_id
            join public.org_units u on u.id = a.unit_id and u.is_active
            join public.org_levels l on l.id = u.level_id
            left join public.churches ch on ch.unit_id = u.id
           where a.is_current and a.user_id is not null
             and (v_domain is null or u.domain_id = v_domain)
             and (ch.id is null or public.fn_may_see_church(ch.id))
             and public.fn_matches_all(concat_ws(' ', public.fn_person_name(a.user_id), t.title, t.title_sw, u.name), v_words)
           group by a.user_id
           limit 25) s), '[]'::jsonb),

    -- People of the viewer's own church (its verified members and admins
    -- only), who hold no title: titled people are under leaders.
    'members', case when not v_mine then '[]'::jsonb else coalesce((
      select jsonb_agg(x order by (x ->> 'starts')::boolean desc, x ->> 'name')
        from (
          select jsonb_build_object(
                   'person_id', p.id, 'name', public.fn_person_name(p.id),
                   'avatar', p.avatar ->> 'url', 'is_me', p.id = v_me,
                   'starts', lower(public.fn_person_name(p.id)) like v_words[1] || '%') x
            from public.memberships m join public.users p on p.id = m.user_id
           where m.church_id = v_church and m.status = 'verified'
             and not exists (select 1 from public.leadership_assignments a where a.user_id = p.id and a.is_current)
             and public.fn_matches_all(concat_ws(' ', public.fn_person_name(p.id), p.preferred_name), v_words)
           limit 25) s), '[]'::jsonb) end);
end;
$$;

revoke execute on function public.fn_may_see_church(uuid) from public, anon, authenticated;
revoke execute on function public.directory_search(text) from public, anon;
grant execute on function public.directory_search(text) to authenticated;

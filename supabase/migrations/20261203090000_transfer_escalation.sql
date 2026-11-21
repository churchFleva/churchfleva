-- Transfers: escalation after 48 hours (docs/membership.md, "Member
-- transfer"). The receiving church has 48 hours to accept or decline. After
-- that the request is overdue: it still waits for the receiving church, and
-- it also reaches the organisation's admins, who can accept it. They can
-- also override a decline, which completes the transfer and is recorded as
-- an override.
--
-- No scheduled job is needed: a request is overdue when it is still
-- pending past its deadline (escalation_deadline, 48 hours after it was
-- made).

-- Requests already waiting get their deadline.
update public.member_transfer_requests
   set escalation_deadline = created_at + interval '48 hours'
 where escalation_deadline is null;
alter table public.member_transfer_requests
  alter column escalation_deadline set default now() + interval '48 hours';

-- ─── Completing a transfer (shared by accepting and overriding) ─────────────

create or replace function public.fn_complete_transfer(p_request uuid)
returns void language plpgsql security definer set search_path = public as $$
declare
  r public.member_transfer_requests%rowtype;
  v_domain uuid;
begin
  select * into r from public.member_transfer_requests where id = p_request;
  select domain_id into v_domain from public.churches where id = r.to_church_id;
  perform public.fn_clear_church_roles(r.from_church_id, r.user_id);
  update public.memberships set status = 'transferred_out', is_admin = false,
         role_type_id = (select id from public.role_types where code = 'member'), updated_at = now()
   where church_id = r.from_church_id and user_id = r.user_id;
  -- Pending requests elsewhere are cancelled.
  delete from public.memberships
   where user_id = r.user_id and church_id not in (r.from_church_id, r.to_church_id)
     and status in ('pending', 'unverified', 'declined');
  insert into public.memberships (user_id, church_id, domain_id, status, role_type_id, joined_at,
                                  approved_by, approved_at)
  values (r.user_id, r.to_church_id, v_domain, 'verified', (select id from public.role_types where code = 'member'),
          current_date, public.current_person_id(), now())
  on conflict (user_id, church_id) do update
     set status = 'verified', is_admin = false, joined_at = current_date,
         approved_by = excluded.approved_by, approved_at = now(), decline_reason = null, updated_at = now();
  update public.users set church_id = r.to_church_id, domain_id = v_domain,
         church_membership_status = 'approved', updated_at = now()
   where id = r.user_id;
  perform public.fn_recount_members(r.from_church_id);
  perform public.fn_recount_members(r.to_church_id);
end;
$$;

-- The receiving church accepts or declines; past the deadline the
-- organisation's admins can accept too (they count as admins of every
-- church, so the same check covers them).
create or replace function public.decide_member_transfer(p_request uuid, p_approve boolean, p_reason text default null)
returns void language plpgsql security definer set search_path = public as $$
declare
  r public.member_transfer_requests%rowtype;
begin
  select * into r from public.member_transfer_requests where id = p_request for update;
  if not found or r.status <> 'pending' then
    raise exception 'not_pending' using errcode = '22023';
  end if;
  if not public.fn_is_church_admin(r.to_church_id) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if not p_approve and length(btrim(coalesce(p_reason, ''))) < 3 then
    raise exception 'reason_required' using errcode = '22023';
  end if;
  if p_approve then
    perform public.fn_complete_transfer(r.id);
  end if;
  update public.member_transfer_requests
     set status = case when p_approve then 'approved' else 'rejected' end,
         resolved_by = public.current_person_id(), resolved_at = now(),
         notes = case when p_approve then notes else btrim(p_reason) end
   where id = r.id;
  perform public.fn_audit(case when p_approve then 'transfer_approved' else 'transfer_rejected' end,
                          'member_transfer_requests', r.id, jsonb_build_object('reason', p_reason));
end;
$$;

-- The organisation's admins override a decline: the transfer completes.
create or replace function public.override_member_transfer(p_request uuid, p_note text default null)
returns void language plpgsql security definer set search_path = public as $$
declare
  r public.member_transfer_requests%rowtype;
begin
  select * into r from public.member_transfer_requests where id = p_request for update;
  if not found or r.status <> 'rejected' then
    raise exception 'not_declined' using errcode = '22023';
  end if;
  if not public.fn_is_domain_admin((select domain_id from public.churches where id = r.to_church_id)) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if not exists (select 1 from public.memberships where user_id = r.user_id and church_id = r.from_church_id
                   and status = 'verified') then
    raise exception 'not_member' using errcode = '22023';
  end if;
  perform public.fn_complete_transfer(r.id);
  update public.member_transfer_requests
     set status = 'approved', domain_override = true, resolved_by = public.current_person_id(), resolved_at = now(),
         notes = concat_ws(' | ', notes, nullif(btrim(coalesce(p_note, '')), ''))
   where id = r.id;
  perform public.fn_audit('transfer_overridden', 'member_transfer_requests', r.id, jsonb_build_object('note', p_note));
end;
$$;

-- What needs the organisation's admins: transfers overdue at their
-- churches, and declines (last 30 days) they may override.
create or replace function public.organisation_transfers(p_domain uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
begin
  if not public.fn_is_domain_admin(p_domain) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  return jsonb_build_object(
    'overdue', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', r.id, 'person_id', r.user_id, 'name', public.fn_person_name(r.user_id),
               'from', fu.name, 'to', tu.name, 'reason', coalesce(r.reason, ''),
               'since', r.created_at,
               'hours', floor(extract(epoch from now() - r.created_at) / 3600)::int)
             order by r.created_at)
        from public.member_transfer_requests r
        join public.churches tc on tc.id = r.to_church_id
        join public.org_units tu on tu.id = tc.unit_id
        join public.churches fc on fc.id = r.from_church_id
        join public.org_units fu on fu.id = fc.unit_id
       where tc.domain_id = p_domain and r.status = 'pending'
         and coalesce(r.escalation_deadline, r.created_at + interval '48 hours') < now()), '[]'::jsonb),
    'declined', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', r.id, 'person_id', r.user_id, 'name', public.fn_person_name(r.user_id),
               'from', fu.name, 'to', tu.name, 'reason', coalesce(r.reason, ''),
               'decline_reason', coalesce(r.notes, ''), 'declined_at', r.resolved_at)
             order by r.resolved_at desc)
        from public.member_transfer_requests r
        join public.churches tc on tc.id = r.to_church_id
        join public.org_units tu on tu.id = tc.unit_id
        join public.churches fc on fc.id = r.from_church_id
        join public.org_units fu on fu.id = fc.unit_id
       where tc.domain_id = p_domain and r.status = 'rejected' and not coalesce(r.domain_override, false)
         and r.resolved_at > now() - interval '30 days'
         and exists (select 1 from public.memberships m where m.user_id = r.user_id
                       and m.church_id = r.from_church_id and m.status = 'verified')), '[]'::jsonb));
end;
$$;

-- The People screen marks overdue transfers too.
create or replace function public.church_people(p_church uuid)
returns jsonb language plpgsql stable security definer set search_path = public as $$
declare
  v_base jsonb := public.fn_church_people_base(p_church);
begin
  return v_base || jsonb_build_object(
    'suspended', coalesce((
      select jsonb_agg(jsonb_build_object('person_id', m.user_id, 'name', public.fn_person_name(m.user_id),
                                          'reason', coalesce(m.suspension_reason, ''))
                       order by public.fn_person_name(m.user_id))
        from public.memberships m where m.church_id = p_church and m.status = 'suspended'), '[]'::jsonb),
    'transfers_in', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', r.id, 'person_id', r.user_id, 'name', public.fn_person_name(r.user_id),
               'from', (select u.name from public.churches c join public.org_units u on u.id = c.unit_id
                         where c.id = r.from_church_id),
               'reason', coalesce(r.reason, ''),
               'phone', coalesce((select phone from public.users where id = r.user_id), ''),
               'previous', (select count(*) from public.member_transfer_requests x
                             where x.user_id = r.user_id and x.status = 'approved'),
               'since', r.created_at,
               'overdue', coalesce(r.escalation_deadline, r.created_at + interval '48 hours') < now())
             order by r.created_at)
        from public.member_transfer_requests r where r.to_church_id = p_church and r.status = 'pending'), '[]'::jsonb),
    'transfers_out', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', r.id, 'person_id', r.user_id, 'name', public.fn_person_name(r.user_id),
               'to', (select u.name from public.churches c join public.org_units u on u.id = c.unit_id
                       where c.id = r.to_church_id),
               'reason', coalesce(r.reason, ''), 'since', r.created_at,
               'overdue', coalesce(r.escalation_deadline, r.created_at + interval '48 hours') < now())
             order by r.created_at)
        from public.member_transfer_requests r where r.from_church_id = p_church and r.status = 'pending'), '[]'::jsonb));
end;
$$;

revoke execute on function public.fn_complete_transfer(uuid) from public, anon, authenticated;
revoke execute on function public.override_member_transfer(uuid, text), public.organisation_transfers(uuid),
  public.decide_member_transfer(uuid, boolean, text), public.church_people(uuid) from public, anon;
grant execute on function public.override_member_transfer(uuid, text), public.organisation_transfers(uuid),
  public.decide_member_transfer(uuid, boolean, text), public.church_people(uuid) to authenticated;

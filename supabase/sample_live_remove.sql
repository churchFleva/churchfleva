-- Removes everything supabase/sample_live.sql and sample_live_accounts.sql
-- added to the live project, and everything made with them: churches,
-- requests, roles, posts or logs that point at a sample organisation,
-- church or person. Accounts people signed up with themselves stay; if they
-- joined a sample church, they are simply no longer a member of it.
-- One statement, all or nothing.
do $sample$
declare
  v_domains uuid[];
  v_people uuid[];
begin
  -- Deletes rows of p_tbl and whatever points at them: a reference that may
  -- be empty is cleared; otherwise the row pointing at it goes too,
  -- recursively. audit_logs are immutable by law (PDPA 2022), so they are
  -- never touched: a person the audit log names is kept, anonymised.
  execute $f$
    create function pg_temp.purge(p_tbl regclass, p_ids uuid[]) returns void
    language plpgsql as $body$
    declare
      r record;
      v_child uuid[];
    begin
      if p_ids is null or cardinality(p_ids) = 0 then
        return;
      end if;
      for r in
        select c.conrelid::regclass as tbl, a.attname as col, a.attnotnull as not_null
          from pg_constraint c
          join pg_attribute a on a.attrelid = c.conrelid and a.attnum = c.conkey[1]
         where c.contype = 'f' and c.confrelid = p_tbl and cardinality(c.conkey) = 1
           and c.conrelid <> 'public.audit_logs'::regclass
      loop
        if not r.not_null then
          begin
            execute format('update %s set %I = null where %I = any($1)', r.tbl, r.col, r.col)
              using p_ids;
            continue;
          exception when others then
            null; -- it can't be empty here: remove the row instead
          end;
        end if;
        if r.tbl = p_tbl then
          continue;
        end if;
        if exists (select 1 from pg_attribute where attrelid = r.tbl and attname = 'id'
                     and atttypid = 'uuid'::regtype and not attisdropped) then
          execute format('select array_agg(id) from %s where %I = any($1)', r.tbl, r.col)
            into v_child using p_ids;
          perform pg_temp.purge(r.tbl, v_child);
        else
          execute format('delete from %s where %I = any($1)', r.tbl, r.col) using p_ids;
        end if;
      end loop;
      if p_tbl = 'public.users'::regclass then
        update public.users u
           set auth_user_id = null, church_id = null, domain_id = null,
               church_membership_status = 'not_connected',
               first_name = 'Removed', middle_name = null, surname = 'sample',
               last_name = 'sample', official_full_name = 'Removed sample',
               display_name = 'Removed sample', email = null, phone = null,
               date_of_birth = null
         where u.id = any(p_ids)
           and exists (select 1 from public.audit_logs l where l.actor_id = u.id);
        delete from public.users u where u.id = any(p_ids)
           and not exists (select 1 from public.audit_logs l where l.actor_id = u.id);
      else
        execute format('delete from %s where id = any($1)', p_tbl) using p_ids;
      end if;
    end
    $body$
  $f$;

  select array_agg(id) into v_domains from public.domains
   where id::text like '00000000-0000-4000-%';
  -- Sample sign-ins and sample member records.
  select array_agg(p.id) into v_people from public.users p
    left join auth.users a on a.id = p.auth_user_id
   where a.email like '%@churchfleva.test'
      or (p.id::text like '00000000-0000-4000-e000-%' and p.auth_user_id is null);

  -- KLPT's sample hymn book.
  delete from public.feature_access where feature_key = 'klpt_hymnal';
  delete from public.feature_requests where feature_key = 'klpt_hymnal';
  delete from public.feature_settings where feature_key = 'klpt_hymnal';
  delete from public.features where key = 'klpt_hymnal';

  -- Real accounts that joined a sample church go back to having none.
  update public.users set church_membership_status = 'not_connected'
   where auth_user_id is not null and not (id = any(coalesce(v_people, '{}')))
     and (domain_id = any(v_domains)
          or church_id in (select id from public.churches where domain_id = any(v_domains)));

  perform pg_temp.purge('public.users', v_people);
  perform pg_temp.purge('public.domains', v_domains);
  delete from auth.identities where user_id in (select id from auth.users where email like '%@churchfleva.test');
  delete from auth.users where email like '%@churchfleva.test';
end
$sample$;

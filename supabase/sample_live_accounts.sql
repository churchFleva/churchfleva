-- Sample sign-ins for trying the app against the live project before launch
-- (owner's request, 2026-11-20). Load supabase/sample_live.sql first.
-- Created WITHOUT a password: the owner sets one (see docs/sample-data.md).
-- Emails use the reserved .test domain, so no mail is ever sent.
--
--   admin.boko@churchfleva.test   Church admin of KLPT Bethelehemu Boko
--   bishop.klpt@churchfleva.test  KLPT's admin (verifies KLPT's churches)
--   admin.vcc@churchfleva.test    Victory Christian Centre's admin
--   staff@churchfleva.test        ChurchFleva team (system_admin role)
--   member@churchfleva.test       No profile yet: starts at the basic profile
--
-- Fresh ids each time, so it can be loaded again after
-- supabase/sample_live_remove.sql. One statement, all or nothing.
do $sample$
declare
  KLPT constant uuid := '00000000-0000-4000-a000-000000000001';
  VCC constant uuid := '00000000-0000-4000-a000-000000000004';
  BOKO constant uuid := '00000000-0000-4000-d000-000000001001';
  a record;
  v_auth uuid;
  v_person uuid;
begin
  for a in select * from (values
    -- email, first, surname, display, gender, domain, church, public id
    ('admin.boko@churchfleva.test', 'Samson', 'Mollel', 'Rev. Samson Mollel', 1, KLPT, BOKO, 'CF-SADM01'),
    ('bishop.klpt@churchfleva.test', 'Elias', 'Kaaya', 'Bishop Elias Kaaya', 1, KLPT, null, 'CF-SBSH01'),
    ('admin.vcc@churchfleva.test', 'Grace', 'Massawe', 'Pastor Grace Massawe', 2, VCC, null, 'CF-SVCC01'),
    ('staff@churchfleva.test', 'Neema', 'Shayo', 'Neema Shayo', 2, null, null, 'CF-SSTF01'),
    ('member@churchfleva.test', null, null, null, null, null, null, null))
    as t(email, first_name, surname, display, gender, domain_id, church_id, public_id)
  loop
    v_auth := gen_random_uuid();
    insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
                            raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
                            confirmation_token, email_change, email_change_token_new, recovery_token)
    values ('00000000-0000-0000-0000-000000000000', v_auth, 'authenticated', 'authenticated', a.email,
            '', now(), '{"provider":"email","providers":["email"]}', '{}', now(), now(), '', '', '', '');
    insert into auth.identities (id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
    values (gen_random_uuid(), v_auth, v_auth::text,
            jsonb_build_object('sub', v_auth::text, 'email', a.email, 'email_verified', true),
            'email', now(), now(), now());

    -- The member starts with no profile, like someone who just signed up.
    continue when a.first_name is null;

    insert into public.users (auth_user_id, record_source, public_id, first_name, surname, last_name,
                              official_full_name, display_name, gender_id, email, email_verified, church_id,
                              domain_id, church_membership_status, profile_complete)
    values (v_auth, 'self', a.public_id, a.first_name, a.surname, a.surname,
            a.first_name || ' ' || a.surname, a.display, a.gender, a.email, true, a.church_id,
            a.domain_id, case when a.church_id is null then 'not_connected' else 'approved' end, true)
    returning id into v_person;

    if a.church_id is not null then
      insert into public.memberships (user_id, church_id, domain_id, status, is_admin, role_type_id)
      values (v_person, a.church_id, a.domain_id, 'verified', true, 3);
    elsif a.domain_id is not null then
      -- Organisation admin, at its top unit.
      insert into public.org_unit_roles (user_id, unit_id, role_category_id, notes)
      select v_person, u.id, 2, 'Sample account'
        from public.org_units u join public.org_levels l on l.id = u.level_id
       where u.domain_id = a.domain_id
       order by l.level_num, u.created_at limit 1;
    else
      insert into public.system_role_assignments (user_id, system_role_id)
      select v_person, id from public.system_roles where code = 'system_admin';
      if not found then
        raise exception 'system_admin role missing';
      end if;
    end if;
  end loop;
end
$sample$;

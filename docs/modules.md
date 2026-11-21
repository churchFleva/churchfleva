# Modules and church freedom

Optional parts of the app (Sermons, Forum, Giving and so on) are **modules**.
Core parts (sign-in, profile, membership, church info) are not modules and
never switch off. Migration:
`supabase/migrations/20261122090000_modules_and_church_freedom.sql`.

## Who decides

| Level | Decides |
| --- | --- |
| ChurchFleva | What exists (`features`) and who may use a special module (`feature_access`) |
| Organisation (denomination, or an independent church's HQ) | Per module: a default, and a rule: **churches decide**, **always on**, or **off for all** (`feature_settings` with no church) |
| Church | On or off for itself, where its organisation lets it (`feature_settings` with a church) |

New modules default to "churches decide". `fn_church_features(church)`
resolves each module to on/off, who controls it, and why.

## Special modules

A module made for one organisation or church (`category = 'special'`,
`owner_domain_id` / `owner_church_id`) is usable only by its owner and where
ChurchFleva granted access. `is_listed` lets other organisations see it and
ask for it.

## Requests (`feature_requests`)

- **Unlock**: a church asks its organisation to unlock a locked module. Approving
  it unlocks it for that church only (`domain_exception`).
- **Access** or **new**: a church in a denomination asks the denomination
  first; if it supports it, the request goes to ChurchFleva. An independent
  church or ministry asks ChurchFleva directly.

## What churches may change

`domain_church_config.church_freedoms`: own words, guest access, logo and
photo. When an organisation turns one off, its churches' own choice is
ignored wherever it is read (migration `20261123090000_church_freedoms_enforced.sql`):

| Freedom off | Effect |
| --- | --- |
| `own_words` | A church's own words (`org_terms` rows for the church) are ignored; the organisation's apply |
| `branding` | The church's own logo or photo is ignored; the organisation's logo, or initials, show |
| `guest_access` | The church's own guest setting is ignored; the organisation's applies |

`fn_church_may(church, freedom)` answers this; editors check it before
saving.

## Admin tools

Home → Admin panel opens the Admin hub (`lib/admin/admin_screens.dart`),
which shows each person what they look after (`my_admin_roles`):

| Who | Sees |
| --- | --- |
| Church admin | What your church uses (modules), Teams (its departments, groups and cells; [teams.md](teams.md)), Leadership (its leaders, titles and team officers; [leadership.md](leadership.md#in-the-app)), and People ([membership.md](membership.md#in-the-app)): registering members without the app and children, transfers, suspending, unverifying, requests to join, "Is this you?" claims, and the members, where they make members admins or stop them being one (`church_people`, `decide_membership`, `decide_link`, `set_church_admin`) |
| Organisation admin (denomination, independent church or ministry HQ) | Teams and ministries at every level ([teams.md](teams.md)); leadership at every level and its titles; its own churches to verify (`pending_church_requests`, `decide_church`), settings for all its churches, and its admins, where it adds or removes admins (`organisation_admins`, `appoint_organisation_admin`, `remove_organisation_admin`) |
| ChurchFleva team (any active `system_roles` assignment) | New independent churches and ministries to verify (a system role with `can_verify_churches` or `can_manage_churches`); Organisations, with their admins and who has none yet, where they appoint an organisation's admin by the email or phone that person signed in with (`organisations_overview`, `appoint_organisation_admin`); module requests that reached ChurchFleva (`platform_feature_requests`); and special modules, which they can open to an organisation (`special_features`, `grant_feature_access`). The last three need `can_manage_churches` or `can_manage_domains` |

**Who verifies a church.** Its own organisation: a denomination's admins
verify its churches, a dedicated app's organisation verifies every church in
that app, and a verified independent church's HQ verifies its branches.
ChurchFleva verifies only the first church of a brand-new independent church
or ministry (which also verifies the organisation and makes the applicant its
admin). ChurchFleva cannot decide a denomination's churches, change its
settings or manage its churches' modules (`fn_may_decide_church`,
`fn_is_domain_admin`). A denomination with no admin yet can't verify
anything, so ChurchFleva appoints its first admin.

**A church manages its own admins.** On People, a church admin makes
another member an admin, or stops one being an admin; they stay a member.
Only members who sign in to the app can be admins (`no_login`). A church's
own admins can't remove its last admin (`last_admin`); its organisation's
admins can, for example to replace an admin who left. People also lists who
is waiting to join (with the dependants they added, decided together) and
"Is this you?" claims, showing what matched. Server checks:
`supabase/tests/church_people.sql`.

**An organisation manages its own admins.** After ChurchFleva appoints the
first admin, the organisation's admins add and remove each other (screen:
*KLPT admins*, from the hub). They can't remove the last admin, so the
organisation always has someone to verify its churches (`last_admin`).
ChurchFleva can add or remove any organisation's admins, including the last
one (to replace someone appointed by mistake); the organisation then shows
"No admin yet" on the Organisations screen. A removed admin keeps their
account and church. Every change is in the audit log
(`organisation_admin_appointed`, `organisation_admin_removed`). Server
checks: `supabase/tests/organisation_admins.sql`.

**The ChurchFleva team stands outside every church.** Staff save their name
once (the basic profile, which is how they are identified), then the app
sends them to the Admin hub instead of Find your church
(`my_onboarding_state` → `staff`); the hub is their home, with Sign out.
Organisation admins can also use the app without belonging to a church:
Home does not send them to Find your church.

## In the app

- `lib/modules/modules.dart`: `Modules.isOn(key)`; the member's church
  carries its modules (`fn_church_json` → `modules`). Unknown modules count
  as on. Home hides the quick links, create-menu items and sections of
  modules that are off.
- `ChurchModulesScreen` (church admins, from Home → Admin panel) and
  `OrganisationModulesScreen` (organisation admins).
- Adding a new module to the catalogue, or a new special module, is still
  done in the database.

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
| Church admin | What your church uses (modules) |
| Organisation admin (denomination or HQ) | Churches to verify in their organisation (`pending_church_requests`, `decide_church`), and settings for all its churches |
| ChurchFleva team (`system_roles` with `can_manage_churches` or `can_manage_domains`) | Every church to verify, module requests that reached ChurchFleva (`platform_feature_requests`), and special modules, which they can open to an organisation (`special_features`, `grant_feature_access`) |

Organisation admins and the ChurchFleva team can use the app without
belonging to a church: Home does not send them to Find your church.

## In the app

- `lib/modules/modules.dart`: `Modules.isOn(key)`; the member's church
  carries its modules (`fn_church_json` → `modules`). Unknown modules count
  as on. Home hides the quick links, create-menu items and sections of
  modules that are off.
- `ChurchModulesScreen` (church admins, from Home → Admin panel) and
  `OrganisationModulesScreen` (organisation admins).
- Adding a new module to the catalogue, or a new special module, is still
  done in the database.

# Onboarding: sign-up to complete profile

Every path into ChurchFleva, from opening the app to a complete profile:
guests, members with smartphones, Senior Pastors creating a church, members
without smartphones, children and other dependants, and how any of them later
gets their own login without losing their history.

Status: **agreed** (18 November 2026); the decisions are recorded at the end.
Builds on [membership.md](membership.md),
[roles-and-access.md](roles-and-access.md) and [app-flow.md](app-flow.md).

## Two editions, set up by the developer

The same screens serve both editions in
[product-overview.md](product-overview.md#two-editions). Which one a build is
gets set by the developer at build time, never by the end user:

| | Shared (public marketplace) | Dedicated (branded domain) |
| --- | --- | --- |
| Who | Independent churches and small denominations, across denominations in one app | One denomination's own app, e.g. KLPT, the first customer |
| Build | `--dart-define=EDITION=shared` (default) | `--dart-define=EDITION=dedicated --dart-define=DOMAIN_ID=<domain>` plus the denomination's flavour (bundle ID, name, icon) |
| Denomination | Members choose it (guest, Find your church, Register a church) | Fixed by the build; never asked |
| Labels and options | From each domain's data | From the one domain's data |

Nothing in the flow is specific to one denomination. What differs between
denominations comes from their domain data: the filter level and its name
(KLPT "Province", TAG "Region"), whether churches can be branches and what the
two kinds are called (KLPT "Parish" and "Branch"), guest access, and the
suggested departments and groups for a new church.

## The core rule: one person, one record

Every human the church knows about is **one row in `users`**, whether or not
they have a login. A login is something attached to a person record, not the
record itself.

| How a record is born | Who creates it | Login | Example |
| --- | --- | --- | --- |
| Self sign-up | The person, in the app | Yes, from the start | A youth member signs up on her phone |
| Registered by the church | Church admin (or another role allowed to) | None yet | An elder with a feature phone |
| Added as a dependant | A parent or guardian, in their own profile | None yet | A 9-year-old child |

**Linking** means attaching a new login to an existing record. It never
creates a second record, so attendance, giving, family, cell and evangelism
history stay attached to the same person. The record's `users.id` never
changes; the login is stored in `users.auth_user_id`.

This one rule covers three of the scenarios below: a non-smartphone member who
buys a phone, a child who grows up, and a spouse who was added by their partner
before joining the app.

## Entry

```mermaid
flowchart TD
  A[Splash] --> B[Language: English / Kiswahili]
  B --> C{Welcome}
  C -->|Sign in| D[Sign in: phone or email + password, Google, Apple]
  C -->|Create account| E[Create account]
  C -->|Browse as guest| G[Guest: choose domain]
  D --> H{Has a church?}
  H -->|Verified| HOME[Home]
  H -->|Pending| P[Waiting for approval]
  H -->|None| J[Find your church]
```

The language screen shows only on first launch (device language preselected
if it is English or Kiswahili). Sign-in restores language and theme from the
profile on any new device.

## Scenario 1: guest

1. **Browse as guest** goes straight to a **list of churches** that welcome
   guests. In the shared app each church shows its denomination, and
   denomination is a filter like location (All, KLPT, TAG, ...); a dedicated
   app only lists its own churches.
2. **Narrow it down**: search, filter by location, Near me, or switch to the
   map (see [Location](#location)).
3. **Guest home** for that church: public sermons, Word of the Day, news and
   events as the church allows (`allow_guest_*`). A banner keeps offering
   **Create account**. The guest can switch church at any time.
4. After a finished sermon, the salvation prompt: "I want to know more" asks
   for name and phone and creates a follow-up for the church's evangelism
   team.

Technically a guest uses a **Supabase anonymous session**, recorded in
`guest_profiles` and `church_guest_visits`. When the guest creates an
account, the same auth user is upgraded (phone or email added to it), so the
visit history carries over and `guest_profiles.upgraded_to_user_id` is set.

## Scenario 2: new member with a smartphone

```mermaid
flowchart TD
  S[Create account] --> O[Verify phone or email with a one-time code]
  O --> B[Basic profile: three official names and gender; date of birth and photo optional]
  B --> M{Matching church record found?}
  M -->|Yes, this is me| L[Claim that record: Scenario 5]
  M -->|No / not me| J[Find your church]
  J -->|Found| R[Request to join]
  J -->|Not listed| CC[Create church: Scenario 3]
  R --> P[Waiting for approval]
  P -->|Approved| W[Welcome to the church]
  P -->|Declined| J
  W --> CP[Complete profile, 5 steps]
  CP --> HOME[Home]
```

1. **Create account**: phone (+255 by default) or email, plus a password; or
   Google or Apple. A one-time code verifies the phone or email **once**.
2. **Basic profile**: first, middle and surname (official) and gender are
   required; display name is prefilled. **Date of birth and photo are
   optional.** Date of birth has a "Who can see this" control with the four
   privacy levels (see [Privacy](#privacy-on-the-basic-profile)); if it is
   skipped, the age group is asked instead so age statistics still work. This
   is everything needed to match and to approve a member; nothing else is
   asked until the church approves them.
3. **Record check** (automatic, invisible when nothing matches): the app asks
   the server whether a church already holds a record for this person (see
   [Matching](#matching-and-linking)). If it does, the user sees "We found a
   record at KLPT Boko that may be you" and can claim it or say it is not them.
4. **Find your church**: search by name, filter by level (Province), Near me
   on a map, or scan the church's QR code. Results show distance and the
   verified badge.
5. **Request to join**. Membership becomes `unverified`; approvers are
   notified. The member waits on a **Pending** screen ("A leader at KLPT Boko
   will confirm you shortly") with guest-level content available. Approval
   switches the app live, without a restart.
6. **Declined**: the reason is shown with "Try another church" and "Contact
   the church".
7. **Approved**: a welcome screen, then **Complete profile**. Its Church step
   now lists the cells, groups and departments **of the church just joined**.
   Profile completion can be skipped and resumed from Home.

## Scenario 3: registering a church (Senior Pastor or delegate)

Two ways in: **"Registering your church? Start here"** on the sign-in screen
(after the basic profile it goes straight to registration), or **"Church not
listed?"** on Find your church.

1. **Who are you?** "I am the Senior Pastor" (register directly) or "The
   Senior Pastor authorised me" (register on their behalf). The title follows
   the organisation's words, e.g. "Bishop" (docs/org-structure.md).
2. **What are you registering?** (shared edition only): a church in a
   denomination, an independent church (one location, or a main church with
   branches) or a ministry. An independent church or ministry becomes a new
   organisation with a starting set of levels, verified by the ChurchFleva
   team.
3. **Church details, essentials only**: official name, denomination (shared
   edition, churches in a denomination only), the filter-level unit when the
   organisation has one (KLPT: Province), and, where churches can be
   branches, whether it is a main church or a branch. In a denomination the
   person names the main church it is under (KLPT: Parish or Branch); in an
   independent church a branch belongs to its main church automatically.
4. **Delegate only**: the Senior Pastor's names and phone, and the delegate's
   own position in the church (Secretary, Elder, Administrator, ...). We may
   contact the pastor to confirm.
5. **Review and submit**, "usually 24 to 48 hours". The church is created as
   `pending_verification` and is reviewed by **its own organisation's
   admins**: the denomination's (for example KLPT's bishop and HQ), the
   dedicated app's organisation, or a verified independent church's HQ for
   its branches. ChurchFleva reviews only the first church of a **new**
   independent church or ministry, and never decides a denomination's
   churches. A denomination with no admin yet can't review its churches, so
   ChurchFleva appoints its first admin (Admin hub → Organisations); its
   churches wait until then. The creator becomes the church's first admin in
   a pending state.
6. **Church setup** while pending: address and contact, map pin, service
   times, About, and the first cells, departments and groups (with the
   denomination's suggested names one tap away). Members can already ask to
   join. On verification the church gets the badge, the trial starts (see
   [billing.md](billing.md)), and pending join requests can be approved.

## Scenario 4: member without a smartphone

Registered from the admin panel (**Members → Add member without the app**) by
anyone holding the **register members** permission: the church admin and cell
leaders by default, plus any other role the church grants it to. Cell leaders
register into their own cell. Every entry is visible to the church admin and
written to the audit log. (Parents adding their own children is separate and
needs no permission; see Scenario 6.)

- Three official names, date of birth, gender, phone if they have any phone
  (a feature phone still helps matching), cell, family, and optional photo.
- A `users` row is created with `is_manual_member = true` and no login, plus a
  `verified` membership (the church registered them, so no approval step).
- They count in every report and attendance (manual counts and QR on paper),
  receive SMS announcements if they have a phone, and are not billed.

## Scenario 5: a record gets its own login

This covers a non-smartphone member who buys a phone, a child who grows up,
and an adult added by a relative. They sign up exactly like Scenario 2. The
check runs as soon as they enter their full official names in the basic
profile:

1. **Names trigger the search.** The server looks for records with no login
   whose three official names match, and returns them **masked**: first name,
   surname initial and church only ("Grace M., KLPT Boko"). If several match,
   all are listed, plus "None of these".
2. **This is me?** The user picks one and answers a check the name alone
   cannot pass: the date of birth when the record has one, otherwise the last
   four digits of the phone on record. A record with neither goes to the
   approver with a "no extra check" warning. This step stops someone from
   claiming a record just by knowing a name.
3. **Partial link.** The login is attached to the record **provisionally**
   (`account_link_requests.status = pending`). The user sees a pending screen
   ("Your church will confirm it's you") and can browse that church's guest
   content. Until approval they **cannot see the record's data**: no family,
   children, attendance or giving, only what they typed themselves.
4. **Approval** by the church admin, or, for a child's record, by one of the
   child's guardians or the church admin (see
   [Children](#scenario-6-children-and-other-dependants)). The request shows
   which checks matched.
5. **Approved: full link.** `auth_user_id` is set, `is_manual_member` is
   cleared, and the user lands in Complete profile with their existing data
   prefilled. Membership, family and history are untouched.
6. **Rejected: link removed.** "We couldn't confirm this record. Please
   contact your church admin." The user continues as a new member, and the
   admin can still link the two later from the admin panel.

"None of these / Not me, continue as new member" is always available, so a
wrong match never blocks anyone.

## Scenario 6: children and other dependants

Added by a parent or guardian in **Complete profile → Family**, or by a church
admin:

- Each child is a **person record** (Scenario "Added as a dependant"): three
  names, date of birth, gender, relationship, and optionally a phone. Not just
  a name string, so children appear in Sunday school, age-group statistics,
  birthdays and attendance.
- The guardian is stored on the record, and the child belongs to the same
  church as the guardian. A child added by a **verified** member is verified
  with them; one added by a pending member waits for the same approval.
- Both parents can be guardians. Either can edit the child's details.

**When the child gets a phone**, they can log in at any age; it is a church
app. They follow Scenario 5: their names find the record their parent created,
and the partial link is approved by **a guardian or the church admin**,
whoever confirms first. After linking the guardian keeps the family
relationship and can still help with the child's profile; the child's own
privacy choices apply like any member's.

## Scenario 7: family members who are already on the app

Adding a spouse or adult child who already has an account must not create a
duplicate:

1. **Add family member → Find them**: by phone number or public ID
   (`CF-XXXX`), within the same church.
2. Found: they get a request ("Neema added you as her husband in the
   Mwakalinga family") and accept or decline. Accepted links use their
   existing record.
3. Not found: add them as a dependant-style record with their phone. When they
   later sign up with that phone, Scenario 5 matches them strongly.

## Scenario 8: returning users and changes

| Situation | What happens |
| --- | --- |
| New device | Sign in, preferences restored, Home |
| Forgot password | One-time code to the verified phone or email, then a new password |
| Changed phone number | Signed in: verify the new number in Settings. Lost access entirely: the church admin re-links the record to a new login (audited) |
| Member of a church that is still pending verification | Can join and wait; notified when the church is verified |
| Wants to move church | Transfer, not re-registration. See [membership.md](membership.md#member-transfer) |

## Location

Location works like a ride-hailing app (Bolt): **search a place, or use GPS,
then a map pin**, instead of picking from country, region and district
lists. It scales to any country without maintaining place lists.

- **Finding churches**: "Search area" (type a place, e.g. Mbezi Beach) shows
  churches within 50 km, nearest first; **Near me** does the same from the
  phone's GPS. Results show distances, and a **List / Map** switch shows
  churches as pins.
- **Registering a church** requires its location: search the area, move the
  map until the fixed pin sits on the building (or "Use my location"), and
  the **address under the pin** fills in the church's street, area and city
  (still editable). Church setup shows the pin and lets the admin move it.
- **Area filters later**: regions and districts can be derived from the pin
  on the server (PostGIS point-in-polygon against official boundaries) for
  statistics and leadership reports, without asking users.
- **Services** (`lib/onboarding/place_search.dart`, `lib/app/config.dart`):
  maps use `flutter_map`; place search and address lookup use Photon
  (OpenStreetMap data, no key). Both public servers are for development
  only. Production needs a tile provider (MapTiler, Stadia, Mapbox) via
  `--dart-define=MAP_TILE_URL=...`, and either a self-hosted Photon
  (`PLACE_SEARCH_URL`) or a paid search provider (Google Places, Mapbox)
  behind the same `PlaceSearchService` interface. GPS uses `geolocator`.

## Privacy on the basic profile

Personal fields use the four levels from
[profiles-and-privacy.md](profiles-and-privacy.md#privacy-per-field). The
basic profile shows the control next to date of birth, phone and email:

| Shown as | Level | Who sees it |
| --- | --- | --- |
| Only me | `private` | Only the member |
| Pastor and leaders | `leaders` | The Senior Pastor, church admins and leaders |
| Church members | `members` | Verified members of the same local church |
| Everyone | `public` | Anyone, including guests |

Date of birth defaults to **Only me**. Birthday greetings and the Home
birthday card only show what the member's choice allows. Matching runs on the
server and is not affected by these settings.

## Matching and linking

The server compares a new sign-up with records **that have no login yet**
(manual members, dependants) and returns masked candidates.

| Signal | Used for |
| --- | --- |
| Exact three official names | Starts the search and lists masked candidates |
| Date of birth | The check for the partial link when the record has one |
| Phone last four digits | The check when the record has no date of birth |
| Verified phone equals the phone on the record | Strongest signal; ranks that candidate first |
| Gender, church | Shown to the approver as extra checks |

Names are matched ignoring case, extra spaces and accents, so "neema  grace
mwakalinga" finds "Neema Grace Mwakalinga".

Rules:

- **A partial link always needs a person's approval** (church admin, or for a
  child's record a guardian or the church admin). Nothing links fully on its
  own.
- During a partial link the record's data stays hidden from the claimant.
- Rate limited and logged, because a match reveals that a record exists.
- Every link, rejection and admin override is written to `audit_logs`.
- A login can be attached to only one record, and a record to only one login.

## Database changes

Made in `supabase/migrations/20261119090000_onboarding_backend.sql`. The
schema before it could not support Scenarios 4 to 6:

| Problem today | Change |
| --- | --- |
| `users.id` has a foreign key to `auth.users`, so a person without a login cannot be stored | Drop `users_id_fkey`; give `users.id` its own default (`gen_random_uuid()`); make `auth_user_id` the unique link to the login. Backfill `auth_user_id = id` for existing rows. Update RLS to resolve the current person through `auth_user_id` (one helper function). |
| `fn_on_auth_user_created` always inserts a `users` row and its linking branch can never match | Stop creating the row in the trigger. The app creates it explicitly after the record check (`create_my_profile`), or attaches the login to a claimed record (`approve_link`). |
| `family_members` keys on `(family_id, full_name)` and stores children as a name only | Add an `id`; require a `user_id` (every family member is a person record); keep `relationship_type`; add `is_guardian`. |
| Nothing tracks who created a record or manages a dependant | Add `users.record_source` (`self`, `church`, `guardian`), `created_by`, and a `guardians` link (guardian ↔ dependant). |
| Nothing tracks claim requests | New `account_link_requests`: record, login, matched signals, confirmer, status, decided by and when, reason. |
| Church creation details (who asked, on whose behalf) have nowhere to go | New `church_creation_requests`: applicant, is Senior Pastor, pastor's names and phone, church draft, status, reviewer. |
| Guest upgrade | Use Supabase anonymous sign-in for guests and upgrade the same auth user on sign-up. (Not done yet: guests browse with the public key.) |
| Most tables had no row level security, so the public key could read and change them | RLS on every table. Reference data and churches are readable by anyone; people read only their own rows; every write goes through the functions below. |

Then `supabase/migrations/20261120090000_profile_privacy_home_photo.sql`:

| Change | Why |
| --- | --- |
| Privacy level `senior_pastor` (id 5) | Separates "Senior Pastor only" from "Leaders"; see docs/profiles-and-privacy.md |
| `users.home_latitude`, `home_longitude`, `home_area`, `home_region` | "Where you live" is picked on the map like a church's location, not typed |
| `user_contact_methods` (phone or email, in order) | More than one phone number or email; the login's own stay on `users` |
| `fn_church_json` returns `photo_url` | Church lists show the church's photo (cover image, else logo), or initials |
| `save_my_profile` saves the home pin and `contact_methods` | Otherwise unchanged |

Then `supabase/migrations/20261121090000_organisations_levels_vocabulary.sql`
(see docs/org-structure.md):

| Change | Why |
| --- | --- |
| `domains.kind` (`denomination`, `independent_church`, `ministry`) and `created_by` | Independent churches and ministries, not only denominations |
| `org_levels.level_type` (`headquarters`, `regional`, `local_church`, `fellowship`), filled in by a trigger when missing | Different names, same meaning |
| `org_terms` and `fn_terms` | Each organisation's (and church's) own words, e.g. Zone for cell |
| `submit_church` takes `organisation: {kind, has_branches}` instead of a domain; `fn_create_organisation` makes it with starting levels; a church with no level to pick sits under the headquarters | Registering an independent church or ministry |
| `decide_church`: approving the first church of a new organisation verifies it and makes the applicant its admin | No denomination admin exists for a new organisation |
| `list_domains` and `fn_church_json` return the kind, the words, and whether there is a filter level | Find church labels and a dedicated app for an independent church |

## Backend functions

The app never writes onboarding tables directly. It calls these database
functions (through `SupabaseOnboardingRepository`), and each one checks who
is calling:

| Function | Who | Does |
| --- | --- | --- |
| `list_domains`, `list_filter_units`, `search_churches`, `get_church`, `setup_suggestions` | Anyone | Denominations with their labels, filter units, church search (name, unit, distance) and one church with its cells, groups and departments |
| `my_onboarding_state` | Signed in | Profile, membership, claim and church request, so any device resumes at the right step |
| `create_my_profile` | Signed in | The basic profile as the person's own record (also "continue as a new member") |
| `find_record_candidates`, `claim_record` | Signed in | Masked matches and the partial link; 20 searches an hour, 5 wrong answers a day |
| `request_to_join`, `submit_church`, `save_church_setup`, `save_my_profile`, `church_families` | Signed in | Joining, registering and setting up a church, Complete profile, families of one's church |
| `decide_membership`, `decide_link` | Church admin (or guardian, for a child's link) | Approve or decline, from Admin → People (`church_people`); written to `audit_logs` |
| `decide_church` | The organisation's own admins; for a new independent church or ministry, ChurchFleva (a system role that can verify churches) | Verify or reject a church |

Until the admin screens exist, approvals are made by calling the `decide_*`
functions as an admin (or from the Supabase SQL editor).

### Trying it locally

`supabase start` runs the backend in Docker; `supabase db reset` applies the
migrations and `supabase/seed.sql` (sample denominations, churches and
records with no login: Grace Anna Mollel, born 14 March 1990, and her son
Joseph Mollel, phone ending 0777; and Victory Christian Centre, an
independent church with branches that says "Zone" and "Bishop"). The test
logins include `verifier@local.test`, the ChurchFleva team role that verifies
new independent churches and ministries, and `admin.vcc@local.test`, Victory
Christian Centre's admin. Point the app at it with
`--dart-define=SUPABASE_URL=http://127.0.0.1:54321` and the local anon key
from `supabase status`. The seed never reaches the live project.

## Screens

The member and guest screens are in `lib/onboarding/` and talk to the
backend through `OnboardingRepository`. Real sign-ins use Supabase; the
design preview (`/onboarding` in a debug build, or a web build made with
`--dart-define=UI_PREVIEW=true`) and test accounts use sample data (see
`sample_onboarding_repository.dart`), where "Preview only" panels simulate
approvals and rejections.

| Screen | Status |
| --- | --- |
| Splash, Language, Sign in, Create account, one-time code, Forgot password | Built (`lib/widgets/authentication.dart`); sign-up now continues to Basic profile, guest to the domain picker |
| Basic profile | Built (`basic_profile_screen.dart`) |
| "Is this you?" and the partial-link check | Built (`record_check_screen.dart`) |
| Link waiting / connected / not confirmed | Built (`status_screens.dart`) |
| Find your church (search, level filter, Near me, church code) | Built (`find_church_screen.dart`). GPS and camera QR scanning come with the mobile build |
| Request sent / Declined / Welcome | Built (`status_screens.dart`) |
| Create church (Senior Pastor or delegate), submitted / verified / rejected | Built (`create_church_screen.dart`, `status_screens.dart`) |
| Church setup (location, services, about, cells, departments, groups) | Built (`church_setup_screen.dart`) |
| Edition (shared or dedicated) | `lib/app/edition.dart`, set with `--dart-define`; the preview launcher can switch it |
| Guest: choose domain, choose church, guest home | Built (`guest_domain_screen.dart`, `find_church_screen.dart`, `lib/routes/guest_home_route.dart`) |
| Complete profile | Exists; now receives the joined church's cells, groups and departments and the basic-profile names |
| Admin: add member without the app, add dependant, approve members and links, review church requests | Not built yet |
| Supabase `OnboardingRepository` and the schema changes above | Built (`supabase_onboarding_repository.dart`, the migration above). Status screens check for approvals every 15 seconds |

## Decisions to confirm

1. **One person record per human, login optional**: decided. Every person is
   one `users` row and a login is attached later, with the schema changes
   above.
2. **Who can register members without the app**: decided. A **register
   members** permission, held by the church admin and cell leaders by default
   and grantable to any other role. Entries are visible to the church admin and
   audited. Parents can always register their own children without it.
3. **Children's logins**: decided. No age limit; a child with a phone can log
   in. Linking a child's record is approved by a guardian or the church admin.
4. **Link confirmation**: decided. Names start the match, "This is me" plus a
   check (date of birth, or phone last four digits) creates a partial link, and
   a church admin (or a guardian, for a child's record) approves it.
5. **Who verifies new churches**: decided. The domain admin, or anyone the
   domain admin grants the verify churches permission; the system admin only
   for a domain with no admin.
6. **Profile timing**: decided. Basic profile before Find your church (names
   and gender required; date of birth and photo optional, date of birth with a
   visibility control); the full five-step profile after approval.

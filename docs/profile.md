# Profile

A person's page, in the style of a social profile: who they are, the roles
they hold at every level, and their place in the church. Route
`/directory/person?id=…`; app: `lib/directory/person_screen.dart`; server:
`directory_person` (`supabase/migrations/20261202090000_profile.sql`),
checks in `supabase/tests/profile.sql`.

## Layout

| Part | Shows |
| --- | --- |
| Header | A band in the church's colour with their photo (or initials), name, @username, their church with a verified-member badge, and their bio. Their current roles as highlights ("Elder · KLPT Bethelehemu Boko"). Counts: member since, roles, teams. |
| Actions | Someone else: **Call**, **WhatsApp**, **Email** (only what they share). Yourself: **Edit profile** (the profile form) and **Who sees my details**. |
| About | Birthday, marital status and wedding anniversary, where they live, work, education, spiritual gifts, skills and talents, hobbies, social media and contact details. A line says how many details are private. |
| Leadership | Current roles grouped by level (National, Province, Church) and then teams, each opening that level, church or team; then past roles with their years. |
| Church | Their church and since when, the teams they lead and belong to, and their family (tap someone to open their profile). |

## Where it opens from

Every list of people: a church's members (Directory), leaders on every
level and church page, team members, family members, the Leadership
screen, leadership history, and an admin's member page (**View profile**).
Home's **Profile** opens your own (or the profile form, if you have none
yet).

## Who sees what

Who may open a profile, and the details shown, are decided on the server
(docs/directory.md, "Who sees what"). Each detail from the profile form
follows its owner's setting for that field (`user_privacy_settings`; no
setting means `members`):

| Field | Covers |
| --- | --- |
| `phone`, `email` | Call, WhatsApp, Email and the contact details |
| `date_of_birth` | Birthday (day and month only) |
| `address` | Where they live |
| `marital_status`, `anniversary` | Marital status; wedding anniversary (day and month) |
| `employment` | Work |
| `education` | Education |
| `spiritual_gifts` | Spiritual gifts |
| `skills_hobbies` | Skills, talents and hobbies |
| `social_links` | Social media |
| `family` | Family |

A detail the viewer may not see is never sent; it is counted in `hidden`.
Roles, church and teams are public within the organisation, like the
Directory.

## Sample

`supabase/sample_live_profiles.sql` fills in bios, marriage, work,
education, gifts, skills and hobbies for several sample people. Peter Swai
keeps his work and marriage private; Baraka Minja and Bishop Gideon share
theirs with everyone.

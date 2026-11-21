# Directory

Who leads, who belongs, and where the churches are. Reached from Home's
Directory card, the Directory tab, or the drawer. The `directory` module turns
it on or off per church ([modules.md](modules.md)).

The old KLPT app split this across separate screens: HQ leaders, state
leaders, a church's leaders in six tabs (pastors, departments, groups, cells,
families), a church list, and a filtered user list. Here it is one screen with
three tabs, and every level of the organisation uses the same page.

## Screens

| Screen | Route | Shows |
| --- | --- | --- |
| Directory | `/directory` | Three tabs. **Leaders:** your church's leaders grouped as Pastors, Elders, Deacons and Officers; its departments, groups and cells with their leaders (cells also show when they meet); then the levels above your church. **Members:** your church's verified members, A to Z, with their titles, and a search by name or title. **Churches:** your organisation from the top: its leaders and each level below, with how many churches it holds. |
| Level or church | `/directory/unit?id=…` | The path from the top (tap to go up), the node's leaders, then either the levels or churches below it (each church with its Senior Pastor and town), or, for a church, its page: verified badge, members, address, service times, about, **Call / Map / Email / Website**, leaders, departments, groups and cells, and **Request to join** for someone with no church. |
| Members | `/directory/members?church=…` | A church's member list, from its page, for its own members and admins. |
| Search | `/directory/search` (`?q=…` to start with a query) | One box above the tabs. Churches (your own first), places in the tree, leaders and the people of your church; see "Search" below. |
| Person | `/directory/person?id=…` (see [profile.md](profile.md)) | Name, titles (tap one to open that level or church), church, **Call / WhatsApp / Email**, phone, email, birthday (day and month only), where they live, social media, what they lead and belong to, their past roles, and their family. A line says how many details are private instead of listing each one. |

Someone with no church starts on the Churches tab. The Leaders and Members
tabs point them to Find your church.

## Who sees what

Enforced in the database (`supabase/migrations/20261127090000_directory.sql`).
A detail the viewer may not see is never sent to the app.

- **Levels above a church show leaders, never a member list.**
- **The tree, church pages and leaders** are open to anyone signed in. Unverified churches are hidden, except from their own members and admins.
- **A church's member list** is for its verified members and its admins (and its organisation's admins).
- **A profile** opens for the person themselves, for members and admins of their church, and for anyone signed in if the person is a leader (a title, or leading a department, group or cell). Leaders are public figures in their organisation, but their details still follow their privacy settings.
- **Each detail** follows its owner's setting for that field ([profiles-and-privacy.md](profiles-and-privacy.md)). With no setting, it is `members`:

| Setting | Who sees it |
| --- | --- |
| `public` | Anyone signed in |
| `members` | Verified members and admins of the person's church, and its organisation's admins |
| `leaders` | That church's admins and leaders, and its organisation's admins |
| `senior_pastor` | That church's Senior Pastor: whoever holds the organisation's first "Pastoral — positions" title there |
| `private` | Only the person |

Phone and WhatsApp follow `phone`; birthday follows `date_of_birth`; where
they live follows `address`; social media follows `social_links`; family
follows `family`. Where a cell meets is somebody's home, so only members see
it. What departments, groups and cells someone belongs to shows only within
their own church.

## Search

The box at the top of the Directory searches the viewer's organisation
(someone with no organisation yet searches every organisation, to find a
church). Every word must appear, in any order, so "mollel grace" finds Grace
Anna Mollel. At least two letters; matches that start with the first word
come first.

| Group | Matches on | Who appears |
| --- | --- | --- |
| Churches | Name, town, area, region | Verified churches, and an unverified one only for its own members and admins. Your church comes first. |
| Places | Name of a level above a church | Active units (a province, the national office). |
| Leaders | Name, title and where they serve ("pastor boko", "bishop dar") | Anyone holding a title; one row per person with their highest title and "+n more". Leaders of unverified churches are left out. |
| In your church | Name | Your church's verified members with no title, for its verified members and admins only. People of other churches appear only if they hold a title. |

Server: `directory_search(p_query)` with helpers `fn_matches_all` and
`fn_may_see_church` (`20261209090000_directory_search.sql`). Checks:
`supabase/tests/directory_search.sql` (a Boko member, a Kinondoni member,
and someone with no church).

## Backend

| Function | Does |
| --- | --- |
| `directory_home()` | The caller's church, their organisation's top unit, and whether they may see members |
| `directory_unit(p_unit)` | One node: path, leaders, children with church counts and Senior Pastors, or a church's page, departments, groups and cells |
| `directory_members(p_church, p_search)` | A church's verified members with their titles there |
| `directory_person(p_person)` | A profile with only the visible details, and `hidden`, the number left out |
| `directory_search(p_query)` | Churches, places, leaders and your church's people matching every word (see "Search") |
| `directory_leaders(p_unit, p_category)` | Current leaders of one kind (`pastoral_position`, `elder`, `deacon`, `oversight_episcopal`, `administrative`) at a unit and everywhere below it, with where they serve. Unverified churches are left out. |

`directory_unit` also returns the unit's `latitude` and `longitude`, and
each child's, from `org_units` (`20261208090000_directory_more.sql`).

### Distance and lists by kind

- A list of churches has **Nearest first**: the phone's position (asked for only then) sorts the churches by straight-line distance and shows "2.4 km away". Churches without a place on the map come last. Location off or refused: the app says so and keeps the order.
- Pages above a church have **Everyone across …** chips (Bishops, Pastors, Elders, Deacons, Officers). Each opens `/directory/leaders?unit=…&kind=…`: the leaders grouped by where they serve, with a search by name or place and chips to switch kind.

Leaders come from `leadership_assignments` and `leadership_titles`
([leadership.md](leadership.md)), plus department, group and cell leaders.
They are managed from Admin → Leadership, or **Manage leadership** on a
page the viewer may manage (`can_manage_leaders`).
Helpers: `fn_may_see`, `fn_is_church_member`, `fn_is_church_leader`,
`fn_is_senior_pastor`, `fn_is_leader`, `fn_unit_leaders`.

Server checks: `supabase/tests/directory_more.sql` (coordinates and lists by
kind) and `supabase/tests/directory.sql` (a member, the church admin, a
member of another church, someone with no church, and someone not signed in).

## Not yet

- Photos: the app shows initials until people add a photo.
- A map view, and road distance or directions inside the app.
- Follow and Message on a profile wait for Community and Chat.

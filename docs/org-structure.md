# Org structure engine

Each domain (organisation) defines its own org levels. Content, statistics, SMS
sender names, roles and admin panels all follow that structure automatically.
The engine is fully data-driven, so a new organisation's structure needs no
code change.

## Kinds of organisation

A domain is one of three kinds (`domains.kind`). All three get the same
flexibility: their own levels, names, words, church statuses and settings.

| Kind | Example | Verified by |
| --- | --- | --- |
| `denomination` | KLPT, TAG | Its churches are verified by the denomination's admin |
| `independent_church` | One big church with branches, or a single church | The ChurchFleva team verifies its first church, which also verifies the organisation and makes the applicant its admin |
| `ministry` | An outreach, fellowship or media ministry | As for an independent church |

The shared app lists all three. A dedicated app is locked to one domain of any
kind (`DOMAIN_ID`), so a big independent church can have its own branded app
just like a denomination.

## What a level means

Organisations name and number their levels differently, but every level has
one of four fixed meanings (`org_levels.level_type`). The names drive what
people see; the meanings drive what the app does (where members register,
what Find church filters by, how statistics roll up, and comparisons across
organisations).

| Meaning | How many | Names organisations use |
| --- | --- | --- |
| `headquarters` | Exactly one, the top | National, General Council, Headquarters, Ministry |
| `regional` | Zero or more, in order | Region, Province, Diocese, District, Section, Zone |
| `local_church` | Exactly one | Church, Parish, Assembly, Local church, Campus, Centre |
| `fellowship` | Zero or more, below the church | Cell, Zone, Home group, Jumuiya |

The same word can mean different things: EAGT's "Zone" is regional, while an
independent church's "Zone" is its fellowship level. A level added without a
meaning gets one from what is already marked (trigger `fn_fill_level_types`).

A new independent church or ministry starts from one of these shapes, which
its admin can rename or extend later:

| Registering | Starting levels |
| --- | --- |
| Independent church, one location | Church |
| Independent church with branches | Headquarters > Church, with Main church and Branch statuses |
| Ministry | Ministry > Centre |

## Each organisation's own words

Everyday words differ too: not everyone says "cell" (Zone, Jumuiya, Home
group) or "Senior Pastor" (Bishop, Overseer). The app never writes these
words directly; it asks the vocabulary in use (`lib/onboarding/vocabulary.dart`).

- Terms: `church`, `branch`, `cell`, `group`, `department`, `member`,
  `senior_pastor`, `pastor`, `elder`.
- Defaults live in the app, in English and Kiswahili, singular and plural.
- An organisation overrides a term with a row in `org_terms`; a church's own
  row overrides its organisation's.
- One source of truth with the levels: the fellowship level's name is the
  cell term, and the local church level's name is the church term, unless a
  row says otherwise.
- Kiswahili also stores the "your" form (`sw_your`), because it agrees with
  the noun: *seli yako*, *kikundi chako*. Without it the app uses "yako".

`fn_terms(domain, church)` returns the merged words; churches carry them in
`fn_church_json` (for the member's own church) and organisations in
`list_domains`.

## Examples

**KLPT (Tanzania), a denomination**

| Level | Label | Notes |
| --- | --- | --- |
| 0 (highest) | National | Executives and national committees |
| 1 | Province | Province bishop and province committees |
| 2 (local church) | Church | Parish (well established) or Branch (depends on a Parish). Senior pastor, elders, departments |
| 3 (lowest) | Cell | Cell leader and members (home gatherings) |

**TAG**

| Level | Label |
| --- | --- |
| 0 | National |
| 1 | Region |
| 2 | Province |
| 3 | Section |
| 4 (local church) | Local church |
| 5 (lowest) | Zone |

## Defining levels

A domain admin creates levels in order. Level `0` is always the highest
(national or root), and the number grows going down. A higher `level_num` is
subordinate to a lower one. The ordering decides who can see and approve what.

| Field | Meaning |
| --- | --- |
| `level_num` | Integer position, `0` = highest. Unique per domain. |
| `label` | Custom name ("Province", "Diocese", "Section"). |
| `is_local_church_level` | Marks the level where individual churches and their members live. Exactly one per domain. |
| `is_lowest_level` | Marks the leaf level (cells, zones). |
| `parent_level_num` | The level directly above. Used to walk the hierarchy. |
| `sms_provider_id` | Optional per-level SMS override (FK to `sms_providers`). |

```sql
-- KLPT domain levels
(0, 'National', is_local=false, is_lowest=false)
(1, 'Province', is_local=false, is_lowest=false)
(2, 'Church',   is_local=true,  is_lowest=false)
(3, 'Cell',     is_local=false, is_lowest=true)
```

Rules:

- Levels between `0` and the local church level are administrative (Region, Province, Section and so on).
- Levels above the local church have **no individual member registration**. They are organisational nodes with admin roles and content only.
- The hierarchy uses self-referencing `parent_id` UUID foreign keys and is walked with recursive CTEs (see [data-model.md](data-model.md#org-hierarchy-via-self-referencing-foreign-keys)).

## What each level owns

| Area | Behaviour |
| --- | --- |
| Statistics | Member counts, attendance, evangelism, engagement for the level, aggregated from every level below. |
| Content publishing | Sermons, news, events, WOD and announcements start at a level and broadcast to it. Publishing upward needs approval. |
| SMS sender identity | Each level has its own sender name ("KLPT National", "Province Dar", "City Church"). The domain admin sets the domain provider, and level admins can override it for their level. |
| Admin panel | A level admin manages roles, members and content for their level without seeing other branches. |
| Leadership | A top leadership body plus departments, groups and committees. See [leadership.md](leadership.md). |
| Evangelism programmes | Programmes at a level receive conversions from lower levels. The domain admin can override the platform's evangelism categories. |

## Local church configuration: statuses and parent churches

These are two **independent, optional** features. Both are off by default, and
the domain admin turns each on separately in Domain Settings → Local Church
Configuration. Any combination is valid.

### Feature 1: church statuses

- Off by default. When it is off, all local churches are equal.
- When it is enabled, the domain admin defines **at least two** statuses, each with a label, description, colour and sort order. Examples: Parish / Branch; Cathedral / Station / Outreach; Main church / Satellite / Plant.
- The status becomes a **required** field on every local church. A church without one is flagged incomplete. Existing churches start with no status until the admin sets one.
- Renaming a status updates every church that uses it. A status cannot be deleted while any church uses it.
- Disabling the feature hides the labels without deleting them, and re-enabling restores them.
- The status is set from Church profile → Edit → Status by the domain admin or church admin. It shows as a badge in the church directory, on the member's church profile and in admin dashboards. Every change is audited.

### Feature 2: parent church

- Off by default. When it is off, every local church sits directly under its province or section.
- When it is enabled, any church can **optionally** have one parent church (from a searchable dropdown of domain churches).
- A church has at most one parent but can parent many. It cannot be its own parent, and circular parenting is blocked.
- The domain admin can change or remove a parent at any time. Changes are audited.

What parenting enables (each item is configurable per domain):

- **Statistics:** the parent's admin can see the child church's statistics.
- **Content inheritance:** the child can receive Sermons, WOD, News, Events and Library from the parent. The domain chooses which types can be inherited, then each child church admin toggles each type on or off. Inherited items show "From [parent name]". They add to the child's own content and never replace it. If both churches publish for the same date or topic, the child's item wins.
- **Pastoral oversight:** the parent's admin is notified about child activity, such as new members or attendance drops.

### Combining the two

| Status | Parent | When to use it | Example |
| --- | --- | --- | --- |
| Off | Off | Flat and equal | Small denomination of fully established churches |
| On | Off | Classification for reporting only | Churches grouped by size or maturity, all reporting to their province |
| Off | On | Mentoring relationships without formal labels | Established churches mentor newer ones |
| On | On | Formal labels, some of which imply a parent | KLPT: Parish (no parent) and Branch (parent Parish required) |

When both are on, each status carries `parent_required`. Assigning a status with
`parent_required = true` makes the parent field mandatory.

```sql
-- domain_church_config (per domain)
use_church_status boolean DEFAULT false
use_parent_church boolean DEFAULT false

-- church_statuses (domain-defined)
id, domain_id, label, description, colour_hex, sort_order,
parent_required boolean DEFAULT false

-- churches (local church level)
church_status_id uuid FK → church_statuses (nullable)
parent_church_id uuid FK → churches       (nullable)
inherit_content  jsonb                    -- {sermons:true, news:true, ...}
```

## Managing the tree

Denominations reorganise: a province splits, a section moves to another
region, a church is handed to a new diocese. This is done in the app
(Admin → **KLPT structure**, or the unit's own row for a province's admins)
on the Structure screen (`/organisation/structure?domain=…&unit=…`), one
step of the tree at a time.

| Who | Can |
| --- | --- |
| The organisation's admins | Rename levels ("Province" → "Diocese", with the Swahili name); everything below. |
| A unit's admins (`org_unit_roles` categories 1–3, at the unit or above) | Add units below it, rename them, close and reopen them, and move units and churches between units they also run. |

Rules (`20261206090000_org_tree.sql`):

- A new unit goes on the level directly below its parent. Churches are not added here: they come through the church request flow.
- A unit or a church moves only under a unit at the level directly above it (`wrong_level` otherwise), so it can never move under itself. Moving needs the right to manage both where it is and where it goes; the top unit doesn't move.
- A unit closes only when nothing active is below it (`has_units`). A church isn't closed here (`is_church`): its status is its own.
- Moves are audited as `unit_moved` or `church_moved`, with the old and new parent. Memberships, teams and leaders stay with the church; leadership at the old province is not touched.
- `my_admin_roles` lists `units`: the units (not churches) someone runs in an organisation they don't administer, so the hub can offer their part of the tree.

Functions: `org_structure(p_domain, p_unit)`, `unit_move_targets`,
`rename_level`, `save_unit`, `move_unit`, `close_unit`, `reopen_unit`.
Server checks: `supabase/tests/org_tree.sql`.

Not yet: adding or removing a level, merging two units, and moving a whole
set of churches at once.

# Leadership system

Every denomination has its own words for its leaders. ChurchFleva handles this
with two layers:

1. **Platform categories:** a fixed set that cannot be renamed or deleted.
2. **Custom titles:** defined by each domain or church, each mapped to exactly one category.

The church sees "Senior Pastor". Reports see "Pastoral — positions". That
mapping is what makes unified queries possible, such as "all pastors in the
domain" or "all deacons at every church", whatever each church calls them.

Leadership titles are **not** app permission roles. See
[roles-and-access.md](roles-and-access.md).

## Layer 1: platform categories

| Category | Scope | Includes |
| --- | --- | --- |
| Oversight / Episcopal | Above the local church only | Bishop, Archbishop, Assistant Bishop, Chairman/President of a level |
| Pastoral — positions | Local church | Senior Pastor (one per church), Associate, Assistant, Reverend/Minister used as a position, Youth/Women's/Children's Pastor, Evangelist in a formal position |
| Pastoral — certified | Local church. **A credential, not a position.** | Certified Pastor without a current post, ordained but inactive, retired |
| Elders | Local church | Church Elder, Ordained, Senior/Presiding, Board Elder. Elders govern and pastors shepherd. |
| Deacons & Deaconesses | Local church | Deacon, Senior Deacon, Deaconess, Ordained Deacon. Practical service. |
| Administrative officers | **Every level**. The person can come from anywhere. | Secretaries, treasurers, administrators at church, province or national level |
| Department leaders | Every level that has departments | Committee: Chairman, Vice, Secretary, Treasurer, custom |
| Cell / zone leaders | Cell and zone | Committee: Cell Leader, Vice, Secretary, Treasurer, Zone equivalents |
| Group leaders | Groups | Committee: Chairman/Leader, Vice, Secretary, Treasurer |
| Committee leaders | Committees | Chairman, Vice, Secretary, Treasurer, plus many ordinary members |
| Others | Any | Apostle, Prophet, Evangelist without a position. A domain admin can ask the system admin for a new category if this one is used often for the same kind of role. |

A pastoral credential is tracked separately from a pastoral position. A
Certified or Retired Pastor shows in the "Certified Pastors" list, not the
"Pastoral positions" list, unless they also hold a positional title. A Province
Bishop shows in "Province leadership", not in any pastor list.

## Top leadership body: levels above the local church

Every level node above the local church (each National, Province, Region or
Section node) has one governing leadership body. This body is separate from that
level's departments and committees. It has six **fixed default positions**, and
the domain admin only chooses the title names for them:

| Position (fixed) | KLPT might call it | Others might call it | Category |
| --- | --- | --- | --- |
| Top leader | Bishop | Chairman / President / Overseer | Oversight / Episcopal |
| Deputy top leader | Assistant Bishop | Vice Chairman / Deputy President | Oversight / Episcopal |
| Secretary | Province Secretary | General / Executive Secretary | Administrative officers |
| Vice Secretary | Assistant Secretary | Deputy Secretary | Administrative officers |
| Treasurer | Province Treasurer | Finance Officer / Financial Secretary | Administrative officers |
| Vice Treasurer | Assistant Treasurer | Deputy Finance Officer | Administrative officers |

- The domain admin can add **custom positions** per level type in Domain Settings → Level configuration → [level] → Top leadership positions. Examples: Organising Secretary, PRO, Legal Advisor, Chaplain to the Bishop. Each has a name, short name and a one-or-many setting.
- A new level node automatically inherits the default and custom positions for its level type.
- Assignments are **per node**. The Bishop of Province A is not the Bishop of Province B.
- Levels above the church can also have their own departments, groups and committees, such as Province Women's Guild or National Finance Committee, each with its own committee. One person can hold roles in both: for example, Province Women's Guild Chairman and Province Secretary.

## Layer 2: custom titles

| | Domain-level titles | Church-level titles |
| --- | --- | --- |
| Created in | Domain Settings → Leadership → Titles | Church Admin → Leadership → Titles |
| Visible to | Every church and level in the domain | That church only |
| Examples | Senior Pastor, Deacon, Elder; Bishop, Province Secretary | Apostle, Prophet |
| Deleted by | Domain admin only | Church admin, if nobody holds it |

Title fields:

- **Name** and optional **short name** ("Sr. Pastor").
- **Platform category** (required).
- **Level scope:** `church` | `province` | `national` | `any`. This stops Bishop from being assigned at church level.
- **Singular per unit:** whether one person can hold it in a unit at a time. Committee titles are singular. Elder and Deacon are not.
- **Unit context:** church | level | department | group | cell.
- **Default position:** links a title to one of the six top-leadership positions, or `null` for custom and committee titles.

```sql
leadership_titles (
  id, domain_id, church_id,           -- church_id NULL = domain-wide
  name text, short_name text,
  category text,                      -- platform category key
  level_scope text,                   -- 'church'|'province'|'national'|'any'
  is_singular_per_unit boolean,
  unit_context text,                  -- 'church'|'level'|'dept'|'group'|'cell'
  default_position text               -- 'top_leader'|'deputy'|'secretary'|'vice_secretary'
                                      -- |'treasurer'|'vice_treasurer'|NULL
)
```

## Committees: many leaders per unit

"Singular per unit" means only one person can be *Chairman* of the Women's Guild
at a time. It does **not** mean the guild has only one leader. A unit has a full
committee, and each title is a separate assignment to a different person.

| Unit | Typical titles | Singular? | Assigned by |
| --- | --- | --- | --- |
| Top leadership body | 6 defaults + custom | Yes, one per position per node | Domain admin or level admin |
| Level department, group or committee | Chairman, Vice, Secretary, Treasurer + custom | Yes | Domain admin or level admin |
| Local church | Senior Pastor, Associates, Elders, Deacons, Secretary, Treasurer, Administrator | Senior Pastor, Secretary, Treasurer: yes. Elder, Deacon: no | Church admin or domain admin |
| Department | Chairman, Vice, Secretary, Treasurer + custom | Yes | Church admin or department Chairman |
| Group | Chairman, Vice, Secretary, Treasurer + custom | Yes | Church admin or group Chairman |
| Committee | Chairman, Vice, Secretary, Treasurer, Members | Officers: yes. Members: no | Church admin or level admin |
| Cell / zone | Cell Leader, Vice, Secretary, Treasurer + custom | Yes | Church admin or Cell Leader |

## Assigning leaders

An assignment links a person to a title in a specific unit. It **never changes
the person's church membership**. One person can hold several titles in
different units at once.

### Where the person can come from

- **A. Same church.** The usual case. The admin picks from the church's verified members.
- **B. Another church in the same domain.** The admin widens the search to "Same domain". The person's home membership is unchanged. They show as "Member of [other church]" in the directory, and their own profile shows the role.
- **C. Another domain, or no account.** If they have an account in another domain, the domain admin enters their phone number and links the account with cross-domain read permission for this assignment; the system admin must approve. Without an account, the admin creates a lightweight `external_officers` record (name, phone, email). External officers get an "External" badge and **no app access** to member content. They are directory entries only.

### Allowed origins by category

| Category | Same church | Same domain | External |
| --- | --- | --- | --- |
| Pastoral — positions | ✓ | ✗ | ✗ |
| Pastoral — certified | ✓ | ✗ | ✗ |
| Elders | ✓ | ✗ | ✗ |
| Deacons & Deaconesses | ✓ | ✗ | ✗ |
| Administrative officers | ✓ | ✓ | ✓ (external officer record) |
| Oversight / Episcopal | ✓ | ✓ | ~ System admin approval |
| Department leaders | ✓ | ~ Domain admin approval | ✗ |
| Cell / zone and group leaders | ✓ | ✗ | ✗ |

### Assignment rules

- Church admins assign church-level titles. Domain or level admins assign above-church titles and can draw from any domain church or an external officer. Department and cell leaders assign titles within their own unit.
- Every assignment records who assigned it, when, `person_origin` and notes.
- Removing a title sets `removed_at`. Assignments are **never hard-deleted**, which keeps leadership history for audit and succession.
- Assigning a singular title that someone already holds asks the admin to remove or downgrade the current holder.

```sql
leadership_assignments (
  id uuid PK,
  profile_id uuid,              -- FK → profiles (NULL if external)
  external_officer_id uuid,     -- FK → external_officers (NULL if app user)
  title_id uuid FK → leadership_titles,
  unit_type text,               -- 'church'|'level'|'dept'|'group'|'cell'
  unit_id uuid,
  person_origin text,           -- 'same_church'|'same_domain'|'external'
  assigned_by uuid FK → profiles,
  assigned_at timestamptz,
  removed_at timestamptz,       -- NULL = active
  notes text,
  CONSTRAINT chk_leader_xor CHECK (
    (profile_id IS NOT NULL AND external_officer_id IS NULL) OR
    (profile_id IS NULL AND external_officer_id IS NOT NULL))
)

external_officers (id uuid PK, domain_id uuid, full_name, phone, email, notes,
                   created_by uuid FK → profiles)
```

### Worked example: Province of Dar es Salaam

Six rows with `unit_type = 'level'` and `unit_id` set to the Province Dar node:
Bishop (top leader), Assistant Bishop (deputy), Province Secretary, Asst.
Province Secretary, Province Treasurer and Asst. Province Treasurer. "Who is the
Bishop of Province Dar?" filters on `unit_id`, `default_position = 'top_leader'`
and `removed_at IS NULL`.

## In the app

Admin → **Leadership** (a church admin: their church) or **KLPT leadership**
(an organisation admin: the top of the tree, then down through each level and
church). The Directory's **Manage leadership** button opens the same screen
for a page the viewer may manage. Server functions are in
`supabase/migrations/20261128090000_leadership_management.sql`; checks in
`supabase/tests/leadership.sql`.

| Screen | Does |
| --- | --- |
| Leadership (`/leadership`, `?unit=` or `?domain=`) | Leaders now, with title, since when, and their church if not this one, or "No account". **Add leader**: pick a title, then a person (this church's members, or anyone in the organisation, as the title allows) or, for officer titles, someone without an account; a held single-holder title asks "Replace Samson Mollel?" first. **End term** (with an optional note). A church's departments, groups and cells: set or remove their leader, vice, secretary and treasurer (cells: leader only). The units below, to go down the tree. Past leaders. |
| Titles (`/leadership/titles`) | The organisation's titles, above the church and in every church, and a church's own. Add or edit: name, Swahili name, category, used above the church, one person at a time. Remove: only when nobody holds it; one held before is hidden but kept for the history. |

Who manages what:

| What | Who |
| --- | --- |
| A church's leaders and its own titles | Its church admins, and its organisation's admins |
| Leaders of a level above the church | The organisation's admins, and unit admins of that branch |
| The organisation's titles | Its admins |
| A team's vice, secretary and treasurer | The church's admins, and the team's leader |
| A team's leader | The church's admins |

Where a holder may come from follows "Allowed origins by category" above:
pastors, elders, deacons and team leaders from the church itself; officers
from anywhere in the organisation or without an account; levels above the
church from any of the organisation's churches. Cross-organisation accounts
and system-admin approval for external bishops are not built yet.

Assignments record `assigned_by`, `person_origin`, `ended_by` and
`ended_at`; every change is in the audit log (`leader_assigned`,
`leader_removed`, `leadership_title_saved`, `leadership_title_retired`,
`team_officer_set`).

## History

Every leadership change is kept, so anyone can see who led a church, a
level or a team, and when (`supabase/migrations/20261201090000_leadership_history.sql`;
checks in `supabase/tests/leadership_history.sql`).

- **Titles at a church or level** (Senior Pastor, Bishop, Elder…): ending a term, or replacing a single holder, closes the assignment with its end date; it is never deleted.
- **Teams** (departments, groups, cells): every change to the leader, vice, secretary or treasurer starts and ends a term in `team_officer_terms`. Database triggers record it, so it covers every path: naming officers, taking someone out of a team, a member leaving the church or being transferred, and closing a team. Leaders and officers who were in place when history began start their recorded term on that day.

| Where | Shows |
| --- | --- |
| **Leadership history** (`/leadership/history?unit=…`, or `?kind=…&team=…`) | For each title or role: the current holder, then everyone before them, newest first, with their dates, as a timeline. Tap a name for their profile. |
| Directory pages | **Leadership history**, for any church or level |
| Team pages | **Leadership history**, under Leaders |
| Leadership screen | **See the full history**, under Past leaders |
| A person's profile | **Past roles**: titles and team roles they held before, with the years |

Leaders are public figures in their organisation, so anyone signed in can
see the history (`unit_leadership_history`, `team_leadership_history`).
Notes left when a term ended are shown only to those who manage it.

## Directories and statistics

These work at church, province and domain scope:

- **Directories by category:** all pastors (by position), certified pastors, elders, deacons, Bishops per level, department leaders, cell leaders.
- **Statistics:** pastoral staff counts and breakdowns, elder and deacon counts with names and churches, gender breakdown per category, leadership history (who held a title and when).
- **Gap detection:** churches with no Senior Pastor, no elders or no deacons are flagged on the domain admin dashboard.

```sql
-- "All Pastors" at province or national level, whatever each church calls them
WHERE category = 'pastoral' AND unit_type = 'church' AND removed_at IS NULL
```

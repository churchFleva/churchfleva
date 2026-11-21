# Teams

Departments, groups and cells, at every level of an organisation. Server:
`supabase/migrations/20261130090000_teams.sql`; checks in
`supabase/tests/teams.sql`. App: `lib/teams/`.

## Kinds

| Kind | For | Lives at | Joining by default |
| --- | --- | --- | --- |
| Department | People who serve: worship, ushering, media, children | Any level: national, a province, a church | Leaders add members |
| Group | Fellowship: youth, women, men | Any level | Members join themselves, leaders approve |
| Cell | A home fellowship | A church | Leaders add members; one cell per member |

Committees (governance bodies with formal titles) and families
(households) come in later steps.

## Ministries across levels

An organisation defines its ministries once (Youth, Women, Men, Worship,
Children…) on **Ministries**. A national, province or church department or
group can be linked to one, which connects them: Boko Youth shows "Part of
Dar es Salaam Youth", and National Youth shows how many Youth teams are
below it. A unit has at most one team per ministry. A church can still run
teams of its own that belong to no ministry.

## Joining and leaving

Each department, group and cell has three settings, chosen by whoever
creates it and changed later by its managers:

| Setting | Default | Effect |
| --- | --- | --- |
| Members can join themselves | Groups on; departments and cells off | Off: only its leaders or admins add people |
| Leaders approve each request | On | Joining asks first; its managers accept or decline. Turning it off lets everyone waiting in |
| Members can leave themselves | On | Off: only its leaders or admins take people out |

Who can join: verified members of a church at or below the team's unit (a
church's team: that church; Dar es Salaam Youth: anyone in a Dar es Salaam
church). A cell is one at a time: joining another moves them, if their
current cell lets members leave. A team's leader can't leave it.

## Who manages a team

The unit's admins (a church's admins; the organisation's admins and unit
admins above), the team's leader and officers (vice, secretary,
treasurer), and whoever created it. They edit it, add and take out
members, accept requests and name officers; a team's leader names its
other officers but not a new leader. The unit's admins (and its creator)
close it; its history stays.

Every change to a team's leader or officers is kept; see
[leadership.md](leadership.md#history).

## Screens

| Screen | Route | Does |
| --- | --- | --- |
| Teams | `/teams?unit=…` (`?domain=…`: the top) | A unit's departments, groups and cells, with "Member", "Asked" or "Open". **New team** for the unit's admins. **Ministries**. |
| Team | `/team?kind=…&id=…` | About, when and where it meets (where: members only), its ministry above and below, **Join** / **Ask to join** / **Leave** / **Withdraw**, requests to accept, leaders, members (to members and managers), and closing. |
| New or edit team | `/team/edit` | Ministry (optional; gives the name), name, Swahili name, about, when and where it meets, and the three joining settings. |
| Ministries | `/ministries?domain=…` | The organisation's list; its admins add and rename. |

Reached from the Admin hub (**Teams** for church admins; **KLPT teams and
ministries** for organisation admins), and from every Directory page
(**Teams**, and each team card). Directory pages above the church now list
their departments and groups too.

## Cells and zones

A church groups its cells into zones (`zones`), each with a leader who looks
after its cells. The church's admins add, rename and close zones (a closed
zone's cells stay, in no zone), name zone leaders and move cells between
zones. A zone's leader manages the cells in their zone like the church's
admins do. A cell that has grown is split: a name, the members who move,
and their leader; the new cell keeps the zone and the joining rules.

Zone leaders are kept as terms (`team_officer_terms`, kind `zone`), so they
appear in leadership history.

| Screen | Route | Does |
| --- | --- | --- |
| Zones | `/church/zones?church=…` | Zones with their leaders and cells, cells in no zone, **New zone**, a zone's menu, and **Move** on each cell. |
| Split a cell | `/cell/split?id=…` | Name, who moves, and their leader. |

A cell's page shows its zone and, for managers, **Split this cell**.
Functions: `church_zones`, `save_zone`, `close_zone`, `set_zone_leader`,
`set_cell_zone`, `split_cell` (`20261204090000_cells_zones.sql`). Server
checks: `supabase/tests/zones.sql`.

## Not yet

- Zone reports (attendance and growth by zone).
- Team chat, announcements and events (Community and Chat).
- Broadcasting to every team in a ministry, and ministry statistics.

# Committees

Formal bodies at any unit (a church, a province, the national office): a
finance committee, a building committee, a disciplinary committee. Unlike
teams, nobody joins a committee by themselves: the unit's admins appoint
every seat.

## Seats and titles

Each organisation has the standard titles: Chairman, Vice chairman,
Secretary, Treasurer, and Member (with Swahili names). A committee can also
have its own titles (`committee_titles.committee_id`).

- Officer titles (Chairman, Vice chairman, Secretary, Treasurer) have one holder: appointing a new one ends the old one's seat.
- Member has any number of holders.
- Someone has one seat on a committee at a time: giving them another title moves them.
- Only verified members of churches in the unit can be appointed (`not_member`).
- An ended seat stays as the committee's history (`is_current = false`, `ended_at`).
- Closing a committee ends every seat; reopening starts it empty.

## Who sees what

| Who | Can |
| --- | --- |
| The unit's admins (`fn_is_unit_manager`: a church's admins, or organisation and unit admins above) | Create, edit, close and reopen committees; appoint and end seats. |
| Verified members of churches in the unit | See its committees, seats and history. |
| Anyone else | Nothing. |

## Screens

| Screen | Route | Does |
| --- | --- | --- |
| Committees | `/unit/committees?unit=…` | A unit's committees with their chair and size; **New committee** for its admins. |
| Committee | `/committee?id=…` | Officers, members, **Appoint someone**, a seat's menu (profile, change seat, end), history, edit, close or reopen. |

Reached from the Admin hub (**Committees**, the admin's church) and from
every Leadership page (**Committees** for that unit).

## Backend

`20261207090000_committees.sql`. The old unique (committee, title) is
replaced by one current seat per person per committee.

| Function | Does |
| --- | --- |
| `unit_committees(p_unit)` | A unit's committees |
| `committee(p_committee)` | Seats, titles and history |
| `save_committee(p_unit, p)` | Create or edit: name, type, description |
| `committee_candidates(p_committee, p_query)` | Who may be appointed |
| `set_committee_seat(p_committee, p_person, p_title)` | Appoint, or change seat |
| `end_committee_seat(p_seat)`, `set_committee_active(p_committee, p_active)` | End a seat; close or reopen |

Helpers: `fn_committee_titles` (adds the standard titles to an
organisation), `fn_may_see_committees`. Committee tables are reached only
through these functions. Server checks: `supabase/tests/committees.sql`.

## Not yet

- Committee seats on a person's profile, and in leadership history.
- Meetings, minutes and decisions.
- Officers from outside the organisation (`external_officers`).

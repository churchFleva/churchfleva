# Households

A church keeps a register of its households: families with their head, how
each person is related, and relatives who aren't members of the church
(a spouse who worships elsewhere, small children, a grandparent at home).

Every person in a household is a person record, as in onboarding. A
relative who isn't a member gets a record made by the church
(`record_source = 'church'`) with no membership. If they later join the
app, they claim that record.

## Who does what

| Who | Can |
| --- | --- |
| The church's admins | See the register and search it by family name or anyone in it; start, rename and close households; add members of the church and relatives; change relationships and the head; take people out. |
| Someone in a household | See their own household, without phone numbers. |
| Anyone else | Nothing. |

Rules:

- One head per household. Making someone head turns the old head into "Other".
- Heads, spouses, husbands, wives and guardians are the guardians of the household's children, sons, daughters and grandchildren (`guardians`), which lets them answer a child's "Is this you?" claim. Guardians follow every change of relationship.
- A member of the church is in one household at that church at a time: adding them elsewhere moves them.
- Taking someone out, or closing a household, keeps their record.
- Relationships: head, husband, wife, spouse, son, daughter, child, father, mother, parent, guardian, grandparent, grandchild, brother, sister, other.

## Screens

| Screen | Route | Does |
| --- | --- | --- |
| Households | `/church/households?church=…` | The register with heads, sizes and areas; search; **New household**. |
| Household | `/church/household?id=…` | Its people, head first, each marked member or not (managers also see phones). **Add a member**, **Add a relative**, a person's menu (open their page, make head, change relationship, take out), rename, close. |

Reached from the Admin hub (**Households**) and from a member's page
(**Open household** in their Family section).

## Backend

`20261205090000_households.sql`: `family_units` gains `area`, `phone`,
`updated_at`.

| Function | Does |
| --- | --- |
| `church_households(p_church, p_search)` | The register (admins) |
| `household(p_family)` | One household (admins, or someone in it) |
| `save_household(p_church, p)` | Create or edit |
| `add_household_member(p_family, p_person, p_relationship)` | A member of the church, with any relationship |
| `add_household_relative(p_family, p)` | A relative who isn't a member: name (split into first, middle and last), relationship, phone |
| `set_household_relationship(p_entry, p_relationship)` | Including 'head' |
| `remove_household_entry(p_entry)`, `close_household(p_family)` | Records stay |

Helper: `fn_family_guardians`. The onboarding picker (`church_families`) and
`set_family_member` are unchanged. Server checks:
`supabase/tests/households.sql`.

## Not yet

- Households across churches (a family whose members belong to different churches).
- Household giving and household statistics.

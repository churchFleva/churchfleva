# Sample data on the live project

Before launch, the live project holds sample data, so the APKs can be tried
with real sign-ins. Everything here is removed in one step before launch, and
before KLPT's real data is loaded.

| File | What it does |
| --- | --- |
| `supabase/sample_live.sql` | Organisations, churches, member records without logins, and module settings (copied from `supabase/seed.sql`) |
| `supabase/sample_live_accounts.sql` | Five sign-ins with their roles, created without a password |
| `supabase/sample_live_directory.sql` | Directory: KLPT's leadership titles and leaders, 18 more people (mostly at Boko) with mixed privacy settings, department, group and cell leaders, and the Mollel family |
| `supabase/sample_live_teams.sql` | Teams: KLPT's ministries (Youth, Women, Men, Worship, Children, Evangelism) linked to Boko's teams, Youth and Women at national level, Youth in Dar es Salaam, and a mix of joining rules |
| `supabase/sample_live_profiles.sql` | Profiles: bios, marriage, work, education, gifts, skills and hobbies for several sample people, with some kept private |
| `supabase/sample_live_remove.sql` | Removes all of it, and everything made with it |

Run any of them with the Supabase CLI (no Docker or database password
needed):

```powershell
D:\Tools\supabase\supabase.exe db query --linked -f supabase/sample_live_remove.sql
```

## What is there

| Organisation | Kind | Churches |
| --- | --- | --- |
| KLPT, Kanisa la Pentekoste Tanzania | Denomination: National > Province > Church. Forum is off for all its churches, and it has its own Hymn book module | 5, including KLPT Bethelehemu Boko |
| TAG, Tanzania Assemblies of God | Denomination | 1 |
| EAGT, Evangelistic Assemblies of God | Denomination, members only (no guest browsing) | none |
| VCC, Victory Christian Centre | Independent church: Headquarters > Church > Zone. It says "Zone" and "Bishop", and Giving is on | Mikocheni (main) and Kigamboni (branch) |

Member records without a login, for "Is this you?":

- **Grace Anna Mollel** (born 14 March 1990, Boko).
- **Joseph Mollel**, her son (phone ending 0777).
- **Esther Wambura Njau** (no extra check).

## Sign-ins

| Email | Is |
| --- | --- |
| `admin.boko@churchfleva.test` | Church admin of KLPT Bethelehemu Boko |
| `bishop.klpt@churchfleva.test` | KLPT's admin: verifies KLPT's churches, and sets the settings for all its churches |
| `admin.vcc@churchfleva.test` | Victory Christian Centre's admin |
| `staff@churchfleva.test` | ChurchFleva team (`system_admin`) |
| `member@churchfleva.test` | Just signed up: starts at the basic profile |

`.test` is a domain reserved for testing, so no email is ever sent to these
addresses. Sign in with **email and password**, not a one-time code.

### Setting the password

The accounts are created without a password; you choose it. In the Supabase
dashboard, open **SQL Editor** and run this, putting your own password
between the quotes:

```sql
update auth.users
   set encrypted_password = extensions.crypt('YOUR-PASSWORD-HERE', extensions.gen_salt('bf'))
 where email like '%@churchfleva.test';
```

This sets the same password on all five. Add `and email = 'staff@churchfleva.test'`
to set one at a time.

## Removing it

`sample_live_remove.sql` deletes the sample organisations, churches, member
records and sign-ins, and everything that points at them, such as join
requests, roles, settings and churches registered inside them.

Accounts people created themselves stay. If one of them joined a sample
church, it simply has no church any more.

The audit log can't be changed (PDPA 2022), so a sample sign-in that the
audit log names (for example one that approved a member) can't be deleted.
Instead it loses its sign-in, roles and memberships, and its name, email and
phone are replaced with "Removed sample".

Load order: `sample_live.sql`, then `sample_live_accounts.sql`, then
`sample_live_directory.sql`, then `sample_live_teams.sql` and `sample_live_profiles.sql`. If the sign-ins exist when the directory sample
loads, `admin.boko@` becomes Boko's Senior Pastor and `bishop.klpt@` the Bishop
of Dar es Salaam. All can be loaded again after removing. The same files load
into the local database with `db query --local -f …`.

## Directory

| Who | Is |
| --- | --- |
| Gideon Mwakalinga, Lucy Temba, Abel Nyirenda | KLPT's Presiding Bishop, General Secretary and National Treasurer |
| Elias Kaaya (`bishop.klpt@`), Thomas Mrema, Paulo Mwita | Bishops of Dar es Salaam, Pwani and Morogoro |
| Samson Mollel (`admin.boko@`), Ruth Mbwambo | Boko's Senior and Assistant Pastor |
| Grace Anna Mollel, Daudi Swai; Joseph Mollel, Neema Kileo; Agnes Mushi | Boko's Elders; Deacons; Church Secretary |
| Halima Juma, Peter Swai, Rehema Kisanga, Neema Kileo | Leaders of Boko's four cells |
| Daniel Mushi, Ruth Kimaro, Peter Massawe, John Shirima | Senior Pastors of the other KLPT churches |

Privacy to try: Peter Swai keeps his phone, birthday and address private;
Halima Juma's phone is for leaders only; Gideon Mwakalinga and the Senior
Pastors share their phone publicly.

## Things to know

- The member records carry made-up Tanzanian phone numbers. A real person
  with one of those numbers who signs up would be offered that record to
  claim.
- The sample KLPT has the short name `klpt`, so the KLPT APK shows it.
  Remove the sample before loading KLPT's real data.

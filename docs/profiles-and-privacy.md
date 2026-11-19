# Profiles and privacy

Member profiles hold more than a name and photo. They record what a church
knows pastorally about its members: spiritual gifts, education, employment,
family and more. The member controls the visibility of every sensitive field.

## Profile data

| Group | Fields |
| --- | --- |
| Identity | First, middle, last and preferred name. Photo stored as `avatar` JSONB `{url, blurhash, width, height}`. Date of birth (synced to `birthday_records` by trigger). Gender (lookup). Age group (Child / Youth / Adult / Elder). Marital status and wedding anniversary. Public ID in the form `CF-XXXX` for sharing. |
| Contact and location | Phone (verified by OTP at registration). Email. Home address, city, country. WhatsApp number (can differ from phone). Social links: Instagram, Facebook, TikTok, X, YouTube. Short bio. |
| Faith and church | Spiritual gifts: 15 from the platform list plus custom ones. Skills, hobbies and talents (free text, separate child tables). RSA public key for E2E chat. `preferred_locale` (`en`/`sw`). `theme_mode` (`system`/`light`/`dark`). Manual-member flag. |
| Education | Many rows in `profile_education`: level (lookup, None → PhD), institution, field, year, `is_current`. |
| Employment | Many rows in `profile_employment`: status (Employed / Self-employed / Unemployed / Student / Retired), occupation, employer, `is_current`. |
| Family | Church level only, through `family_units` and `family_members`: family name, head, relationship (spouse / child / parent / other). Family members do not need an app account (`profile_id` is nullable). |

Child tables, all deleted in cascade with `profiles`:

- `profile_education (id, profile_id, education_level_id, institution, field_of_study, completed_year, is_current)`
- `profile_employment (id, profile_id, employment_status_id, occupation, employer, is_current)`
- `profile_spiritual_gifts (profile_id, gift_id)`, composite primary key
- `profile_custom_gifts (id, profile_id, name)`
- `profile_skills`, `profile_hobbies`, `profile_talents`: free text, one row per entry

**Birthday sync:** an `AFTER INSERT/UPDATE` trigger on `profiles.date_of_birth`
and `profiles.marriage_anniversary` upserts `birthday_records`. Saving the date
creates the record, with no manual step.

## Privacy per field

The member sets each field in Settings → Privacy. **RLS enforces it on the
server.** The API never returns a field the requester is not allowed to see.

Five levels, from most open to most closed. The app shows them in this order,
in one "Who can see this?" sheet used by every field.

| Level | Who can see it |
| --- | --- |
| `public` | Everyone, including guests |
| `members` | Verified members of the same church |
| `leaders` | The Senior Pastor, pastors, church admins and approved leaders |
| `senior_pastor` | Only the Senior Pastor of the member's church |
| `private` | Only the member |

The 13 controlled fields are the 12 below plus `anniversary`. The 12 are `phone`, `email`, `date_of_birth`, `address`,
`occupation`, `marital_status`, `social_links`, `education`, `employment`,
`spiritual_gifts`, `skills_hobbies`, `family` and `anniversary`.

```sql
profile_privacy_settings (
  profile_id       uuid     FK → profiles,
  field_id         smallint FK → privacy_fields,   -- 'phone','email',...
  privacy_level_id smallint FK → privacy_levels,   -- 'public','members','leaders','senior_pastor','private'
  PRIMARY KEY (profile_id, field_id)
)
-- No row for a field → default 'members'.
-- RLS check (phone example):
--   auth.uid() = profile_id            → visible
--   level = 'public'                   → visible to all
--   level = 'members'                  → same-church verified member
--   level = 'leaders'                  → church_admin / dept_leader role
--   level = 'senior_pastor'            → the church's Senior Pastor only
--   level = 'private'                  → not visible
```

Directory rule: levels above the church (Province, National) show **leaders
only**, never a member list. At church level the full member directory is shown,
and each field follows the member's own settings.

Birthdays: members choose whether their celebration is public or visible to
admins only. The Home birthday card respects that choice.

## PDPA 2022 compliance

- **Right to access:** a member can request a full data export (JSON or ZIP).
- **Right to erasure:** a member can request deletion.
- Requests are tracked in `data_rights_requests` and processed by the system admin. Members reach it from Drawer → Data export (PDPA).
- **Audit log:** every admin action is logged in `audit_logs`, which triggers make immutable (see [data-model.md](data-model.md#audit-log-immutability)).
- Consent is captured before any new personal data field is collected. Any new field must be documented.
- Data residency in Tanzania is a Step 4 goal (Supabase Enterprise or self-hosted in Nairobi).
- Compliance is reviewed every year.
- **E2E chat:** ChurchFleva cannot produce message content even under legal compulsion, because it never holds the keys. Message metadata (who talked to whom, and when) is stored and is available to the system admin under legal compulsion. This is the same position Signal takes.

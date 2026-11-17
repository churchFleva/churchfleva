# Data model

The planned Postgres schema on Supabase has **107 tables in 26 sections**, with
103 indexes and 17 triggers. RLS policies live in a separate file. The schema SQL
is a Phase 2 deliverable and is not in this repo yet. Planning v6 plans a
separate `churchfleva-migrations` repository for it (see
[roadmap.md](roadmap.md#cicd)).

Column-level detail for each area is in the topic docs. This file covers the
section map and the decisions that apply everywhere.

## Section map

| # | Section | Tables |
| --- | --- | --- |
| 1 | Lookups | genders, age_groups, education_levels, employment statuses, privacy fields and levels, spiritual gifts and others, seeded in the first migration |
| 2 | Platform and org | domains, domain_themes, org_levels, org_units (plus domain_church_config, church_statuses; see [org-structure.md](org-structure.md)) |
| 3 | Profiles | profiles and 8 child tables: education, employment, gifts, custom gifts, skills, hobbies, talents, privacy settings ([profiles-and-privacy.md](profiles-and-privacy.md)) |
| 4 | Memberships | memberships, member_transfer_requests, external_officers ([membership.md](membership.md)) |
| 5 | Leadership | leadership_titles, leadership_assignments ([leadership.md](leadership.md)) |
| 6 | Community | departments, groups, cells, family_units and their join tables |
| 7 | Media | media_files ([content-and-media.md](content-and-media.md#upload-pipeline)) |
| 8 | Sermons | sermon_series, sermons, sermon_episodes, sermon_completions, sermon_clips |
| 9 | Word of the Day | word_of_day, word_of_day_reactions, word_of_day_comments |
| 10 | News | news_categories, news_tags, news_article_tags, news_articles, news_comments, news_comment_replies, news_likes, news_views |
| 11 | Announcements | announcements, announcement_views |
| 12 | Live streams | live_streams, live_stream_comments, live_stream_viewers |
| 13 | Social | social_posts, post_reports, post_comments, post_reactions, status_updates, status_views, follows, prayer_requests, forums, forum_threads, forum_replies, forum_reports, guest_interactions |
| 14 | Events and attendance | events, event_rsvps, attendance_sessions, attendance_records |
| 15 | Visitors and evangelism | people_contacts, visitors, visitor_follow_up_logs, evangelism_programmes, encounters, followups, followup_replies |
| 16 | Ministry | ministry_schedules, ministry_assignments, birthday_records |
| 17 | Library | library_items, library_access_requests, library_user_access (plus library_payments; see [billing.md](billing.md#data-model)) |
| 18 | Quiz | quiz_sets, quiz_questions, quiz_attempts, quiz_badges |
| 19 | Messaging | conversations, conversation_members, conversation_keys, messages, message_reactions, message_read_receipts ([messaging.md](messaging.md#schema)) |
| 20 | Notifications | push_notifications |
| 21 | Giving | giving_records |
| 22 | Billing | subscription_config, subscriptions, invoices, payments |
| 23 | Audit | audit_logs (immutable) |
| 24 | PDPA | data_rights_requests |
| 25 | Utility triggers | updated_at stamps, creating a profile from an auth user, birthday sync |
| 26 | Summary | — |

Tables new in v6 compared with v5: `domain_themes`, `member_transfer_requests`,
`word_of_day_reactions`, `word_of_day_comments`, `post_reports`,
`forum_reports`, `guest_interactions`, `quiz_badges`, `sermon_clips`,
`invoices`, `data_rights_requests`, `news_categories`, `news_tags`,
`news_article_tags`, `news_comment_replies`.

## Decisions that apply everywhere

### Media is stored as JSONB objects

No scattered `_url`, `_blurhash`, `_width` or `_height` columns. Each media
reference is a single JSONB column, so new metadata needs no migration. The
shapes are listed in [content-and-media.md](content-and-media.md#media-as-jsonb).

### Block content is JSONB with a GIN index

```sql
CREATE INDEX idx_sermons_body_gin ON sermons USING GIN (body_json);
-- enables: body_json @> '[{"type":"bible_verse"}]'
```

### Org hierarchy via self-referencing foreign keys

`org_units`, cells and evangelism programmes use a `parent_id` UUID that
references the same table. Recursive CTEs walk the tree for statistics and
permission checks.

```sql
WITH RECURSIVE ancestors AS (
  SELECT id, parent_unit_id FROM org_units WHERE id = $church_id
  UNION ALL
  SELECT o.id, o.parent_unit_id FROM org_units o
  JOIN ancestors a ON o.id = a.parent_unit_id
)
SELECT id FROM ancestors;
```

### E2E key storage

`profiles.rsa_public_key` holds only the public key.
`conversation_keys.encrypted_key` holds one RSA-wrapped AES key per member.
`messages` stores only `ciphertext`, `nonce` and `auth_tag`. Private keys stay
in Flutter Secure Storage and never reach the server.

### Audit log immutability

```sql
CREATE TRIGGER trg_audit_no_update BEFORE UPDATE ON audit_logs
  FOR EACH ROW EXECUTE FUNCTION fn_audit_logs_immutable();  -- raises 'audit_logs are immutable'
CREATE TRIGGER trg_audit_no_delete BEFORE DELETE ON audit_logs
  FOR EACH ROW EXECUTE FUNCTION fn_audit_logs_immutable();
```

Audit entries are required for: status and parent changes, re-parenting,
transfers and overrides, manual-member links, grants, every admin action, and
PDPA processing.

### Leadership XOR constraint

```sql
CONSTRAINT chk_leader_xor CHECK (
  (profile_id IS NOT NULL AND external_officer_id IS NULL) OR
  (profile_id IS NULL AND external_officer_id IS NOT NULL))
```

### Soft deletion and history

- Leadership assignments end with `removed_at`. They are never hard-deleted.
- Messages use `deleted_at`. Feed tables use `deleted_at` with partial indexes.
- Subscription problems never delete data.
- Manual members keep their `profiles.id` when linked. The auth ID goes into `profiles.auth_user_id`.

## Triggers

| Trigger | Table | Action |
| --- | --- | --- |
| `trg_on_auth_user_created` | `auth.users` | AFTER INSERT: create the `profiles` row |
| `trg_sync_birthday_records` | `profiles` | AFTER INSERT/UPDATE of DOB or anniversary: upsert `birthday_records` |
| `trg_audit_no_update` | `audit_logs` | BEFORE UPDATE: raise an exception |
| `trg_audit_no_delete` | `audit_logs` | BEFORE DELETE: raise an exception |
| `trg_*_updated_at` (×13) | various | BEFORE UPDATE: `updated_at = NOW()` |

## Naming inconsistencies to settle in Phase 2

The sources use different names for the same things. Pick one when the schema is
written:

- `org_units` versus `churches` (SDLC v3 and the transfer table use `churches`).
- `profiles` versus `members` (one SDLC v3 query example uses `members`).
- `rsa_public_key` versus `public_key`.
- `unit_id` versus `church_id` for scoping.
- `domain_theme` versus `domain_themes`.

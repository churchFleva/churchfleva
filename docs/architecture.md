# Architecture

ChurchFleva targets East African networks: often 2G or 3G, high latency, small
data bundles, and mid-range Android phones such as the Tecno Spark and Samsung
A-series. Every architecture decision must first answer: **"How does this behave
on a TZS 500 bundle?"**

## Target stack

| Area | Choice |
| --- | --- |
| Mobile | Flutter, one codebase for Android, iOS and web. The plans mention FlutterFlow, but this repo has **moved off FlutterFlow** to plain Flutter. |
| State | Riverpod: `AsyncNotifier` for server fetches, `StreamProvider` for Realtime, a provider for `ThemeMode` |
| Offline store | Hive (cache and write queue). SQLite/drift for the E2E chat search index. |
| Backend | Supabase: Postgres, Auth, Storage, Realtime, Edge Functions (Deno/TypeScript) |
| Multi-tenancy | Postgres RLS on **every** table. Recursive CTEs walk the hierarchy. |
| Auth | Supabase Auth: phone OTP, email OTP, Google. JWT sessions. Tokens in Flutter Secure Storage. Biometric unlock with `local_auth`. |
| SMS | NextSMS (primary, Tanzania), Africa's Talking (pan-African fallback), Twilio (international, Step 4). A provider abstraction lives in Edge Functions. |
| Push | OneSignal, segmented by church, level and role, sent from Edge Functions |
| Payments | evMark (M-PESA, HaloPesa, Airtel Money, YAS) for subscriptions and giving. Library uses manual proof. |
| Chat crypto | RSA-2048 (`pointycastle`), AES-256-GCM (`cryptography`), `flutter_secure_storage` |
| Media | Supabase Storage with a CDN and per-bucket RLS. Blurhash computed in an Edge Function. |
| Maps and location | `google_maps_flutter`, `geolocator`. QR with `mobile_scanner` and `qr_flutter`. |
| Monitoring | Sentry from Sprint 1 |
| OTA and updates | Shorebird for silent Dart patches. Version gate with `package_info_plus` and `in_app_update`. |
| Web admin | Laravel 11, Filament v3, Queues and Horizon. DigitalOcean (Nginx, PHP-FPM, Redis). |
| Public site (Step 4) | Next.js, `churchname.churchfleva.com` or a custom CNAME |
| Public API (Step 4) | FastAPI microservice, OAuth2, OpenAPI docs, rate limiting, webhooks |

### Planned Flutter packages

`supabase_flutter`, `flutter_riverpod`, `hive_flutter`, `sqflite`/`drift`,
`path_provider`, `dio` (retry interceptor), `connectivity_plus`,
`flutter_localizations`, `intl` (ARB), `google_sign_in`, `local_auth`,
`cryptography`, `pointycastle`, `flutter_secure_storage`, `geolocator`,
`google_maps_flutter`, `mobile_scanner`, `qr_flutter`, `onesignal_flutter`,
`flutter_local_notifications`, `video_player`, `just_audio`, `flutter_sound`,
`image_picker`, `cached_network_image`, `flutter_blurhash`, `flutter_svg`,
`shimmer`, `shorebird_code_push`, `package_info_plus`, `in_app_update`,
`sentry_flutter`.

**Already in `pubspec.yaml`:** `supabase_flutter`, `go_router`,
`cached_network_image`, `google_sign_in`, `image_picker`, `intl`,
`flutter_localizations`, `path_provider`, `shared_preferences`, `google_fonts`,
`flutter_animate`, `carousel_slider`, `share_plus`, `rxdart`,
`font_awesome_flutter`. The app routes with `go_router`, which the plans never
mention. Keep it unless there is a reason to change.

## Offline-first

- **Hive is the main local store.** Sermons, WOD and library items are cached on first load. The church feed is cached for 7 days. The member profile is cached for an instant start.
- **Write queue.** Comments, RSVPs, reactions, messages and check-ins are queued and replayed on reconnect. Admin approval actions are queued too.
- **Stale-while-revalidate.** Show cached data at once and refresh quietly.
- **Delta sync.** Postgres CDC → Supabase Realtime → a Flutter stream. Only changes are sent, never a full re-fetch. Subscriptions cover only the user's own church and levels. They pause when the network drops and resume cleanly.
- **Honest status.** An "Offline" badge shows in the app bar.

How conflicts are resolved:

| Data | Rule |
| --- | --- |
| Likes, views, reactions | Last write wins |
| Financial records, attendance, verified status | The server is authoritative |
| Content edits that may conflict | Version vectors |
| Posts replayed after reconnect | A deduplication fingerprint prevents double posting |

The user always sees their own change at once, and it is quietly corrected if
the server disagrees.

## Data transfer

- Gzip-compressed responses.
- Every list is paginated at **20 items** with cursor-based infinite scroll.
- **Never `SELECT *`.** Select only the columns the screen needs.
- Edge Functions act as a backend-for-frontend, returning one aggregated response per screen where that helps.
- One joined query per list screen. **No N+1 queries.**

## Database performance

- Composite indexes on `(church_id, created_at DESC)` for feeds.
- Partial indexes on active rows (`WHERE deleted_at IS NULL`).
- GIN indexes for full-text search (titles, names, `body_json`).
- An index on `(domain_id, org_level)` for walking the hierarchy.
- Materialised views for statistics, refreshed every 15 minutes by cron.
- pgBouncer in transaction mode for Flutter clients.
- Read replicas for dashboards from Stage 2.
- `pg_stat_statements` reviewed every sprint. Weekly `VACUUM ANALYZE`, and index bloat reviewed every quarter.

## Flutter rendering

- `ListView.builder` for lists, never a `Column` with many children.
- `cached_network_image` with shimmer placeholders. `RepaintBoundary` around complex widgets.
- Riverpod providers scoped to subtrees. No `setState` in large widgets.
- Heavy statistics screens load lazily behind skeletons.
- Profile with DevTools before every release. Frame budget under 16 ms (60 fps on a mid-range Android).

## Network reliability

- Dio retry interceptor with exponential backoff (1 s → 2 s → 4 s → queue).
- Critical calls (auth refresh, sending a message) go to an immediate retry queue. Non-critical calls (analytics, read receipts) are batched every 60 s or on reconnect.
- Sermon downloads run in a background isolate, pause on poor signal and resume automatically.
- **SMS fallback:** if a push is not delivered within 5 minutes, the message goes by SMS.
- Degrade gracefully: hide a feature that is unavailable rather than crash.

## Observability

- Sentry for crashes, performance traces and breadcrumbs. A crash rate above 1% triggers an immediate fix sprint.
- The Supabase dashboard for query latency, function errors and pool saturation.
- A `/health` endpoint checks the database, SMS provider and CDN at launch.
- Alerts when DB CPU passes 80% or function errors pass 5 per minute.

## Performance targets (non-negotiable)

| Metric | Target |
| --- | --- |
| Cold start to Home | < 2 s |
| Home feed from cache | < 200 ms |
| Home feed over 3G | < 3 s |
| First byte of sermon audio | < 2 s |
| Frame time, every screen | < 16 ms |
| QR check-in scan to confirmation | < 500 ms |

## Multi-tenant isolation

Every table has RLS policies. A member of Church A cannot read Church B's data,
and Postgres enforces this, so even a Flutter bug cannot expose another church's
data.

```sql
CREATE POLICY "member sees own church posts" ON posts FOR SELECT
  USING (church_id = (auth.jwt() ->> 'church_id')::uuid);

CREATE POLICY "domain admin sees domain churches" ON churches FOR SELECT
  USING (domain_id = (auth.jwt() ->> 'domain_id')::uuid
         AND (auth.jwt() ->> 'role') = 'domain_admin');
```

Roles are per level, so one user can have several. A single `role` claim in the
JWT is not enough to model that. See [open-questions.md](open-questions.md).

## Feature flags and remote config

- Every non-core feature is behind a flag in `church_settings`: Giving, Social feed, Library, Quiz, Forum, Guest access, Prayer requests.
- **Domain defaults:** new churches inherit them, and church admins override within the allowed range.
- **Church toggles:** set in the admin panel and pushed to active sessions through Realtime. The UI hides the feature at once, with no restart.
- **User flags:** beta features roll out to test users, then 5% → 20% → 100%, through a JWT claim.
- **Remote config:** an Edge Function `/config`, fetched at launch and cached for an hour. It doubles as an emergency kill switch.

## Supabase scaling path

| Stage | Plan | Size | Move up when |
| --- | --- | --- | --- |
| 1 | Free or Pro ($25/month) | Up to about 50k MAU. 500 MB DB, 5 GB storage. | DB over 400 MB or 30k active users |
| 2 | Team ($599/month) | 100k to 500k MAU. Read replicas, 14-day PITR. | Sustained CPU over 80% or 100k users |
| 3 | Enterprise or self-hosted | 500k+ MAU. Dedicated Postgres, 99.9% SLA, **data residency in Tanzania** (DigitalOcean or AWS Nairobi). | — |

Supabase is open source, so there is no vendor lock-in.

## White-label (Step 4)

- One codebase. Flutter build flavours give each denomination its own bundle ID and store listing.
- `domain_themes` holds the primary colour (expanded to a 7-shade scale in `primary_scale` JSONB), accent, logo, app name, app icon and splash. Flutter reads it at launch and builds `ThemeData`, with light and dark variants both derived from the primary colour.
- Custom level labels, SMS sender names at every level, and a custom domain for the web dashboard and public site.

## Web dashboards

**Decision: Laravel 11 + Filament v3** for every admin dashboard. Filament builds
member management, statistics, approval queues and transfer boards in days.
Queues, Horizon and the scheduler are simpler than Celery. Hosting is cheap.
FastAPI stays an option for a separate public API in Step 4.

| Panel | Step | Scope |
| --- | --- | --- |
| System admin panel | 1 | Church verification, domain setup, transfer overrides, global SMS config, feature flags, audit log, version gate, billing grants, platform analytics |
| Church admin web panel | 3 | Member management, approvals, transfers, statistics and CSV/PDF export, content approval, settings and feature flags, bulk actions. For church and domain admins. |
| Public church website | 4 | Next.js: services, sermons, events, leadership. A "Visit us" form creates a Visitor record. App download QR code. |

The dashboard runs on DigitalOcean, separate from the mobile backend. It is
deployed by GitHub Actions with SSL from Let's Encrypt.

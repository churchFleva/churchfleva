# Roadmap and delivery

Delivery uses **Scrum with 2-week sprints**: Planning → daily stand-ups →
Sprint Review **with the pilot church** → Retrospective. Each sprint ends with
something that could ship. The goal is real churches using the app at the end of
Step 1.

## Step 1: Foundation (~8 weeks, Sprints 0–4)

**Infrastructure:** Supabase provisioned. RLS on every table from Sprint 1.
Repositories. CI/CD. Shorebird from the first store release. Flutter scaffold
(state management, Supabase client, Hive cache, English and Kiswahili, light and
dark). Sentry from Sprint 1. PDPA foundations (audit log, consent, export and
deletion).

**Features:**

- Authentication: phone OTP, email OTP, Google, biometric unlock.
- Org structure engine.
- Registration: self-registration, discovery by search, GPS or QR, verification, manual registration.
- Church creation, system-admin verification, badges.
- RBAC with every role, enforced by RLS and JWT claims, assigned per level.
- Sermons: audio, video, PDF, series, block editor, live recording, completion tracking, offline.
- Word of the Day: multi-level, offline, reactions, comments, scheduling.
- Announcements: level-scoped, priority, push and SMS, scheduled.
- Push: OneSignal segments, deep links, quiet hours.
- Home: greeting, WOD hero, next event with RSVP, sermon strip, news.
- Offline sync: cache, write queue, conflict rules, offline badge.
- Mobile admin panels for church and level admins. No admin is web-only.
- System admin web panel (Filament).
- Guest mode and salvation prompt.
- SMS: NextSMS with Africa's Talking fallback, per-level sender names, SMS when a push is not delivered within 5 minutes.
- Subscription foundations: trial, grace, evMark, billing admin, grants.
- Updates: Shorebird OTA, version gate, soft update banner.
- Language and theme.

**Done when:** the app is on the Play internal track and TestFlight, the pilot
church has verified members, admins use the mobile panel, sermons are being
published, the system admin panel is live, and at least 2 Sprint Reviews have
been held with pilot leadership.

## Step 2: Engagement (~8 weeks, Sprints 5–8)

- Events (maps, geofence, QR, manual counts, RSVP, recurring, reminders) and standalone attendance (trends, heatmaps, absentee alerts, export).
- News, evangelism programmes, visitors with an entrance QR, schedules and ministry roster, prayer requests, birthdays.
- Departments with committees.
- Member transfer.
- Statistics dashboards at every level.
- Leadership system, assignments, directories, gap detection.
- Church statuses and parent churches. Level re-parenting.
- Full billing cycles, models and discounts.

**Done when:** a Sunday's attendance is recorded by QR, a visitor is
registered, an evangelism conversion runs end to end, the Women's Guild
committee is assigned, a province's top leadership is assigned, a member is
transferred between two churches, and a statistics PDF is exported.

## Step 3: Community (~12 weeks, Sprints 9–14)

Social feed, statuses, E2E chat, forums, groups and committees at every level,
cells and zones, family units, library, giving and tithe, knowledge quiz,
sermon download manager, manual-member deduplication, church admin web panel,
advanced statistics, full PDPA.

**Done when:** an E2E DM works, cell chat re-keying has been tested, a library
item has been bought with M-PESA proof, a tithe has been paid with a receipt,
the domain admin reports from the web panel, and the quiz leaderboard is live
with youth members.

## Step 4: Scale and enterprise (ongoing)

White-label engine, public website (Next.js), sermon clips, multi-nation support
(TZS, KES and UGX; Twilio; time zones; French, Swahili and English content),
public REST API (FastAPI), USSD registration, the Stage 3 Supabase move (data
residency in Tanzania, read replicas, 99.9% SLA), cross-domain analytics, and a
performance pass on the Tecno Spark.

## Sprint calendar (Planning v6)

| Sprint | Length | Focus | Outcome |
| --- | --- | --- | --- |
| 0 | 1 week | Repos, Supabase project, Flutter scaffold, CI/CD | A test build deploys automatically to Firebase App Distribution |
| 1 | 2 weeks | Auth (phone OTP, Google), org engine, full schema and RLS, RBAC | A member registers by phone and reaches the waiting state |
| 2 | 2 weeks | Church creation and verification, member verification, Home, WOD | A member joins, gets verified and sees a personal Home |
| 3 | 2 weeks | Sermons, announcements, push and SMS, mobile admin panel, guest mode | A pastor publishes, members are notified, an admin approves members |
| 4 | 2 weeks | System admin panel, offline hardening, subscription and evMark, update gate | Step 1 done: internal beta for the pilot church |
| 5 | 2 weeks | Events, GPS check-in, QR scanner, RSVP, attendance | First Sunday recorded by QR |
| 6 | 2 weeks | News, evangelism, visitors and entrance QR, birthdays, prayer | First visitor and first conversion |
| 7 | 2 weeks | Departments and committees, transfer, church status, schedules, re-parenting | Women's Guild assigned, first transfer |
| 8 | 2 weeks | Leadership system, statistics, CSV/PDF, Africa's Talking fallback | Step 2 done: public beta |

SDLC v3 has an earlier, slightly different sprint order. Planning v6 replaces it.

## CI/CD

- **GitHub:** three repositories are planned: `churchfleva-app` (Flutter; this repository is `churchFleva/churchfleva`), `churchfleva-dashboard` (Laravel) and `churchfleva-migrations` (Supabase SQL). Branches: `main` (production) ← `develop` (integration) ← `feature/*`. No direct pushes to `main`. 1 or 2 review approvals. GitHub Actions run `flutter analyze` and `flutter test` on every PR and must pass. Secrets (keystore, certificates, Supabase, evMark and OneSignal keys) live in GitHub Secrets.
- **Codemagic:** a merge to `develop` builds debug apps for Firebase App Distribution and TestFlight. A merge to `main` builds signed AAB and IPA files and submits them to the Play internal track and App Store Connect. It also runs `supabase db push`, so migrations ship with the release, and uploads Sentry symbols. Free for 500 minutes a month, then $95 a month.
- **Shorebird:** run `shorebird release` on every store release. Dart fixes go out with `shorebird patch`, which downloads on WiFi and applies on the next cold start. Phased rollout: 5% → watch Sentry → 100% or roll back. Allowed by both stores. Free up to 5,000 MAU.
- **Environments:** dev → staging (a Supabase branch) → production. Nothing reaches production without staging sign-off. **Never run manual SQL on production.** Every migration ships with rollback SQL. The previous APK is kept for emergency sideloading.

## SDLC phases

| Phase | Content | Status |
| --- | --- | --- |
| 1. Planning and analysis | User types, roles, transfer policy, performance targets, stack, methodology, Definition of Done, backlog | Planning docs written. Still open: pilot church sign-off, backlog in Linear/Notion/Jira, Sprint 0 plan. |
| 2. Design (2–3 weeks) | ERD, full schema SQL and RLS, Figma wireframes for every screen, component library, Edge Function and RPC contracts, architecture diagram, security review (RLS coverage, JWT claims, E2E key flow) | Not started |
| 3. Development | The four steps above | Started: plain-Flutter app with splash, auth, profile completion and Home |
| 4. Testing | See below | — |
| 5. Deployment | CI/CD and stores. Submit early: Google Play takes 1–3 days, Apple 7–14. | — |
| 6. Maintenance | Sentry alerts, bug triage, Sprint Reviews every 2 weeks, monthly dependency updates, database upkeep, yearly PDPA review | — |

### Testing

- **Unit:** Edge Functions with Jest. Flutter providers with `flutter_test`. Laravel with PHPUnit.
- **Widget:** Home, events, sermon player, chat.
- **Integration (`integration_test`):** registration → verification → content → check-in.
- **RLS:** automated SQL tests proving one church cannot read another's data. **Critical.**
- **Performance:** 1,000 concurrent Supabase connections. Profiling on a Tecno Spark.
- **Security:** OTP brute-force protection, rate limits on Edge Functions, token expiry, JWT claim validation.
- **UAT:** pilot church members, **including elderly members**, run scripted scenarios.
- **PDPA:** export, deletion and consent flows.

### Bug triage

| Priority | Meaning | Response |
| --- | --- | --- |
| P0 | Crash or data loss | Hotfix within 24 hours |
| P1 | Major feature broken | Next sprint |
| P2 | Minor UX | Backlog |

New features are ranked by how often they are requested × their impact on
evangelism and community.

## Definition of Done

A feature is done when:

1. Unit tests pass.
2. The RLS policy is verified.
3. Offline behaviour is tested.
4. It has been tested on a mid-range Android phone.
5. A pilot church member completed the flow without help.

For admin features, the mobile panel ships in the same sprint as any web version.

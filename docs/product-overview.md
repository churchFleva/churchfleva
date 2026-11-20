# Product overview

> "The operating system for African churches."

ChurchFleva is a white-label, multi-tenant church platform built around how
African denominations are actually organised: hierarchically, communally and
across many levels of leadership. It covers the whole lifecycle from anonymous
guest, through verified member, up to domain administrator.

Churches pay for it. Individual members never pay. See [billing.md](billing.md).

## Two editions

### Public marketplace

- Many independent churches share one app on the App Store and Google Play.
- Each church appears as a distinct community. Users join their church after they sign up.
- Church discovery by search, location (GPS) or QR code.
- Church verification badge system.
- Guest mode with public content that each church configures.
- Target: churches in denominations, the denominations themselves, and
  independent churches and ministries, including big ones with branches. Each
  sets up its own levels and words (docs/org-structure.md).

### Branded domain (enterprise, Step 4)

- A denomination, or a big independent church, gets its own app name, icon and colours. The primary colour drives an auto-derived 7-shade scale.
- Its own domain with one or many churches inside its own hierarchy, data and leadership system.
- Built from the shared Flutter codebase with build flavours. Theming is data-driven, not forked.
- Target: large denominations such as KLPT and TAG, and large independent churches.

## Design principles

1. **Aware of the org structure.** Every sermon, news item or event is scoped and published within the church's hierarchy. Statistics roll up through the levels automatically.
2. **Fine-grained RBAC.** Every action maps to a specific role at a specific org level. There are no flat permission models.
3. **Guest-to-member pipeline.** Anonymous users browse, meet the gospel and convert, and every step is tracked in evangelism stats.
4. **Inclusive registration.** Members without smartphones are registered by hand. When they later get a device, their new account links to the existing record after identity checks.
5. **Ready for many nations.** Province and region definitions are configurable per domain. Multiple currencies arrive in Step 4.
6. **Privacy by design.** Members set privacy per profile field. Private chats are E2E encrypted. PDPA 2022 export and deletion rights are built in from day one.
7. **Offline-first for rural areas.** Sermons, library items and the Word of the Day can be downloaded. A write queue syncs when the connection returns.
8. **Blurhash media.** Every image and video thumbnail carries a blurhash, so a coloured placeholder renders while the media loads on 3G.
9. **Block-editor content.** Sermons, news and the WOD use a structured block editor stored as JSONB.
10. **Bilingual.** Every screen, label, notification and SMS exists in English and Kiswahili. Each member picks their language, and the app switches instantly.

## Feature modules

All modules know the org level they live at. Content, statistics and access
follow the hierarchy. The step number is the delivery step in
[roadmap.md](roadmap.md).

| Module | Summary | Step |
| --- | --- | --- |
| Authentication | Phone OTP, email OTP, Google sign-in, biometric unlock | 1 |
| Org structure engine | Data-driven hierarchy of any depth | 1 |
| Member registration and verification | Self-registration, church discovery, approval, manual (non-smartphone) registration | 1 |
| Sermons | Single and series; audio, video and PDF; block editor; live recording; YouTube; completion tracking and reminders; offline download | 1 |
| Word of the Day | Daily devotionals at every level, stacked on Home; reactions and comments; scheduled | 1 |
| Announcements and SMS | Rich, level-scoped announcements with comments and views; per-level SMS sender names; push plus SMS | 1 |
| Push notifications | OneSignal, segmented by church, level and role; deep links; quiet hours | 1 |
| Guest mode | Public content configured per church; salvation prompt; visitor interest capture | 1 |
| Mobile admin panel | Native in-app panels for every admin role, offline-capable | 1 |
| Language and theme | English and Kiswahili; dark and light mode | 1 |
| Events and GPS check-in | Rich event posts, Google Maps, geofenced check-in, QR scanner, manual counts, RSVP, recurring events | 2 |
| Attendance (standalone) | Services, prayer meetings, cells; GPS, QR and manual; trends, heatmaps, absentee alerts; CSV and PDF export | 2 |
| News and articles | Editorial system with block editor, categories, tags, approval flow, scheduling, featured pin | 2 |
| Evangelism | Programmes and sub-programmes per level; Personal, Visitor and App Guest categories; follow-up assignment | 2 |
| Visitors and QR check-in | Physical visitors, QR at the entrance, spiritual status, follow-up log | 2 |
| Schedules and ministry roster | Weekly programme, per-service assignments, swap requests, templates | 2 |
| Prayer requests | Public or private, "Praying ✓" responses, praise reports, 30-day auto-archive | 2 |
| Birthdays and anniversaries | Weekly admin digest, automatic SMS greeting, feed post, privacy toggle | 2 |
| Departments | Women's Guild, Men's Fellowship, Youth, Choir, Ushers, Finance and custom; committee leadership; own feed, events and announcements | 2 |
| Leadership system | Platform categories, custom titles, assignments, directories, gap detection | 2 |
| Member transfer | Church-to-church within a domain, with approvals and escalation | 2 |
| Statistics dashboards | Every level, aggregated upward, time filters, comparisons, CSV and PDF | 2 |
| Social feed and statuses | Instagram/TikTok-style feed, follows, auto-follow of top leaders; 24-hour statuses | 3 |
| E2E chat | DMs, cell, department and group chats (E2E); church and level channels (RLS only) | 3 |
| Forum | Open or invite-only per level, moderators, voting, reports | 3 |
| Groups and committees | Purpose-based groups at any level, committee leadership, group chat | 3 |
| Cells and zones | Cell committee, chat, attendance, roll-up to the church | 3 |
| Family units | Household records at church level, family attendance | 3 |
| Library and digital store | eBooks, audio, video, YouTube; free or paid; manual M-PESA proof for purchases | 3 |
| Giving and tithe | Opt-in per church; evMark STK Push; categories; PDF receipts | 3 |
| Knowledge challenge | Bible and church quizzes, cross-level competitions, leaderboards, badges, app-lock anti-cheat | 3 |
| PDPA data rights | Member data export and deletion requests, immutable audit log | 3 (foundations in 1) |
| Church admin web panel | Laravel and Filament, bulk actions, reporting | 3 |
| Sermon clips | 1 to 3 minute shareable clips with their own analytics | 4 |
| White-label theming, public website, public API, multi-nation, USSD | See [roadmap.md](roadmap.md) | 4 |

### Which modules exist at which level

| Feature | National | Province / Region | Local church | Cell / Zone |
| --- | --- | --- | --- | --- |
| Birthdays and anniversaries | ✓ | ✓ | ✓ | ✓ |
| Departments | ✓ | ✓ | ✓ | — |
| Groups | ✓ | ✓ | ✓ | — |
| Cells and zones | — | — | ✓ | — |
| Family units | — | — | ✓ | — |

## Who uses it

The users range from a 70-year-old grandmother in a rural cell group, to a
25-year-old youth leader in Dar es Salaam, to a deacon who has only ever owned a
feature phone. Design choices must work for all of them. See
[design-system.md](design-system.md#inclusive-design).

# ChurchFleva documentation

ChurchFleva is a multi-tenant church management, engagement and operations
platform for African (Tanzania-first) churches and denominations. These docs
are the product and engineering reference for this codebase. They condense the
planning documents into one place that lives next to the code.

## Source documents

| Source | Version | What it covers |
| --- | --- | --- |
| ChurchFleva — Complete Planning Document | v6.0 (final) | Product, features, org structure, roles, leadership, media, chat encryption, roadmap, language and theme, billing, schema hints |
| ChurchFleva — App Flow | v2.0 (revised per CodeX review) | User lifecycle, navigation (IA), auth paths, screens, admin-by-role, billing gates, edge states |
| ChurchFleva — SDLC Phase 1: Planning & Analysis | v3.0 | Performance strategy, member transfer policy, UX workflows, design system, scalability, web stack, SDLC phases |

**Precedence when the sources disagree:**

1. **Planning v6** is the master spec for product scope, data model, roles, billing and roadmap.
2. **App Flow v2** decides navigation, screen behaviour and edge states. It explicitly revises earlier navigation.
3. **SDLC v3** is the reference for performance, process and testing. Where it overlaps with the other two (navigation, colours, sprint plan), it is older and gives way to them.

Every disagreement we found is listed in [open-questions.md](open-questions.md).
Until the product owner settles an item there, follow the rule above.

## Contents

| Doc | Read it for |
| --- | --- |
| [product-overview.md](product-overview.md) | What ChurchFleva is, the two editions, design principles, feature modules |
| [org-structure.md](org-structure.md) | Data-driven hierarchy, levels, church statuses, parent churches, re-parenting |
| [roles-and-access.md](roles-and-access.md) | User types, RBAC roles, lifecycle access matrix, guest access, admin panels |
| [membership.md](membership.md) | Joining a church, verification, manual-member linking, member transfer |
| [onboarding.md](onboarding.md) | Every path from sign-up to complete profile: guests, smartphone and non-smartphone members, church creation, children, account linking (draft) |
| [leadership.md](leadership.md) | Platform categories, custom titles, assignments, committees, directories |
| [profiles-and-privacy.md](profiles-and-privacy.md) | Profile data, per-field privacy, PDPA data rights |
| [content-and-media.md](content-and-media.md) | Block editor, media JSONB, sermons, news, Word of the Day, publishing and approval |
| [messaging.md](messaging.md) | Chat types, E2E encryption, key management |
| [app-flow.md](app-flow.md) | Navigation, screens, home, directory, community, chat, edge states, key workflows |
| [profile.md](profile.md) | The social-style profile: header, About, Leadership and Church, and which privacy setting covers each detail |
| [teams.md](teams.md) | Departments, groups and cells at every level, ministries across levels, joining and leaving, cells and zones |
| [households.md](households.md) | A church's register of households: heads, relationships, relatives who aren't members, guardians |
| [committees.md](committees.md) | Committees at any unit: titled seats appointed by the unit's admins, and their history |
| [directory.md](directory.md) | The Directory: leaders, members, churches and profiles, and who sees what |
| [billing.md](billing.md) | Church subscriptions, trial, grace, pricing, evMark, billing gates |
| [architecture.md](architecture.md) | Tech stack, offline-first, performance targets, multi-tenancy, feature flags, scaling |
| [data-model.md](data-model.md) | Schema sections, cross-cutting design decisions, triggers |
| [design-system.md](design-system.md) | Language, theme, colour tokens, typography, spacing, UX rules, accessibility |
| [roadmap.md](roadmap.md) | Four delivery steps, sprint calendar, CI/CD, SDLC phases, Definition of Done |
| [open-questions.md](open-questions.md) | Conflicts between the sources, and gaps between the plan and the code |

## Where the code is today

The repository is at the very start of Step 1 ([roadmap.md](roadmap.md)). It was
migrated off FlutterFlow to plain Flutter (see the root [README](../README.md)),
and it currently has:

- Splash and onboarding, authentication, complete-profile and home screens (`lib/widgets/`, `lib/routes/`).
- Supabase client and a persisted auth session (`lib/backend/`, `lib/auth/`).
- Light and dark palettes built on the Planning v6 brand colours: primary `#094859`, secondary `#0A841F` (`lib/app/theme.dart`).
- Routing with `go_router`.

The planned stack (Riverpod, Hive offline cache, ARB localisation, OneSignal,
Sentry, Shorebird and the rest) is not in `pubspec.yaml` yet. See
[architecture.md](architecture.md) for the target stack and
[open-questions.md](open-questions.md#plan-vs-code) for the gaps.

## Glossary

| Term | Meaning |
| --- | --- |
| **Domain** | A denomination's tenant (for example KLPT or TAG). Owns its hierarchy, titles, settings and optionally its branded app. |
| **Level** | A tier in a domain's hierarchy, numbered from `0` (highest, usually National) down to the lowest (Cell or Zone). |
| **Level node / org unit** | One concrete node at a level, for example "Province of Dar es Salaam". |
| **Local church** | The level flagged `is_local_church_level`. Individual churches and their members live here. |
| **Unit** | Anything leadership or content can attach to: a level node, church, department, group, committee or cell. |
| **Cell / zone** | Small home-gathering unit below the local church. Zones group cells. |
| **WOD** | Word of the Day, a daily devotional that can be published at any level. |
| **Verified member** | A member whose church membership an authorised approver has confirmed. |
| **Manual member** | A member without a smartphone, registered by an admin and linked to an app account later. |
| **Billing admin** | A church role that handles only the subscription. It has no other admin rights. |
| **Guest** | An anonymous user with no account who browses church-permitted public content. |
| **PDPA** | Tanzania's Personal Data Protection Act 2022. |

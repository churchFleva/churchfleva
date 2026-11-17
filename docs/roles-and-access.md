# Roles and access

Roles are assigned **per level**. One user can hold different roles at
different levels. For example, someone can be cell leader at cell level and an
ordinary member at church level.

**Enforcement model:** Flutter role checks (`hasRole('church_admin')`) only
control what the UI shows. **Supabase RLS is the real enforcement.** Even if a
client bug renders a button, the query fails when the user lacks the role in
`memberships`. Treat every client check as a convenience, never as security.

App permission roles are separate from leadership titles. A "Bishop" or
"Women's Guild Chairperson" title does not grant app permissions by itself. See
[leadership.md](leadership.md).

## User types

| Type | Description | Access |
| --- | --- | --- |
| Anonymous guest | No account. Browses the public content of churches that allow guests. Sees a salvation prompt. Tracked for evangelism stats and can register interest in visiting. | Read-only, public content |
| Authenticated, no church | Signed in (`auth.users` and `profiles` rows exist) with no membership yet. | Church discovery only |
| Unverified member | Joined a church and is waiting for approval. Shown a pending state. | Content the church allows guests to see |
| Verified member | Approved by an authorised approver. Carries a verified badge. | Full church and level content for their role |
| Non-smartphone member | Registered by an admin and counted in every report. Linked to an app account later (see [membership.md](membership.md#manual-member-linking)). | No app access until linked |
| Physical visitor | Recorded in the Visitors module, separate from app guests. Assigned for follow-up. Conversion tracked. | None. A record only. |
| System admin | Platform operator. | Platform-wide |

## Roles and their permissions

| Role | Permissions |
| --- | --- |
| **System admin** | Verify churches and domains. Approve church creation. Transfer members anywhere (emergency override). Configure SMS providers globally. Platform analytics. Billing overrides, grants, pricing config. Feature flags, audit log, version gate, PDPA requests. |
| **Domain admin** | Configure org levels (order, labels, depth). Manage all churches in the domain. Set church status and parent. Re-parent level nodes. Transfer members within the domain and override declines. Domain SMS provider (provider, API key, sender name). Add, edit or remove evangelism categories. National-level publishing. Appoint level admins. Domain statistics. Domain billing model, domain-wide titles, white-label theme. |
| **Level admin** | Manage members and roles at their level. Publish to their level. Approve content from below. Override SMS config for their level. Level statistics. Approve church creation in their level. Level-wide SMS blasts. Level leadership assignments. |
| **Church admin** | Manage church members. Approve or reject membership. Assign roles and leadership titles. Start and accept member transfers. Manage departments, groups and cells. Publish within the church. Church statistics. Appoint the billing admin. SMS blasts, ministry roster, visitors, full content queue. |
| **Church billing admin** | Billing only: subscription status, member count, invoices, evMark payment, billing cycle, receipts, library payment proofs. **No other admin rights.** Usually the treasurer or finance secretary. |
| **Content creator** | Create sermons, news and events. Publish within their own level and request approval for higher levels. Manage their own library items. |
| **Membership verifier** | Approve or reject membership requests. View the unverified list. Issue verified badges. Manage visitor follow-ups. |
| **Evangelism leader** | Create programmes, record conversions, assign follow-ups, view evangelism reports and guest analytics. |
| **Department leader** | Department members, events, announcements and chat admin. Publish to the department only. |
| **Cell / zone leader** | Manage cell members, publish to the cell, set cell schedules, record cell evangelism and attendance, cell chat admin. |
| **Verified member** | View all content at their levels. Comment, like, RSVP. Social feed, chat, status updates. |
| **Guest** | Browse permitted public content, sermons and WOD. No posting or commenting. Receives the salvation prompt. |

Planning v6 refers to "all 9 roles" for RBAC in Sprint 1. App Flow v2 names these
role keys in `memberships.role`: `membership_verifier`, `content_creator`,
`dept_leader`, `evangelism_leader`, `cell_leader`, `billing_admin`,
`church_admin`, `level_admin`, `domain_admin` and `system_admin`. The final role
list is an [open question](open-questions.md).

## Access by lifecycle state (App Flow v2)

| State | Content | Chat | Events | Admin |
| --- | --- | --- | --- | --- |
| Guest | Public only | ✗ | View only | ✗ |
| Authenticated, no church | Discovery only | ✗ | ✗ | ✗ |
| Unverified | Guest-permitted | ✗ | ✗ | ✗ |
| Verified | Full church and level | ✓ E2E | ✓ RSVP | ✗ |
| Role elevated | + Create content | ✓ | ✓ Manage | ✓ Scoped |
| Suspended (member) | ✗ | ✗ | ✗ | ✗ |

Billing state also gates access. See [billing.md](billing.md#how-billing-state-gates-the-app).

## Feature-to-role matrix (SDLC v3)

✓ = full access, ~ = partial or needs a specific sub-role, blank = none.

| Feature | Guest | Member | Cell leader | Church admin | Domain admin | System admin |
| --- | --- | --- | --- | --- | --- | --- |
| View public sermons | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| View church feed | ~ | ✓ | ✓ | ✓ | ✓ | ✓ |
| Post to social feed | | ✓ | ✓ | ✓ | ✓ | |
| E2E chat (DM) | | ✓ | ✓ | ✓ | ✓ | |
| Submit prayer request | | ✓ | ✓ | ✓ | ✓ | |
| Give / tithe | | ✓ | ✓ | ✓ | ✓ | |
| Initiate member transfer | | ~ | | ✓ | ✓ | ✓ |
| Accept / decline transfer | | | | ✓ | ✓ | ✓ |
| Approve membership | | | | ✓ | ✓ | ✓ |
| Publish sermons / news | | | ~ | ✓ | ✓ | |
| View statistics dashboard | | | ~ | ✓ | ✓ | ✓ |
| Configure org structure | | | | | ✓ | ✓ |
| Knowledge quiz (compete) | | ✓ | ✓ | ✓ | ✓ | |
| Manage departments | | | | ✓ | ✓ | |

Whether a member can start their own transfer (the "~" above) is disputed. See
[open-questions.md](open-questions.md).

## Guest access control

- Each church sets guest access per content type. Suggested defaults: **on** for sermons, WOD and social feed; **off** for events, news, member directory and chat.
- The domain sets defaults, and each church can override them.
- Per-item overrides exist too: `allow_guest` on news articles and on `word_of_day` rows.
- **Salvation prompt:** guests see a tailored welcome. After they finish a sermon, they are invited to learn more, create an account and join a church. Each step is logged in `guest_interactions` (`view_sermon`, `salvation_prompt_shown`, `salvation_interest`, `account_created`).
- **Follow-up:** when a guest shows interest, the person responsible for guest follow-ups is notified. A "Visit this church" button creates a Visitor record from just a name and phone number.
- **Guest analytics:** visits, content consumed, sermons watched and the guest-to-member conversion rate. Evangelism leaders can see them at every level.

## Admin panels

Every admin role gets a **full native mobile panel** in the Flutter app. The
Laravel + Filament web panels are an extra power tool for bulk actions and
reporting.

Rules:

- The panel is a tab or bottom sheet inside the app, reached from Drawer → Admin panel. It is never a WebView, and it only appears for users with at least one admin-tier role.
- Each admin sees only the panel for their role and scope. Nothing leaks between levels.
- Critical actions take **3 taps or fewer**: approve member, publish content, send SMS, confirm payment, transfer member.
- Panels work offline. Queued actions sync later, and approval queues are cached.
- The panel adapts to scope. A zone admin with 30 members gets a simpler view than a system admin.
- Quick actions (approve all pending, send reminder, mark attendance) sit at the top.
- **Non-negotiable:** no admin feature is web-only. If a feature ships in Filament, its mobile equivalent ships in the same sprint. This is part of the Definition of Done for admin work.

What each role sees (App Flow v2):

| Role | Panel sections |
| --- | --- |
| `membership_verifier` | Pending approvals only. Approve, or decline with a reason. |
| `content_creator` | Own drafts, own content queue, scheduled publishing. No member access. |
| `dept_leader` | Department members, events, announcements, chat admin. |
| `evangelism_leader` | Programmes, encounters, follow-up assignments, conversion stats. |
| `cell_leader` | Cell members, attendance, chat admin, events. |
| `billing_admin` | Subscription status, invoice history, evMark payment, billable member count. |
| `church_admin` | Everything above, plus statistics, SMS blast, ministry roster, visitors, full content queue, member management. |
| `level_admin` | All churches in the level, church-creation approval, level SMS blast, level leadership. |
| `domain_admin` | All levels, transfer overrides, domain settings, billing model, white-label theme. |
| `system_admin` | Church verification, feature flags, audit log, version gate, PDPA requests. App Flow v2 says this is web panel only. Planning v6 also wants a mobile panel. See [open-questions.md](open-questions.md). |

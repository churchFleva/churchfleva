# App flow

How the app is navigated and how its screens behave. App Flow v2 is the source
of truth for this file. For the lifecycle states behind every gate, see
[membership.md](membership.md#lifecycle).

## Where features live

Every feature belongs in exactly one place, chosen by how often it is used and
what the user is trying to do:

| Placement | For | Contents |
| --- | --- | --- |
| **Bottom tab** | Things done every session | Home, Community, Chat, Profile |
| **Home quick links** | Important features used regularly but not daily | Evangelism, Quiz, Library, Giving, Prayer |
| **Hamburger drawer** | Full module lists, less frequent modules, admin | Sermons, Events, News, Live stream, Announcements, Directory, Birthdays, Visitors, Admin panel, Settings, Privacy, Data export |
| **Home strips** | Discovery | The latest item from each module, each with "See all" leading to the drawer screen |

One canonical location per feature. Quick-link features are **not** repeated
in the drawer. Sermons, News and Events are drawer screens rather than tabs:
opening the full list is a deliberate browse, while Home shows the latest
automatically.

## Bottom navigation: four tabs

App Flow v2 cut this from five tabs. Directory moved to a card on Home plus a
drawer entry, and "Social" was renamed **Community** because it covers posts,
prayer and forums as well as the feed.

| Tab | Contents |
| --- | --- |
| 🏠 **Home** | Top bar: ≡ on the left, 🔔 on the right. The content hub (see below). |
| 👥 **Community** | Status stories strip at the top. Social feed of followed people and the church. Quick access to Prayer, Forums and Directory. Post button. |
| 💬 **Chat** | A single conversation list with no sub-tabs. Search at the top. DMs and group chats (E2E) plus church channels (broadcast). |
| 👤 **Profile** | Profile card and edit, attendance heatmap, giving history, family unit, Settings and Privacy. |

### Drawer

Header: avatar, name, church and verified badge, then search.

- **Content:** Sermons, Events, News, Live stream, Announcements
- **Community:** Directory, Birthdays, Visitors
- **Admin** (role-gated): Admin panel
- **Account:** Settings, Privacy, Data export (PDPA)

## Entry paths

### Path 1: new user

Splash → Language (English or Kiswahili) → Sign in or sign up (phone with
`+255` by default or email, plus a password; or Google; or Apple; "Have an
account? Sign in") → OTP to verify the phone or email, once, at sign-up (valid
10 minutes, resend timer) → Profile setup (photo, full name, DOB, gender) →
Find church (Search, Nearby or QR tabs, with distance and
verified badge) → Pending ("Request sent… browse public content") → Verified
("You're a member!" → Home).

The default language is the device language if it is English or Kiswahili,
otherwise English. Users can always change it later.

### Path 2: returning user

Sign in with phone or email and password, Google, or Apple, then Home. No OTP
is needed after the first verification. A forgotten password is reset with an
OTP to the verified phone or email. The language, theme and other preferences stored in the
profile are restored on any new device.

### Path 3: guest

"Browse as guest" on the sign-in screen leads to churches with guest mode
enabled, then their public sermons, news and event info. Finishing a sermon
shows the salvation prompt: "Yes — I want to know more" or "Not now". A banner
keeps offering sign-in.

### Path 4: manual member linking

Five-factor identity check plus admin confirmation. See
[membership.md](membership.md#manual-member-linking).

## Home

The first screen after login. It is a preview layer, not a full list.

| Section | Source | Tap |
| --- | --- | --- |
| Header | Church name, verified badge, greeting by time of day ("Good morning, Grace" / "Habari za asubuhi") | ≡ opens the drawer. 🔔 opens notification history. |
| Word of the Day | Stacked levels: National → Province → Church (see [content-and-media.md](content-and-media.md#word-of-the-day)) | Full WOD with reactions and comments |
| Quick links | 5 fixed tiles: Evangelism, Quiz, Library, Giving, Prayer | The module screen |
| Directory card | Always shown to verified members | Directory |
| Sermons strip | Latest 2 sermons. Cover with blurhash. Audio, video or PDF badge. | Sermon detail. "See all" opens the list. |
| Events card | Next upcoming event with inline RSVP. A countdown appears within 24 hours. | Event detail with map, RSVP and check-in |
| News strip | Latest article with cover and category label | Article. "See all" opens the list. |
| Announcements | Pinned plus most recent, scoped to level | Expands the full text |
| Birthday card | Only on days with a birthday or anniversary, respecting privacy | Send a wish (opens a DM) |

SDLC v3 also suggests an inline play button with a progress ring on the sermon
card, a Download button on WiFi, and 2 or 3 social posts from people the member
follows. Home must answer, within 3 seconds, what is happening at church today.

## Directory

Reached from the Home card or the drawer. Browses the whole org tree from cell
to national. Built as described in [directory.md](directory.md).

- **Domain or level view:** the level's leadership (for example National Overseer and General Secretary) and its child nodes with church counts. **No member list** above church level.
- **Church profile:** verified badge, location and distance, Call and Map buttons, service schedule, leadership, "Request to join".
- **Member profile:** name, church and verification, Follow, Message, and fields shown according to the member's privacy settings (a private field shows 🔒 Private).

## Community

Stories strip, social feed with reactions (👍 ❤️ 🙏) and comments, and tiles for
Prayer, Forums and Directory.

- **Social feed:** text, image and video posts. Follow system with automatic follows of top leaders. Moderation queue, report and pin. Sections per department. SDLC v3 sends posts from **unverified** members to moderation, and lets churches turn on "moderate all posts".
- **Status updates:** 24-hour stories like WhatsApp, with view counts and private replies.
- **Prayer requests:** public (in the feed) or private (pastoral team only). Leaders respond "Praying ✓". Praise reports. Archived automatically after 30 days.
- **Forums:** open or invite-only per level, moderators, threads with up and down votes, pinned threads, reports.

## Chat

See [messaging.md](messaging.md). The conversation list groups Channels and
Direct messages. A DM thread shows "🔒 E2E encrypted", read receipts, and the
voice note and attachment buttons.

## Admin panel

Role-aware and never one giant dashboard. See
[roles-and-access.md](roles-and-access.md#admin-panels). The church admin
landing view shows Members, Pending, Events and Queue counts above the pending
approvals with Approve and Decline.

## Edge states

**Rule: never show a blank screen.** Every state has an illustration or icon, a
plain explanation, a main recovery action and a second option, all in the
member's `preferred_locale`.

| State | Trigger | Treatment |
| --- | --- | --- |
| No church found | Search, GPS or QR finds nothing, or the QR is invalid | "No churches found nearby…" with a request-to-add-church CTA and guest mode as a fallback |
| Church pending verification | Target church `status = 'pending_verification'` | The user can still ask to join and is notified once the church is verified |
| Approval waiting | `memberships.status = 'unverified'` | Amber banner on every screen and limited content. A Realtime subscription switches to full access on approval without a restart. |
| Membership declined | Admin declines with a reason | Red banner with the reason. Options: try another church or contact the admin. Status becomes `declined`. |
| Offline | No connection | Hive serves today's WOD, the last 10 downloaded sermons and recently viewed articles. Messages, check-ins and reactions are queued. An offline badge shows in the app bar. |
| Billing grace or suspended | Subscription state | Admins see an amber or red banner. See [billing.md](billing.md#how-billing-state-gates-the-app). |
| Empty lists | Nothing published yet | Illustration and "No sermons yet. Check back soon." Admins get a prompt to create the first item. |
| Chat key missing | `rsa_public_key IS NULL` | "Tap to regenerate". See [messaging.md](messaging.md#key-management). |
| Guest content disabled | For example `allow_guest_sermons = false` | "This church's content is for members only. Request to join to access." |
| Forced update | Installed version < `min_required_version` | A screen that blocks everything, explains the change and deep-links to the store. It cannot be bypassed. A soft banner handles optional updates. |
| Member suspended | `memberships.status = 'suspended'` | Red banner with the reason. All access revoked except viewing their own profile. |
| Manual link failed | The 5-factor check fails | "Please contact your church admin…". The admin can confirm manually. |

## Key workflows

### New member, first Sunday (SDLC v3)

1. Download the app. Splash (ChurchFleva or the white-label logo) → language → "Join a church". About 5 seconds.
2. Phone number and password → SMS OTP (verifies the number, once) → name and optional photo, in under 60 seconds. Google and Apple one-tap also work. (SDLC v3 said "no password, ever"; superseded, see [open-questions.md](open-questions.md) #15.)
3. Discover the church by search, QR on the notice board, or Near me (map).
4. Waiting room: "A leader at [Church] will verify you shortly." Guest content is available straight away, plus an onboarding checklist teaser.
5. Verified: push and banner "Welcome to [Church] family! ✓", a confetti animation, and the checklist: complete profile → join a cell → follow your pastor → attend your first event.

### Admin: Sunday service check-in

1. Events → today's service shows "Check-in OPEN" → Manage check-in.
2. **QR mode:** the camera scans the member's in-app QR. Their name and photo flash for a second with a green ✓. Works offline and is queued. Scan to confirmation must take under 500 ms.
3. **Manual count mode:** for feature-phone or offline members, counters for Men, Women, Youth and Children. A GPS geofence confirms the admin is on site. Submitted at the end of the service.
4. Closing check-in generates attendance stats immediately. Province and national see the aggregate live, and the admin home widget compares it with last Sunday.

### Guest → salvation → membership

1. A guest browses anonymously and interactions are tracked silently. After a finished sermon, a warm, unobtrusive salvation card appears.
2. "I want to know more" asks for name and phone. The church's evangelism leader is notified ("A guest wants to connect"), and a Visitor record is created and assigned for follow-up.
3. After follow-up, the guest registers. The account is linked to the earlier interaction, and the conversion is credited to the evangelism programme that triggered it. Stats roll up.

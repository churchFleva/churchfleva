# Open questions

These are places where the three planning documents disagree with each other,
contain internal mistakes, or differ from the code. Until the product owner
decides, follow the precedence rule in [README.md](README.md#source-documents):
Planning v6 for scope and data, App Flow v2 for navigation and screen behaviour,
SDLC v3 for process.

When an item is settled, record the decision here and update the topic doc.

## Conflicts between the sources

| # | Topic | Planning v6 | App Flow v2 | SDLC v3 | Working assumption |
| --- | --- | --- | --- | --- | --- |
| 1 | Bottom navigation | — | **4 tabs**: Home, Community, Chat, Profile. Explicitly revised. | 5 tabs: Home, Church, Community, Chat, Me/Admin | 4 tabs (App Flow v2) |
| 2 | Brand palette | Teal `#094859` and green `#0A841F`, with full light and dark tokens | — | Navy `#0f1e35` and Gold `#c9a84c`, Playfair Display and DM Sans | Teal and green, which the code already uses. Typeface still undecided. |
| 3 | Member self-requested transfer | "Members cannot initiate their own transfer" | — | Allowed: source admin approves, then target admin, with a 30-day cooldown. Schema has `pending_source` and `initiator_role = 'member'`. | Admin-only for now. Keep the schema able to support self-requests. |
| 4 | Members during **grace** | Read-only: no posting, reactions, check-ins or chat. Admins see only billing. | Members have every feature. Admin is read-only (no SMS blasts, no approvals). | — | Undecided. App Flow v2 also says "members always have free access". |
| 5 | Members during **suspension** | Suspension screen with no content | Members keep existing content and chat. Admin is locked. | — | Undecided |
| 6 | Trial length and banner | 30 days by default, banner in the final 7 days. The state card, however, says "60 days" with a "banner from day 45 of 60". | 30 days, reminders at 14, 7, 3 and 1 days | — | 30 days. Banner and reminder timing configurable. |
| 7 | System admin mobile panel | Every admin, including system admin, gets a mobile panel | System admin is web panel only | Web panel in Step 1 | Web first. Decide whether the mobile panel is needed. |
| 8 | When E2E keys are generated | On first app launch | When membership is verified | — | Generate on first launch so keys exist before verification. Confirm. |
| 9 | Library payments | Manual M-PESA proof, checked by the billing admin | — | "M-PESA API integration" for the library | Manual proof (Planning v6) |
| 10 | OTP format | Not stated | 4-box mock-up, valid 10 minutes | 6-digit SMS OTP | Use whatever Supabase Auth sends (6 digits by default) |
| 11 | Sprint plan | Sprints 0–8 (newer) | — | Different order for Sprints 1–6 | Planning v6 |
| 12 | Transfer of member roles | "Old roles cleared, verified status retained" | "Source roles cleared on acceptance" | Same, and the target admin assigns cell and department | Consistent. Listed here only because of #3. |
| 13 | Mobile tooling | "FlutterFlow + Flutter" | — | "FlutterFlow for UI screens" | **Superseded.** The repo moved to plain Flutter (commit `b2dc053`). |
| 14 | Monthly billing invoice | "Billed every 30 days" and "invoice generated on the 1st of each month" | — | — | Decide: calendar month or 30-day cycle from the start date |
| 15 | Passwords and sign-in methods | — | Phone OTP, Google or Email | "No password, ever": phone OTP or Google one-tap | **Decided (November 2026):** accounts have a password. OTP is only for the first verification of the phone number or email (and for password reset). Sign-in is phone or email plus password, Google, or Apple. Sign in with Apple is also required by the App Store because Google sign-in is offered. |

## Gaps inside the documents

- **Role list.** Planning v6 says "all 9 roles". The documents name more: system, domain, level, church and billing admin; content creator; membership verifier; evangelism leader; department leader; cell leader; verified member; guest. The canonical `memberships.role` values and how they map to JWT claims still need defining.
- **One JWT role claim versus roles per level.** SDLC v3's RLS examples read `auth.jwt() ->> 'role'` and `'church_id'`. A user can hold several roles at several levels and can serve leadership roles in other churches, so one claim cannot express that. RLS likely needs helper functions that look up `memberships` (with care for performance), or custom claims holding arrays.
- **5-factor manual linking.** The name match is factor 1 and is checked before the form. The form then asks four questions. The DOB, church, phone and gender checks reveal whether a record exists, so they need rate limiting to stop people probing for records.
- **Same-domain transfer check.** SDLC v3 puts a subquery in a `CHECK` constraint, which Postgres does not allow. Use a trigger or the RPC. See [membership.md](membership.md#schema).
- **Block type count.** "13 types" versus 14 listed (including `gallery`).
- **`subscription_config`** mixes global defaults with per-tier rows. Split it into config and pricing tiers.
- **Naming:** `org_units` vs `churches`, `profiles` vs `members`, `rsa_public_key` vs `public_key`, `domain_theme` vs `domain_themes`. See [data-model.md](data-model.md#naming-inconsistencies-to-settle-in-phase-2).
- **Guest WOD and sermons** depend on per-type church toggles (`allow_guest_sermons`) and per-row `allow_guest`. Decide which one wins.
- **Sermon clips:** Planning v6 lets members and leaders create clips. SDLC v3 says an admin selects them.

## Plan vs code

The current code (November 2026) differs from the target architecture in these
ways. They are deliberate starting points, not bugs. Each needs a decision
before the related feature is built.

| Area | Plan | Code today |
| --- | --- | --- |
| State management | Riverpod | No Riverpod. App state lives in `AppStateNotifier` with `go_router`. |
| Routing | Not specified | `go_router` |
| Local storage | Hive, plus SQLite for chat | `shared_preferences` |
| Localisation | ARB files (`app_en.arb`, `app_sw.arb`), instant switching | `flutter_localizations` is a dependency. No ARB files yet. |
| Theme | `AppTheme.light()` and `dark()` using `colorScheme` tokens | `AppColors.of(context)` with palette fields inherited from FlutterFlow (`primaryText`, `alternate`, `accent1–4`) |
| Navigation | 4-tab shell and drawer | Routes: splash, authentication, complete profile, home, pilot |
| Monitoring and OTA | Sentry and Shorebird from Sprint 1 | Not added yet |
| Backend repos | Separate migrations and dashboard repositories | Not present here |

# Membership

How people join a church, get verified, link a manual record to a smartphone
account, and move between churches.

## Lifecycle

```
0 Guest ──sign up──▶ 1 Authenticated, no church ──join──▶ 2 Unverified
                                                              │ approve
                                                              ▼
            5 Suspended / transferred out ◀── 4 Role elevated ◀── 3 Verified
```

| State | Data |
| --- | --- |
| 0 Guest | No `auth.users` row and no `profiles` row. Interactions are tracked anonymously in `guest_interactions`. |
| 1 Authenticated, no church | `auth.users` row created. A trigger creates the `profiles` row. No `memberships` row yet. |
| 2 Unverified | `memberships.status = 'unverified'`. Admins are notified. A pending banner shows on every screen. Chat, RSVP and giving are locked. |
| 3 Verified | `status = 'verified'`. Full access. Home fills with church content. E2E chat keys are generated. A push confirms it to the member. |
| 4 Role elevated | `memberships.role` updated. The admin panel and content creation unlock. |
| 5 Suspended / transferred | `status = 'suspended'` with a `suspension_reason`, or `'transferred_out'`. A declined join request sets `'declined'`. |

## Registration

1. **Sign up** with a phone number, email or Google. OTP verification applies to every method. The profile is created in Supabase Auth.
2. **Choose a church** by name search, nearby (GPS) or QR code. The user becomes an unverified member and sees that church's guest-permitted content straight away.
3. **Approval.** Everyone with the "verify membership" permission is notified. On approval, the member gets the verified badge and full role-based access. The app switches live through a Realtime subscription, with no restart.
4. **Church not found.** Only a Senior Pastor, or a delegate they nominate, can create a church. A delegate must supply the pastor's details for system admin confirmation. The church stays semi-active (`pending_verification`) until a system admin verifies it and it gets the verified badge. Users can still ask to join a pending church and are notified once it is verified.

On verification, every new church or domain starts a free trial. See [billing.md](billing.md).

## Manual member linking

Members without smartphones are registered by an admin (`is_manual_member`).
They count in every report but not in the billable member count. When they later
get a smartphone, their new account is linked to the existing record. The
same linking covers children and other dependants added by a guardian; see
[onboarding.md](onboarding.md) for every scenario and the schema changes it
needs.

**Data rule (App Flow v2 fix):** the manual profile's `profiles.id` is referenced
everywhere: memberships, attendance, giving. Linking **never replaces it**. The
new `auth.users.id` is written to `profiles.auth_user_id`, so every foreign key
stays intact and no duplicate profile is created.

Flow:

1. The new user enters their three official names. An exact match against an existing record starts the linking flow. "Not you? Create new account" is always offered.
2. The user answers the identity checks.
3. The church admin gets a push ("Grace Mwangi is linking a smartphone account to your church record") showing which factors matched, and taps **Confirm link** or **Not the right person**. Confirming writes an audit log entry.
4. On success, all history is kept and `is_manual_member` is cleared.

| Factor | Checked against |
| --- | --- |
| 1. Full name (3 names) | Exact string match on `profiles.full_name` |
| 2. Date of birth | Exact match on `profiles.date_of_birth` |
| 3. Church | `memberships.unit_id` |
| 4. Phone, last 4 digits | `profiles.phone` |
| 5. Gender | `profiles.gender_id` |
| + Admin confirmation | Push to church admin, audited |

If verification fails, the user sees: "We couldn't verify your identity. Please
contact your church admin". The admin can then confirm the link from their panel
without the user going through the flow again.

Step 4 adds USSD registration for feature phones (`*152*CHURCH#`). The same
deduplication applies when those members later get smartphones.

## Member transfer

Moving a member from one church to another **within the same domain**.
Cross-domain transfers are not allowed and need re-registration (except for the
system admin's emergency tool). A pastor moving churches is a transfer too.

### Who can do what

| Actor | Can |
| --- | --- |
| Source church admin | Start a transfer for any of their members to any church in the domain. A reason is required, minimum 10 characters. Can cancel before the target accepts. |
| Target church admin | Accept, or decline with a required reason. Has 48 hours before auto-escalation to the domain admin. |
| Domain admin | Start transfers between any domain churches, override declines, handle escalations, bulk transfers (church closure or split). |
| System admin | Emergency transfer across domains (fraud, safety, data correction). Still audited. Notifies both admins and the member. |
| Member | Disputed. Planning v6 says members cannot start their own transfer. SDLC v3 allows a self-request from Settings, which needs source-admin approval first and has a 30-day cooldown after rejection. See [open-questions.md](open-questions.md). |

### Admin-initiated workflow

1. **Start.** Member profile → Transfer → search domain churches → select the target → write the reason → confirm. This creates `member_transfer_requests` with `status = pending_target`. The member is notified.
2. **Notify the target.** Push plus an in-app badge. The request card shows photo, name, phone, join date, current cell, reason and how many transfers the member has had before.
3. **Accept.** `status = accepted`. In one Supabase transaction, the member's church changes, old roles are cleared, and the new membership is created as **verified** with no re-verification. The target admin assigns a cell or department. The member gets "Welcome to [Church B]!".
4. **Decline.** `status = declined` with a reason. The source admin and member are notified, and the case is flagged on the domain admin dashboard. If the domain admin overrides, step 3 runs and the override authority is logged.
5. **Audit.** Every transfer records initiator, source, target, reason, approver chain and timestamps. Admins (not other members) can see a member's transfer history. It is included in domain statistics CSV exports.

### What moves with the member

| Moves | Does not move |
| --- | --- |
| Identity profile (name, photo, phone, email, DOB) | Church-specific roles. The target admin re-assigns them. |
| Verified status | Cell and zone memberships at the old church |
| Attendance history (read-only archive, visible to the domain admin) | Old church content. Posts stay attributed and are reached through the old church's feed. |
| Evangelism credits | Pending membership requests, which are cancelled |
| Library purchases | |
| Chat DM history (keys are on the device) | |
| Quiz scores and badges | |

Unverified members cannot be transferred. They must be verified first.

### Schema

```sql
CREATE TABLE member_transfer_requests (
  id                 uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  member_id          uuid NOT NULL REFERENCES profiles(id),
  source_church_id   uuid NOT NULL REFERENCES churches(id),
  target_church_id   uuid NOT NULL REFERENCES churches(id),
  domain_id          uuid NOT NULL REFERENCES domains(id), -- both churches must share it
  initiated_by       uuid NOT NULL REFERENCES profiles(id),
  initiator_role     text NOT NULL,  -- church_admin | member | domain_admin | system_admin
  reason             text NOT NULL,
  status             text NOT NULL DEFAULT 'pending_source',
                     -- pending_source | pending_target | accepted | declined | cancelled
  source_approved_by uuid REFERENCES profiles(id),
  source_approved_at timestamptz,
  target_approved_by uuid REFERENCES profiles(id),
  target_approved_at timestamptz,
  decline_reason     text,
  override_by        uuid REFERENCES profiles(id),
  completed_at       timestamptz,
  created_at         timestamptz DEFAULT now()
);
-- RLS: readable by source admin, target admin, domain admin, system admin and the member.
```

SDLC v3 enforces "same domain" with a `CHECK` that contains a subquery. Postgres
does not allow subqueries in `CHECK` constraints, so enforce it with a trigger
or inside the RPC that creates the request.

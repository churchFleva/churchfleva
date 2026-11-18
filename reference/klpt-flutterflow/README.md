# churchFleva-KLPT (FlutterFlow reference)

A verbatim copy of the code that FlutterFlow generated for the older
**churchFleva-KLPT** project (`church-fleva-265ovr`), taken from its read-only
code view on 18 November 2026.

It is here as a record of what was being built: the screens, flows and ideas.
It is **not** part of the app and is not meant to compile. Most of the flow and
UI/UX will be redesigned; use this to see the intent, then build the new
version in `lib/`.

## Contents

| Folder | What | Count |
| --- | --- | --- |
| `pages/<name>/` | Page `widget.dart` and `model.dart` | 111 |
| `components/<name>/` | Component `widget.dart` and `model.dart` | 114 |
| `custom_functions/` | One file per custom function | 69 |
| `custom_widgets/` | One file per custom widget | 36 |
| `pubspec.yaml`, `firestore.indexes.json` | Project config | 2 |
| `_inventory/` | Side-panel list and a page navigation graph | |

## Not included

FlutterFlow's code view does not show the shared generated files, so these are
missing: `flutter_flow/*` helpers, `backend/` table classes and data types
(for example `StatesStruct`, `ChurchesStruct`), app state, and custom actions.

## Worth knowing

- **Onboarding and churches:** custom widget `ConnectToChurch` (find a church
  by province, "church not listed", create a church as Senior Pastor or on
  their behalf), pages `welcomingPage`, `signInSignUpOptions`,
  `connectToChurch`, `complete_user_registration`, `ChurchSetup`.
- **Guests:** `guestHomePage`, `searchChurches`, `selectChurch`,
  `visitChurch`, `viewChurch`, `AllChurchesMapView`.
- **Directory-style views:** `HQLeaders`, `stateLeaders`,
  `localChurchLeaders`, `churches`, `cellView`, `dptView`, `grpView`,
  `familyView`.
- **Large features:** `ManageChurch`, `UserProfile`,
  `ManageRolesAndPermissions`, chat (`ChatPage`, `MessageBubble`, ...),
  stories and reels, appointments, library, billing, evangelism.
- **Older database.** KLPT reads tables such as `states`,
  `church_memberships`, `leadership_roles` and `user_full_view`. The current
  schema in `supabase/migrations` uses `org_units`, `memberships`,
  `leadership_assignments` and others, so anything ported needs its data layer
  rewritten.

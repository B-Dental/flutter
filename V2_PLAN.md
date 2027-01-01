# B-Dental v2.0 plan

Rule for v2.0: same API calls, same request bodies, same features and flows. The UI is rebuilt.
Bugs are fixed only where approved in the "Fixes that change behaviour" table.

## How this was tested

- Read all of `lib/` and ran `flutter analyze`.
- Ran the app in a browser from a scratch copy, with Firebase startup skipped and the `CardTheme` error fixed.
- Used a local mock API shaped like the calls in the controllers. The real backend was only checked signed out (it is up, returns 401 correctly, CORS is open).

Not tested: real data while signed in, photo upload, push notifications, an Android build, running on Windows.

## What is wrong today

### Blocks the app

| # | Problem | Where | Evidence |
|---|---|---|---|
| A1 | Uncommitted theme edit does not compile: `CardTheme` must be `CardThemeData` (2 places) | `lib/themes.dart:24`, `:152` | Analyzer, web and Windows builds all fail |
| A2 | Default server is a LAN address, and a URL typed in the dialog is lost on restart | `lib/main.dart:22`, `url_input_dialog.dart` | Code |
| A3 | Firebase Messaging starts before `runApp` on every platform, but has no Windows plugin, so Windows should fail at startup | `lib/main.dart` | Code and plugin list, not run |

### Wrong behaviour

| # | Problem | Where | Evidence |
|---|---|---|---|
| B1 | **Wrong record shown.** Visit 3 > patient > Visit 9 shows Visit 3 again. Delete or edit there would hit the wrong visit. Patient and payment details use the same pattern | `Get.put` in `lib/pages/details/*` | Reproduced for visits |
| B2 | **One tap deletes** a patient, visit or payment with no confirmation | `nav_bar.dart:44` | Reproduced for a visit |
| B3 | Deleted item stays in the list until a reload | `delete_controller.dart` | Reproduced |
| B4 | Update Visit shows "Date: (Not Selected)" although the date is loaded | `visit_create_controller.dart:75` | Reproduced |
| B5 | Phone can be edited on Update Patient, but the change is silently dropped | `patient_create.dart:48` | Reproduced |
| B6 | `checkToken` is inverted: a *valid* token triggers a redirect, so every home screen loads twice after login | `home_controller.dart:40` | Reproduced |
| B7 | Amount such as `25,000` reports "Network error occurred" | payment and visit create controllers | Reproduced for payments |
| B8 | Whole-number amounts crash the list on web (grey box). Android and Windows are not affected | `visit_card.dart:43`, `payment_card.dart:56` | Reproduced |
| B9 | Session is wiped 30 minutes after login, even in mid-use; saving a form after that throws with no message | `auth_controller.dart:51`, `getString("jwt")!` | Code |
| B10 | Submit stays enabled while saving a patient or payment, so a double tap can create duplicates | `update()` without the button's id | Code |
| B11 | Any error on a details page (even "not found") sends the user back to the start | `*_details_controller.dart` | Code |

### Unfinished

- Sign Up page: the button does nothing, and no screen links to it. Login shows a hardcoded phone number instead.
- Doctor profile: the edit button does nothing.
- Case photos: fullscreen, delete and info buttons do nothing.
- Push notifications: no device token is sent to the backend, so it cannot target a doctor. Tapping a notification does nothing.
- `lib/utils/http_request.dart` is empty; HTTP code is copied across the controllers.

### UI

- Long names overflow cards. Long visit names stretch a card to about 200 px.
- Only the small info icon opens a card, not the card itself.
- No loading, empty or error states: a slow or failed load looks like an empty list.
- Fixed 200 px scroll boxes inside scrolling pages.
- Inactive tabs are almost invisible in dark mode. Cyan on teal buttons is hard to read.
- Fields have only a hint, so the label disappears once filled.
- The icon on the round add buttons is invisible in light mode.
- Amounts have no thousands separators.
- On wide screens everything stretches edge to edge.

## Fixes that change behaviour (approved and applied)

Covered by `test/fixes_test.dart`, except A3. `test/requests_test.dart` locks in every request body and also passed on the old code.

Choices made while applying them:

- B7: `25,000` is read as 25000. Anything unclear, such as `1,5`, is refused.
- B9: the 30 minute timer is gone. Only a 401 signs the user out, so sessions last as long as the backend token.
- B9: a server error on a home list shows a message and stays there. Before, it sent the user back to the start.
- A2: logging out keeps the saved server address.
- A3: push notifications start only on Android and iOS.

| Fix | Recommendation |
|---|---|
| B1 each details page gets its own controller | Yes, data safety |
| B2 confirm before delete | Yes, data safety |
| B3 refresh the list after delete | Yes |
| B4, B5, B7, B8, B10 form and display fixes | Yes |
| B6 redirect only when the token is invalid | Yes |
| A2 default to `https://b-dental.albitar.dev`, remember a custom URL | Yes |
| B9 sign out when the server says 401, not on a timer | Depends on backend token lifetime |
| B11 stay on the page and offer Retry | Yes |

## Phases

**0. Safe base.** Fix A1, commit the pending work, branch `v2`. Untrack `android/app/.cxx` (250 generated files). Skip Firebase where unsupported. Get an Android build working.
*Done when:* analyzer has no errors, and web, Windows and Android all start.

**1. Safety net.** Tests against a mock API that lock in today's requests (URL, method, body) for every controller.
*Done:* tests pass on the old UI, so "no logic changed" can be proven later.

**2. Approved fixes.** Done.

**3. Design system.** Done. Material 3 theme from one teal seed, light and dark. Shared pieces: app bar, list tile, form field, date field, amount text, confirm dialog, loading/empty/error views.

**4. Screens.** Done, and checked with mock data only. `test/layout_test.dart` opens every screen at three sizes with long names.
1. Login, with server address under a small settings icon
2. Home: navigation bar on phones, side rail on wide screens
3. Patients, Visits, Payments: fully tappable rows, pull to refresh, real scrolling lists
4. Patient, visit and payment details: app bar with edit and delete, no nested scroll boxes
5. Create and edit forms: labels, inline errors, number keyboards
6. Doctor profile

*Done when:* phase 1 tests still pass, and each screen is checked at phone and desktop width, light and dark, with long names.

**5. Release.** Version 2.0.0, real signing key (release builds currently use the debug key), final pass on the real backend.

## Left out of v2.0 (new features, not UI)

Sign up, profile edit, photo fullscreen/delete/info, push token registration. In v2.0 the dead buttons are hidden. Each needs its backend endpoint confirmed first.

## Needed from you

1. Platforms to ship: Android only, or also Windows, web, iOS?
2. Arabic and right-to-left support in v2.0?
3. How long a login token lasts on the backend.
4. Is the data on `b-dental.albitar.dev` real patients or test data?

# Net Z — connected local application

Flutter app, customer website, web administration and one persistent backend. This is a working development edition with synthetic data, **not a finished production platform**. Payments and external deliveries are disabled.

## Open

Run `./START_NET_Z.ps1` in PowerShell from this folder. The launcher installs missing Node dependencies, builds Flutter when needed, starts the server and opens the app. Use `-Rebuild` after mobile source changes, `-NoBrowser` to start without opening a tab, or `-Port 8096` for another local port.

- App: http://localhost:8095/app/
- Website: http://localhost:8095/
- Admin: http://localhost:8095/admin
- Local staff credentials: `platform/data/LOCAL_ACCOUNTS.txt`. Generated once; ignored by Git. Keep this file private.

Create a personal account from the app. Email verification and password recovery are not configured, so use **test information only**. Staff accounts are separate synthetic operator fixtures. The platform owner has oversight and role assignment; retail editing requires the explicit commerce role.

## What is connected

- Account registration/sign-in, six illustrated avatars, gallery/camera picker, preview/crop and durable own-profile save.
- Shared court availability, server-priced quote, temporary court hold/countdown, resumable checkout, accepted terms, single-hour demo reservation, cancellation and web maintenance blocks.
- Public hosting, join requests, host acceptance, capacity checks, close/reopen, leave and accepted-participant conversation.
- Academy hub with 3D PNG art, coach/batch discovery, demo seat approval, court-backed classes, private leave, class attendance and coach assessments. See [academy implementation and walkthrough](NET_Z_Academy_Build_Status.md).
- Store search/categories, bag, pickup/delivery demo order, server prices and stock, commerce-only catalogue updates and fulfilment simulation.
- Public score feed, assigned umpire point/undo with version conflicts, tournament interest registration.
- Personal activity, in-app notifications, support tickets, role grants/revocation and operational audit records.

All these use `platform/server.mjs` and the same SQLite file. Website/app changes are visible across surfaces after refresh; app data and public scores poll every five seconds. Admin refresh is explicit to avoid replacing forms mid-edit. No real push/SMS/email, courier, payment, GPS, streaming video or official ranking service is connected.

Booking now follows **Review reservation → Hold this court → accept the displayed terms → Confirm demo reservation**. Resume an active checkout from your account's Bookings or Calendar. Venue operators see branch-scoped holds under Court operations. Three-minute quotes and five-minute holds are development fixture values, not approved commercial policies. See [the checkout contract](platform/BOOKING_CHECKOUT.md) for API, expiry and recovery boundaries.

## Source layout

The latest [UI and motion review](NET_Z_UI_Review.md) covers 30 connected screens/states, larger-text checks, shared animation behavior and saved review images. An exported Flutter motion preview is in `netz-mobile-prototype/test/ui-review/rally-motion.gif`.

| Location | Purpose |
|---|---|
| `netz-mobile-prototype/lib/main.dart` | Connected Flutter entry point |
| `netz-mobile-prototype/lib/connected*.dart` | Connected app screens |
| `netz-mobile-prototype/lib/api.dart` | Shared client, session state and refresh isolation |
| `netz-mobile-prototype/lib/design.dart` | `MobileSize`, shared components, custom badminton/service icons and animated dock |
| `netz-mobile-prototype/lib/prototype.dart` | Preserved earlier design-only prototype, separate entry point |
| `platform/web/` | Responsive customer website and web-only administration |
| `platform/server.mjs`, `platform/db.mjs` | Local HTTP API, permission checks, transactions and schema/fixtures |
| `platform/test/`, `netz-mobile-prototype/test/` | API integration and Flutter regression/layout tests |
| `NET_Z_Connected_Build_Status.md` | Exact implementation boundaries, document review and remaining scope |

## Run and verify manually

Requirements: Node.js 22.17+ (this build used 22.17.1), Flutter compatible with Dart 3.13+ (this machine has Flutter 3.47.5 at `C:/Users/admin/develop/netz-flutter-sdk`). Node's SQLite API is experimental in this installed runtime. Versions are implementation evidence, not recommendations for a future production deployment.

```powershell
# Shared backend and website
cd platform
npm ci
npm test
npm start
```

```powershell
# In another terminal, from the workspace root
cd netz-mobile-prototype
& 'C:/Users/admin/develop/netz-flutter-sdk/bin/flutter.bat' pub get
& 'C:/Users/admin/develop/netz-flutter-sdk/bin/flutter.bat' analyze
& 'C:/Users/admin/develop/netz-flutter-sdk/bin/flutter.bat' test
& 'C:/Users/admin/develop/netz-flutter-sdk/bin/flutter.bat' build web --release --base-href /app/ --no-web-resources-cdn
```

The server serves that Flutter build under `/app/`. Serve all browser surfaces from the same origin. Native source scaffolds exist, but Android/iOS builds and device testing are unfinished; no APK/IPA is included. Production requires HTTPS, deployed services and native signing/distribution setup, with `--dart-define=API_URL=https://your-api-host`.

For Android development after installing the Android SDK and attaching an authorised device/emulator, run `adb reverse tcp:8095 tcp:8095`, then `flutter run --debug`. The native default is `http://127.0.0.1:8095`; only the Android **debug** manifest permits local HTTP. The API can keep its loopback binding and localhost host checks. This setup is configured but not device-tested here. See Android's [reverse-port-forwarding guide](https://developer.android.com/develop/ui/views/layout/webapps/access-local-server) and [network security configuration](https://developer.android.com/privacy-and-security/security-config). iOS device development needs a reachable HTTPS API and a Mac/Xcode environment. Its camera/photo purpose strings follow the [Flutter image picker requirements](https://pub.dev/packages/image_picker).

To run the preserved visual concept separately: `flutter run -t lib/prototype.dart`. Its simulated account/role selectors never become real backend grants.

## Data and deployment boundary

`platform/data/netz.sqlite` persists local accounts/activity. Six staff accounts, four synthetic branches with twelve courts, three products and one demonstration tournament/match are seeded. The earlier ten-student scenario is **not** automatically imported. An academy block is seeded for the next day at first database creation; it is not a recurring class generator.

The service binds to loopback and accepts localhost hosts. Keep it local. Password hashes use scrypt, sessions use random hashed tokens, browser cookies are HttpOnly/SameSite, mutations check origins, and server operations check grants. These controls and tests are not a security audit. Production identity/recovery/MFA, guardian/privacy policy, encrypted/object media storage, migration tooling, backup/recovery, monitoring, financial workflows and independent review remain necessary.

Unsettled financial, academy and eligibility rules remain open in the planning documents. The local demonstration does not choose those policies on the owner's behalf.


Student-dashboard milestone (11 November): 44 Flutter tests and clean analyzer. Enrolled students open directly into My Academy, with coach reports, timetable, attendance, progress, leave requests, class switching and their batch/coach details. People without an active batch keep Explore. Release evidence is recorded in `NET_Z_Academy_Build_Status.md`. Open `/app/#academy` after starting the local server. The academy guide distinguishes working local features from pending paid-plan/guardian/advanced lifecycle work.

Student flexibility: [one-class switching](platform/ACADEMY_CLASS_SWITCHING.md) keeps the regular batch and allows three successful switches per India-time calendar month, with no unused carryover. Open Academy → Timetable (or Switch a class) → Switch this class. Demo Arjun 1’s existing Footwork report is available at Academy → Coach reports.


Competition demo: **Academy → Matches & rankings** shows student tournament/test/trial scores and separate demo season rankings. **Coach studio → Test & trial matches** creates training matches and umpire links. **Web admin → Tournaments & matches** manages singles/doubles entries, knockout draws, match-specific links and result approval. Browser umpiring needs no account or app install. See [competition guide](platform/COMPETITIONS.md) for demo rules, accounts, tests and limits. Latest regression: 49 Flutter tests / 46 backend tests; analyzer clean. Public cross-device links need deployment; a custom domain can be added later.

Latest competition web release build passed (141.3 seconds). Refresh `/app/` to load the new match workspace.

Latest Home visual update: colourful 3D banner/court/coaching/membership artwork with pastel cards. All 49 Flutter tests passed, analyzer clean, release build passed in 73.0 seconds. Refresh `/app/`; exact artwork prompts and provenance are in `netz-mobile-prototype/assets/home-3d-art.md`.

Latest Games visual update: matching 3D community, hosting and discovery icons, pastel banners and a refreshed empty state. All 49 Flutter tests passed, analyzer clean, release build passed in 116.0 seconds. Refresh `/app/` and open Games. Exact artwork prompts and provenance: `netz-mobile-prototype/assets/games-3d-art.md`.


Latest match centre visual update: 3D live shuttle, tournament trophy and umpire-link artwork with pastel cards and gentle motion. All 49 Flutter tests passed, analyzer clean, web release built in 82.0s. Refresh `/app/` and open Tournament. Artwork prompts/provenance: `netz-mobile-prototype/assets/match-3d-art.md`.


Latest Home lower-card update: Play together and Your game plan now have matching 3D community/planner illustrations. All 49 Flutter tests passed, analyzer clean, web release built in 73.3s. Refresh `/app/` and scroll down Home. Artwork details: `netz-mobile-prototype/assets/home-activity-art.md`.


Latest Venues visual update: colourful 3D decorative headers and mint/lilac/blue descriptors; original venue photographs retained. All 49 Flutter tests passed, analyzer clean, release built in 70.4s. Refresh `/app/` and open Venues.


Latest opening update (12 November): a three-second original-logo contour assembly, staggered NET reveal and soft light sweep. No racket, shuttle, court or badminton tagline in the intro. The final logo is your unchanged original artwork. Skip/reduced motion remain; use profile logo replay to watch again. All 52 Flutter tests passed, analyzer clean, web release built in 54.7s. Refresh `/app/`. Preview: `netz-mobile-prototype/test/ui-review/opening-signature/net-z-signature-preview.gif`.

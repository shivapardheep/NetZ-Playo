# Net Z academy — connected local implementation

Updated 14 November 2026. This records implemented features and evidence. The full academy lifecycle remains governed by `NET_Z_Academy_Enrolment_and_Training_Lifecycle.md`; this local demo is not a paid academy launch.

## Available now

| Area | Connected behavior |
|---|---|
| Academy discovery | Colourful Flutter hub, 3D PNG illustrations, level filter, batch details, coach directory, branch enquiries, monthly/session-package labels. Three clearly synthetic starter batches, all at Rajajinagar with the existing demo coach. |
| Batch requests | Signed-in users request a place once per batch. A branch manager grants admission privileges to named staff. Staff admit an existing account or an adult demo learner into a chief-published batch with a future class and space. Admission checks guest seats and timetable conflicts atomically. Approval means a **demo seat**, not paid entitlement. |
| Batch creation | The branch chief coach publishes a batch with an assigned coach, level, capacity, focus, programme type and first dated class. Staff can call the chief and request another time. Their batch picker refreshes while open. Branch scope and coach grant are checked server-side. |
| Dated classes | Web staff schedule explicit one-hour occurrences within 90 days. Each checks shared court allocations, coach/batch conflicts and enrolled learners' other academy classes, then reserves the court and snapshots the roster in one transaction. No invented repeating dates. |
| Calendar | Approved learners see their dated classes in both the academy timetable and shared personal Calendar. Upcoming and history filters show attendance and cancellation states. A pending application does not create class obligations. |
| Cancellation | Scoped web staff cancel scheduled classes. Only that class's court allocation is released; learners are notified; completed classes cannot be cancelled. Cancellation does not mark an absence. |
| Class leave | Learners request leave before their own class starts. The branch chief coach or an assigned head coach with leave-review access reviews it. Leave is private; approval does not freeze money or credits. |
| Coach studio | Assigned coaches see their batches, rosters, classes and leave requests. No branch-wide access to other coaches' batch learners. Exact assignment and current grants are checked on each operation. |
| Team and records | Branch managers create staff logins and select admission and time-request privileges independently. The chief creates coach accounts, delegates branch-student, scheduling, leave and training-match privileges to head coaches, and can view student details across assigned branches. Coaches, assistant coaches and senior coaches record attendance and private remarks for their own learners. Ordinary coaches cannot manage training matches or decide leave. |
| Student documents | Admission generates the student ID, admission receipt and enrolment certificate. Each recorded payment generates one receipt. Saving a custom award generates its certificate. Profile lists downloadable documents directly, with the full list in My documents. PDFs use the student’s uploaded photo, selected portrait, or initials when neither is set. Profile picture changes refresh the PDFs. The 54 × 85.6 mm vertical ID uses centred typography on both sides and a centred 15.4 × 19.8 mm portrait with a 7:9 crop at actual print size. The card and the portrait A4 admission receipt have a front with school and a reverse with emergency name and number. Payment receipts use one portrait A4 page. Enrolment and award certificates share an A4 landscape format with a low-opacity full Net Z Academy logo watermark centred on the page and an upper-right portrait. The blue-violet layouts refreshed all 37 existing local files under their original document IDs. A separate per-student number starting at NETZ5021 persists across enrolments; Demo Arjun 1 has NETZ5025. Untouched demo learner fixtures have a sample school and emergency contact. The four layouts were rendered and checked, and student downloads were verified with Demo Arjun 1. Existing active memberships and recorded payments are backfilled without duplicating previous receipts. |
| Attendance | After a class ends, the assigned coach marks every roster member explicitly: present, late, absent or approved leave. Approved-leave marks must match a reviewed request. Version checks reject stale updates; corrections retain audit history. Unmarked is not absence. |
| Progress | Private skill journal covering Footwork, Serve, Control, Tactics and Teamwork, a 1–5 coach assessment and evidence/next focus. Counts derive from saved class attendance and assessments. No invented skill percent, rank or certificate. |
| Profile and navigation | Academy replaces the dock label Trainee. Home Coaching, profile My academy, personal activity and coach workspace lead to the new features. Legacy enquiry history remains accessible. |
| Art and animation | Three transparent 3D PNGs (coach, batches, progress), pastel surfaces, native text and finite entrance/scale motion. Shared sizing, correct badminton/service vectors, original Net Z opening and travelling dock remain. Reduced motion is honoured. |

## Data and API

`platform/academy.mjs` adds six tables without rewriting the earlier admissions/daily-attendance history: `academy_batches`, `academy_members`, `academy_classes`, `academy_roster`, `academy_leave`, `academy_assessments`. Classes reserve the existing shared `allocations` inventory. Writes and notifications are transactional and important operations have audit entries. Existing accounts remain intact. A pre-migration SQLite snapshot is stored in ignored `platform/data/academy-before-2026-11-11.sqlite` on this workstation.

Public academy discovery is embedded in `/api/catalog`. Own training is embedded in `/api/account`, using the existing session-generation protection. Coach endpoints live under `/api/academy/teaching`; admin endpoints under `/api/admin/academy` require an authorised **web cookie session**. Customer bearer tokens never grant administration. New coach pages discard pending private data after identity/grant changes and hide attendance/assessment pages when access changes.

Backend: `platform/academy.mjs`. Flutter: `netz-mobile-prototype/lib/connected_academy.dart`. Web operations: `platform/web/admin.js`. Art provenance and exact final prompts: `netz-mobile-prototype/assets/academy-art.md`.

## Verification

- 27 backend integration tests passed, including six new academy cases: duplicate requests/last-seat contention, web/branch/coach scope, court/coach/learner overlap, atomic roster assignment, cancellation, private leave, post-class attendance and stale-version rejection, private assessments and role revocation.
- A targeted academy rerun additionally checks malformed attendance entries return a controlled error.
- All 38 Flutter tests passed. Eleven new academy screen states were rendered at 360/390/430px with 1.0/1.3× text and checked after scrolling. Added tests cover late coach-response isolation on sign-out, private attendance hiding on revocation and disabled future/unmarked attendance submission.
- All eleven full-size academy renders and contact sheets were visually inspected. Art alpha and file dimensions were checked. Images are in `netz-mobile-prototype/test/academy-review/`; they use synthetic test data, not live customer records.
- Analyzer clean; release web build passed in 120.3 seconds. The local server was restarted and its health/catalog verified: three synthetic batches, one assigned coach, zero invented class dates.
- Current logs: `platform/academy-backend-test.log`, `platform/academy-targeted-test.log`, `netz-mobile-prototype/academy-flutter-test.log`, `academy-analyze.log`, `academy-build.log`.
- Browser interaction remains unverified because of the earlier local-URL tool security rejection. Native compilation, real camera, frame-rate profiling, screen-reader audit and admin visual browser review are not established by these tests.

## Still needed for the full academy product

The user has been asked for real branches, coaches, batch levels/times and monthly/package prices. Actual plan publication also needs D02–D09 consumption, validity, proration, break, make-up and withdrawal terms. Do not silently adopt demo labels or numeric examples as commercial policy.

Not implemented: verified guardian/junior onboarding; trial booking; published/versioned paid-plan acceptance; invoices/payments/refunds; training entitlement ledgers; recurring schedule generation/series edits; batch editing, reassignment, withdrawal, transfers and waitlists; formal progression approval chains; absence/inactivity case management; financial break/freeze/return; push/SMS/email; production infrastructure. No automatic absence penalties, fee debit, account suspension or training-credit arithmetic is applied. These remain part of the requested full academy scope rather than being marked complete.

## Local walkthrough

1. Open `/app/#academy`, explore a batch and request a place with an adult test account.
2. In `/admin`, use an assigned academy manager or owner web session. Under Academy, approve the demo seat and schedule a future class on a free court. The existing coach is assigned at Rajajinagar; other branches require their own explicit coach assignment.
3. Refresh the learner's Academy or Calendar. An active batch seat opens My Academy directly, with timetable, reports, attendance and leave options. Request class leave if needed.
4. Sign in to the app as the assigned coach. Open Coach studio to review leave and learners, write a private assessment and finalise attendance **after** class ends.
5. Return to the learner account to see the saved progress and class history. All records remain local; no money is collected.


## Populated demo — user authorised 11 November 2026

An explicit import (`node platform/seed-academy-demo.mjs`) adds **six demo batches across four branches**, two extra coach accounts (three coaches total), twelve synthetic adult learners, eighteen upcoming dated classes, twelve completed classes with attendance, twelve private assessments and six sample leave requests. The three earlier discovery batches remain, giving nine total. New demo records are labelled in batch names, topics, feedback or account names; no existing learner is given fabricated training history.

The import runs transactionally, skips court/coach collisions, retains edited records and existing passwords on rerun, and never runs automatically during server startup. A pre-import backup is in ignored `platform/data/academy-before-demo-2026-11-11.sqlite`. A focused integration test verifies repeated imports preserve data and occupied court slots. Actual local API verification confirmed nine batches, three distinct coaches and eighteen upcoming classes. Authenticated smoke checks verified the Demo Player and Coach Dev workspaces; temporary verification sessions were signed out.

Use `platform/data/ACADEMY_DEMO_ACCOUNTS.txt` for **Demo Player** and the new Coach Dev/Coach Tara logins. Existing Coach Maya and academy manager credentials remain in `platform/data/LOCAL_ACCOUNTS.txt`. These files contain credentials and must remain local/uncommitted. The populated demo does not enable payments or invent paid balances. Future dated records are relative to the first explicit import; rerunning does not silently move old classes.


## One-class switching — 11 November 2026

Implemented the user's confirmed rule: move one class only, keep regular batch; three successful switches per student per IST calendar month; no rollover. The app provides available class times/seat counts, morning/afternoon/evening filters, source/destination confirmation, allowance, and history. Backend changes preserve roster capacity, isolate guest coach access, persist monthly usage and deduplicate retries. See `platform/ACADEMY_CLASS_SWITCHING.md` for precise rules and tests.

41 Flutter tests passed, including the new switching states/retry/privacy checks. Seven dedicated backend scenarios passed, including guest attendance, last-seat contention, exact month reset and server restart. Three additional demo evening classes provide matching alternatives for Demo Player; local API verified three switches remain. A pre-migration snapshot is in ignored `platform/data/academy-before-switches-2026-11-11.sqlite`. This completes the requested one-class switching behavior in the local edition; broader academy lifecycle gaps above remain.

Class-switch delivery: analyzer clean; release web build succeeded in **181.2 seconds** (`netz-mobile-prototype/switch-build.log`). The local server was restarted with the additive switch ledger and the latest static build is served on port 8095. Current browser/native limitations remain unchanged.

## Enrolled student dashboard and reports — 11 November 2026

The user reported that Demo Arjun 1 was still seeing Explore and could not find student features or coach reports. `connected_academy_student.dart` now supplies the personal Academy workspace. `AcademyView` chooses it whenever the signed-in account has an active batch membership, including when opened from Profile or application history. It removes discovery tabs/shortcuts for enrolled students; requested, declined, withdrawn and guest accounts retain discovery. Membership changes take effect on the next account refresh.

Student options now visibly include coach reports with saved count, timetable, attendance history/summary, skill progress, one-class switching, leave request/history/status, updates, next class, own batch/coach/programme details, earlier applications/notes and support. The existing three-switch monthly limit is unchanged. Reports show saved private coach assessments with rating, advice, author, batch and date; earlier application feedback is included with a generic coach label where the old API has no author name. Reports and leave history react to sign-out and clear private content. Counts are total saved reports, not unread badges. No new backend schema, synthetic training records or payments were introduced.

Authenticated local API verification of **Demo Arjun 1** found an active **Evening matchcraft · Demo** membership, five class records, two completed classes and one **Footwork** assessment from **Coach Tara · Demo**. The temporary verification session was signed out. The user can read that existing report through Academy → Coach reports; no demo feedback was added to their account for this UI change.

Verification: **44 Flutter tests passed** (`student-flutter-test.log`), including three new enrolment/shortcut/privacy cases. The academy render test now covers sixteen states at 360/390/430px and 1.0/1.3× text, plus scrolling. Reviewed generated dashboard, report, empty-report, attendance-history and leave-history images in `test/academy-review/`. Analyzer clean (`student-analyze.log`, 8.1 seconds). Backend code was unchanged; the authenticated account check above verifies the relevant existing data. Browser/native interaction limits still apply.

Student-dashboard delivery: release web build succeeded in **114.9 seconds** (`netz-mobile-prototype/student-build.log`). The existing local server serves the rebuilt `build/web` directory at `/app/`; API health returned `ok` with payments disabled. No backend restart or database change was required. Refresh the app to load this build. Browser interaction remains unverified under the existing tool policy restriction.


## Student matches, trial scores and rankings — 11 November 2026

Academy now includes **Matches & rankings** with approved played/won/lost records, game scores and Tournament/Test/Trial filters. With delegated match privileges, head coaches can create private test/trial matches, select assigned learners or guest names, share one-match anonymous umpire links and approve results. Student accounts also show their separate tournament season ranking; training never awards tournament points. Demo Arjun1 now has labelled synthetic test/trial and cup results plus a ready training match. Records were added only to the explicit demo identities by a repeat-safe import. Full event administration, rulebook, integrity tests, deployment limitations and remaining tournament scope are documented in `platform/COMPETITIONS.md`.

Latest regression: 49 Flutter tests and 46 backend tests passed; analyzer clean. New competition layouts cover nine states at 360/390/430px and 1.0/1.3× text. This does not complete remaining academy billing/guardian/lifecycle work.

Historical competition delivery build: Flutter web release passed in 141.3 seconds. Local backend restarted, health OK, and `/app/` serves the rebuilt bundle. Native device and public deployment checks remain open.

## Earlier academy desk verification · 14 November 2026

The full suites passed with 47 backend tests and 53 Flutter tests. Flutter analysis reported no issues and the release web bundle built successfully. The new backend integration test exercises branch delegation and revocation, requested-time publication, capacity and rollback, private remarks, attendance, leave controls and all four PDF types. A Flutter widget test exercised the document save action with a test file picker and cleared the document on sign-out.

Two separate browser sessions confirmed a chief-published 19:00 Rajajinagar demo batch appeared in the open staff form. An isolated browser workflow then completed an admission and issued all four document types, including choosing the second of two recorded payments. All four sample PDF types rendered as single pages. Physical Android and iOS file-saving dialogs were not exercised. Run `node platform/seed-academy-desk.mjs` to provision missing local demo team accounts. Credentials are stored in ignored `platform/data/ACADEMY_DESK_ACCOUNTS.txt`. The chief enters their branch telephone in the desk before staff can call from the app.

The subsequent admin revision added a narrower sidebar, top-aligned content, compact tables and role-specific academy task tabs. The chief, admissions staff, branch manager and owner workspaces were checked in a browser at 360, 390, 430, 768 and 1280 pixels.


## Head coach records and operator web app · 14 November 2026

The branch head coach can search and open recorded payment and admission receipts, student ID cards and certificates. The web app opens a private inline PDF. Flutter Coach studio offers the same files through the platform PDF save action. Both paths check the current branch grant when reading. The chief retains payment recording and award authority. The student-directory privilege separately controls access to detailed learner records.

The directory displays the profile picture, membership identifier, email, enrolment date, programme, batch, assigned coach, next reserved class, recorded attendance and recent remarks. Staff can capture the school, student phone and emergency contacts at admission. The branch chief can update them later. Historic accounts show missing values explicitly. The admin portal uses icon-labelled workspace tiles and a sidebar on desktop, with a bottom navigation bar and More menu on small screens.

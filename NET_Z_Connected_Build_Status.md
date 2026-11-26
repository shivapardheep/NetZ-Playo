# Net Z — connected build status

11 November 2026 · Current implementation evidence for `Net Z Test`.

The owner explicitly selected **Flutter for the mobile app** and requested a complete connected app, website, backend and administration. That supersedes older React Native/Expo recommendations and planning-only/pause wording. The full platform remains the objective. The code delivered here establishes a connected local development edition; it does not complete every lifecycle in the master plan or pass the production M1 gate.

## Workspace recovery and architecture

This workspace initially contained nineteen Markdown files and no source. The prior Flutter source, assets, native scaffolds, tests and 24 September references were copied from the neighbouring `../Net Z 1/` project. That source project and its Expo app were not edited. The existing visual concept remains in `lib/prototype.dart`; `lib/main.dart` now launches the connected app. Original logo, Manrope licence, avatars, `MobileSize`, `NetzIcon`, reference banners, opening motion and travelling dock are reused.

Local implementation: Flutter/Dart, a Node HTTP service with SQLite transactions, and responsive HTML/CSS/JavaScript customer/admin web. Both web surfaces and Flutter's browser build are served on one origin. PostgreSQL, TypeScript/Next.js and provider choices in older documents remain production proposals, not installed/deployed services. This local schema is not a migration of `specs/m1/schema.draft.sql` and the `/api` routes are not the draft `/v1` contract.

## Coverage and boundaries

| Module | Working local implementation | Still required for the full platform |
|---|---|---|
| Identity and profile | Adult test registration, scrypt passwords, 8-hour sessions, own-name/avatar/photo persistence, six characters, gallery/camera UI and centred crop; decoded PNGs re-encoded on server | Chosen production auth provider, verified email/phone, recovery, MFA, native secure session storage, identity lifecycle and deletion |
| Access | Server-enforced personal ownership; explicit scoped roles; web admin session; owner appointments/revocation; no native admin UI; no Super Admin retail-edit bypass | Action-specific delegation/expiry, organisations/groups/partners, sensitive approvals, privileged MFA, verified guardian/child relationships |
| Court booking | Server-priced single-hour quotes; immutable demo price/terms snapshots; expiring holds/countdown; owner resume/release; exact-version acceptance; atomic demo confirmation; shared inventory, cancellation and scoped staff hold list | Production policy publication/fees/supplier identity, real provider sandbox/capture/refund/reconciliation, multi-slot booking, reschedule, receipts/check-in, buffers and external inventory |
| Academy | Colourful 3D hub, coach/batch discovery, requests and scoped seat approval, web batch creation, dated court-backed classes with overlap checks, private class leave, post-class versioned attendance, private assessments, own timetable/progress; original enquiry history retained | Published paid plans, fees/invoices/entitlements, recurrence/series editing, reassignment/withdrawal/transfers/waitlists, absence/inactivity cases, financial breaks, formal progression/certificates, guardians, image annotation |
| Community | Public game creation, proposed venue, pending requests, transactional accepted capacity, host approval/close/reopen, leave, membership-protected chat and contact-field exclusion | Invite-only visibility, co-hosts, link a real reservation, moderation/block/report, policy retention, location/radius service, paid participation and settlements |
| Competition | Event interest, public polling score feed, assigned umpire add/undo, optimistic versions, first-to-21/win-by-two/cap-30 single demo game | Entry eligibility/payments, doubles registration, draws/brackets, best-of-three match lifecycle, serving/change-end logic, referee sign-off/corrections, offline conflict resolution, official records and configured rankings |
| Commerce | Three-item seed catalogue, search/six categories, session bag/save state, pickup/delivery order simulation, server-priced lines, stock decrement, commerce-only edits and demo fulfilment | Catalogue create/archive/media/variants, serviceable delivery zones/fees, real checkout, shipping/tracking, collection verification, returns/refunds/tax, persistent carts/wishlists and sellers |
| Rentals | Preserved visual-only rental concept in earlier prototype | Real interval/size stock, condition/handover/return, deposits and booking-linked rental allocation |
| Calendar | Personal bookings, accepted games and actual approved academy classes | Full tournament/recurrence/resource calendar, consented staff birthdays and notifications |
| Support and communications | Account notifications, support request/resolution, local operator audit | Push/email/SMS, transactional outbox delivery workers/retries, support assignment/escalation, retention/export policies |
| Website and admin | Responsive brand website, venue search, shop/bag/sign-in/order flow, score feed; scoped web operations, academy, commerce, people/access, support and audit | Content management/SEO release work, full operational reporting, partner onboarding, finance/settlement/export, deployment and production hardening |
| Design and motion | Original Z-to-Net Z opening, button press feedback, page/score transitions, animated dock, compact shared proportions, large-text reflow and system reduced motion | Device performance/accessibility testing, native launch integration, all unbuilt lifecycle screens, final owner acceptance |
| Growth services | Retained master-scope/design-only concepts | Nutrition/S&C, appointments, rewards/memberships beyond training enquiry, corporate, franchise, integrations and advanced analytics |

Daily academy approval/attendance is explicitly a **demo access record**, not paid enrolment or confirmed seat. `demo_reserved` and `demo_placed` do not represent captured funds or real court entry. Delivery dispatch is explicitly simulated. Tournament interest is not confirmed entry. “Live” currently means changing score data, not video broadcasting.

## Checkout increment — 3 October 2026

`platform/booking.mjs` now owns server-priced quotes, immutable policy snapshots, shared-inventory holds, expiry/release and atomic demo confirmation. Flutter has a dedicated review/countdown/acceptance screen, saved-term display and resume from Bookings/Calendar. Web Court operations displays branch-scoped active holds. Direct venue/time POSTs to `/api/bookings` no longer bypass checkout.

The additive SQLite upgrade preserves existing records; historical bookings without accepted quotes display no fabricated policy acceptance. Quote/hold duration values and the three-active-checkout limit are local fixtures. Expired holds are reclaimed at API access and server startup; no background expiry worker or real payment service is implied. See `platform/BOOKING_CHECKOUT.md` for routes, states and evidence boundaries.

## Academy increment — 11 November 2026

See `NET_Z_Academy_Build_Status.md` for the exact new implementation, API, roles and walkthrough. Three original transparent PNG illustrations support eleven new academy review states. **38 Flutter tests and 27 backend tests passed**, plus a six-case targeted academy rerun after malformed-input validation. Analyzer clean; release web build passed in **120.3 seconds**. The running local server was restarted after a database snapshot; health and public academy catalog verified. Logs use the `academy-` prefix. No new browser/native interaction evidence is claimed. Paid academy and the full requested academy scope remain unfinished.

## UI redesign — 3 October 2026

The owner's latest screenshot prompted a substantial visual redesign of the connected Flutter app. Editorial sports-club headings and photographic heroes, electric-blue actions, white fields/panels, a head-to-head lime-score match centre, event/game date tickets, compact venue actions and a new profile identity card replace the earlier refinement-only style. Shared motion, original Net Z opening, travelling dock, service vectors and `MobileSize` remain. See UI direction §21 and `NET_Z_UI_Review.md` for 30 rendered states and explicit verification limits. No backend contract or production capability changed.

Redesign evidence: all 35 Flutter tests passed in `netz-mobile-prototype/redesign-test.log`; analyzer clean in `redesign-analyze.log`; expanded 30-state review passed separately in `redesign-review.log`, including public Tournament navigation with no umpire actions. All rendered states were visually inspected. Release web build passed in **91.4 seconds**, recorded in `redesign-build.log`, using `/app/` and bundled web resources. `START_NET_Z.ps1 -NoBrowser` confirmed the existing local server; it serves the replaced static build. Browser interaction is still blocked/unverified, and native performance is unverified.

## Evidence

- Twenty-one Node integration tests passed against actual local HTTP requests and SQLite. Eight new checkout tests cover immutable quote snapshots, temporary hold contention, ownership/acceptance/retry safety, expiry, release/confirmation races, maintenance/scoped staff visibility and restart recovery. Existing coverage: auth/private fields, branch/channel denial, academy-vs-booking conflicts, concurrent last-court/stock/seat requests, idempotency, ownership, commerce separation, delivery validation, host/chat access and revocation, academy/coach isolation, score version/undo/revocation, profile image decoding, origin checks and database reopen persistence. This single-process SQLite evidence does not establish PostgreSQL or multi-worker concurrency.
- Thirty-five Flutter tests passed (nineteen preserved design tests, five connected tests, three API session-race regressions, five checkout tests, two motion checks and a 30-state UI review sweep). Connected layout sweeps cover sixteen screens at 360/390/430px and 1.0/1.3× text; relevant legacy route sweeps remain. Home/Store and held-checkout golden review images were visually inspected. The new quote/held checkout layouts also pass 360/390/430px and 1.0/1.3× text; interaction tests cover exact terms acceptance, retry keys, expiry/release, sign-out privacy and resume from activity. Tests verify a pending refresh cannot hide a newly signed-in account, a late response cannot restore private data after logout, and session expiry between `/me` and `/account` clears identity. Analyzer reports no issues.
- The final Flutter release web build succeeded in 91.4 seconds with `/app/` as its base and bundled web resources; the build's Wasm dry run also succeeded, but no Wasm runtime verification is claimed. Native Android/iOS builds, real gallery/camera permissions and device recovery are unverified. No Android SDK was found at the conventional local SDK path; no SDK installation or native-build success is implied.
- Running website venue search and the owner admin sign-in/dashboard were inspected in the browser on 2 October. The follow-up browser tool on 3 October rejected access to the Flutter URL with a URL-protocol security-policy error. Do not claim current Flutter browser interaction was verified; widget and API tests are independent evidence.
- After the checkout build, the verified workspace server process on 8095 was restarted; health returned 200 and the new quote route correctly required authentication (401). This is API evidence, not browser interaction.
- `START_NET_Z.ps1 -NoBrowser` correctly reuses the server on 8095. A fresh server launch on 8096 also passed; its verified process was stopped afterwards. A proxy-independent loopback health probe fixes the earlier false startup failure. Website/admin JavaScript passes Node syntax checks.
- Android debug source now allows HTTP only to localhost/127.0.0.1, with `adb reverse` instructions in README. Native API default matches that route; iOS display name is Net Z and camera/photo purpose strings are present. This is configuration evidence, not successful native compilation or device operation.
- Logs: `platform/backend-test.log`; `netz-mobile-prototype/final-test.log`, `connected-test.log`, `ui-review-final.log`, `analyze-connected.log`, `build-connected.log`. Logs are ignored by Git and may be regenerated. Review images: `netz-mobile-prototype/test/connected-goldens/`.

## Markdown review and conflicts resolved

All nineteen original workspace Markdown files were inventoried and checked for relevant scope, decisions and constraints. Historical research was read as reference, not freshly re-verified online. No external business policy was adopted from it.

| Source | Applied result |
|---|---|
| `AGENTS.md`, `brain.md` | Read memory first; preserve references and shared sizing/icons; update current status |
| `NET_Z_Master_Platform_Plan.md` | Full platform scope retained; Flutter overrides old mobile stack proposal |
| `NET_Z_Development_Execution_Plan.md` | Local implementation evidence separated from full M1/provider gates; old pause superseded |
| `NET_Z_Implementation_Backlog_and_Evidence_Tracker.md` | New connected milestone added; existing work packages not falsely closed |
| `NET_Z_UI_Design_Direction.md` | Latest Net Z lockup, compact density, original logo animation, proper court/coach/badminton icons and avatar choices retained |
| `NET_Z_First_Release_Screen_Map.md` | Five mobile destinations; all admin work remains web-only; connected subset distinguished from full screen map |
| `NET_Z_Roles_and_Permissions_Matrix.md` | Explicit commerce role, venue/academy scopes, own identity and private participant conversation enforced locally |
| `NET_Z_Foundation_Data_and_Operation_Contracts.md` | Server identity/prices/retry keys used; local fixed-slot demo is not the quote/hold/provider contract |
| `NET_Z_Booking_and_Payment_Lifecycle.md` | Shared inventory enforced locally; no fake payment success; financial state machines remain pending |
| `NET_Z_Academy_Enrolment_and_Training_Lifecycle.md` | Legacy enquiry approval is separate from new demo batch-seat approval; neither claims paid plan or training entitlement |
| `NET_Z_Community_Chat_and_Calendar_Lifecycle.md` | Hosting is separate from reserving; pending requests do not consume seats; acceptance controls chat |
| `NET_Z_Tournament_Scoring_and_Player_Records_Lifecycle.md` | Assigned scoring kept separate from event approval and verified ranking |
| `NET_Z_Commerce_and_Venue_Rentals_Lifecycle.md` | Collection and delivery choices; retail permissions separated; simulated dispatch distinguished from carrier evidence |
| `NET_Z_Operating_Rules_and_Scenario_Review.md` | Inventory/privacy/role invariants used; annual points, freeze calculations and financial values remain unresolved |
| `NET_Z_Open_Discussions_and_Gap_Audit.md` | D01–D20/L01–L09 retained; do not treat demonstration values as approved terms |
| `NET_Z_Playo_Reference_Feature_Plan.md` | Hosting/community scope retained; no parity or integration claim |
| `NET_Z_Academy_Privacy_and_Break_Policy_Research.md` | Comparator policies remain examples; no invented retention/break values |
| `NET_Z_Terms_and_Consent_Development_Plan.md` | Explicit test registration acknowledgement; production legal text and purpose-specific consent still pending |

## Next implementation work

1. Production foundation: approved account/recovery/guardian design, organisation/action scopes, database migration/deployment plan, media storage, observable jobs and backup/restore. Reconcile the local adapter with the full foundation/M1 contract before enabling money.
2. Extend the local quote/hold slice to published per-venue policies, full inventory/M1 contracts, provider sandbox, capture/late-event/refund recovery and staff check-in. Local quote/hold race/restart tests now pass; paid-operation evidence remains open. Requires D10–D14/provider ownership inputs.
3. Full academy lifecycle: real classes/batches and capacity, monthly/package terms, invoices/entitlements, correct attendance/follow-up/break/progression and guardian flows. Requires actual published academy settings, not synthetic prices.
4. Complete remaining community, tournament, retail/rental and growth lifecycles, native builds/device testing, independent security review and deployment acceptance. The complete-app request remains open until these are implemented and verified.


### Demo academy configuration — 11 November follow-up

The user confirmed “make it demo.” Ran the explicit, repeat-safe academy fixture import: six new labelled demo batches over four branches, two additional coaches, twelve synthetic adult learners, thirty dated classes (eighteen upcoming/twelve completed), attendance, assessments and leave requests. Existing records remain. The new import test passed, and authenticated API smoke checks verified student and coach workspaces. Details and local credential file locations are in `NET_Z_Academy_Build_Status.md`. This data-only setup uses the current Flutter build; no native/browser verification is added.


### One-class switch delivery — 11 November

Students can choose an available compatible class time for one occurrence while retaining their regular batch. Server-enforced limit: three successful switches per student per IST calendar month, no carryover. Atomic seat movement, persisted retry receipts/monthly ledger, guest coach privacy, leave handling and roster-version protection are implemented. Full Flutter suite 41 passed; full backend regression 34 passed, followed by seven dedicated switch cases (including the added persistence case and guest attendance) passing. Analyzer clean; release web build 181.2 seconds. Local API confirms Demo Player has three evening alternatives and all three switches remaining. See `platform/ACADEMY_CLASS_SWITCHING.md`.

### Student Academy visibility and reports — 11 November

An active batch membership now replaces Explore with a personal My Academy dashboard, including report count, timetable, attendance summary/history, progress, one-class switching, leave history/requests, updates, own batch/coach details and support. Non-enrolled accounts retain discovery. Private reports include saved assessments and earlier application notes and clear on sign-out. Authenticated API verification found Demo Arjun 1's existing Coach Tara Footwork report, five classes and active batch. No backend records were fabricated or changed. Full Flutter suite: 44 passed; analyzer clean; sixteen academy states checked at three phone widths and larger text. Details, screenshots and delivery evidence are in `NET_Z_Academy_Build_Status.md`; the full academy lifecycle remains unfinished.

Student dashboard release web build passed in 114.9 seconds; local API health OK. The rebuilt app is served under `/app/`. Browser/native limitations are unchanged.


### Connected tournaments, training scores and rankings — 11 November

Students see linked match history and demo season ranking; coaches create test/trial matches with guest scoring links; scoped web academy/venue organisers build singles/doubles knockout draws through finals. Per-match umpire links work in a standalone browser page or Flutter, with versioned, retry-safe online scoring and organiser approval before advancement. Private training matches do not appear publicly or award tournament points. Full local regression: 46 backend tests (eleven competition cases) and 49 Flutter tests passed, analyzer clean. Nine competition layouts checked at three phone widths and larger text. Exact rulebook, synthetic demo import, source/API paths and limitations: `platform/COMPETITIONS.md`.

No public deployment was performed. Custom domain can wait until after deployment per the user; provider default URL is sufficient. The existing loopback host still limits links to this computer.

Competition delivery build: Flutter web release passed in 141.3 seconds. Local backend restarted, health OK, and `/app/` serves the rebuilt bundle. Browser/native interaction and public deployment remain unverified/unavailable as documented.


### Colourful 3D Home imagery — 11 November

The latest user-supplied Home reference requested 3D icon imagery. Connected Home now uses four generated transparent PNG illustrations for the hero, court booking, coaching and membership, with mint/peach/lavender surfaces, separate readable labels and finite reduced-motion-aware settling. It keeps shared reference proportions, branding, dock and original navigation actions. All 49 Flutter tests passed; analyzer clean; Home reflow/goldens checked. Asset provenance/exact prompts: `netz-mobile-prototype/assets/home-3d-art.md`; visual direction §26 and `NET_Z_UI_Review.md` contain the implementation/evidence. Backend unchanged.

Home 3D release web build passed in 73.0 seconds; all four generated PNGs are present unchanged in the bundle. Local API health OK; refresh `/app/` for the updated Home.

Latest Games artwork update (11 November): community, hosting and discovery transparent 3D PNGs now appear in Games/Host with pastel surfaces and finite motion. Shared sizes, filters and hosting routes remain. All 49 Flutter tests passed, analyzer clean, release build passed in 116.0 seconds (`games-3d-build.log`); all three assets match their bundle copies and local API health is OK. UI direction §27 and `NET_Z_UI_Review.md` record the rendered/reflow checks and browser/native limits. Exact built-in generation prompts: `netz-mobile-prototype/assets/games-3d-art.md`.


Latest match centre artwork update (11 November): three transparent 3D PNGs refresh the Tournament banner, ranking/umpire actions, live scoreboard decoration and upcoming events. All 49 Flutter tests passed; analyzer clean (7.1s); release build passed in 82.0s (`match-3d-build.log`). All three bundle hashes verified; local API health OK. No backend changes. UI direction §28 and `NET_Z_UI_Review.md` record responsive/navigation and visual evidence; built-in prompts/provenance: `netz-mobile-prototype/assets/match-3d-art.md`.


Latest Home community/activity update: Play together and Your game plan use matching 3D community/planner artwork on mint/lilac. All 49 Flutter tests passed, expanded 32-state review passed, analyzer clean (7.3s), web release built in 73.3s (`home-activity-build.log`). Both bundle hashes verified; API health OK. UI direction §29 and UI review record responsive/navigation checks and browser/native limits. Exact prompt/provenance: `netz-mobile-prototype/assets/home-activity-art.md`.


Latest Venues update preserves original venue photos on Home/Venues while adding colourful 3D discovery/booking headers and coordinated descriptor tags. User explicitly requires venue photography to remain. All 49 Flutter tests passed, analyzer clean (7.2s), release built in 70.4s (`venue-photos-build.log`). Original photo hash unchanged; relevant bundle hashes verified; API health OK. UI direction §30 and UI review record search/filter/booking, responsive checks and browser/native limits.


Latest opening update (12 November): 3000ms original-logo contour assembly, letter reveal and light sweep replaces the superseded sports animation. No badminton/shuttle imagery or tagline. Final frame is the intact supplied logo; trace masks preserve original colour pixels during motion. Skip, settled 450ms reduced motion and guarded launch/replay handoffs remain. All 52 Flutter tests passed; analyzer clean (3.4s); web release built in 54.7s (`opening-signature-build.log`); source/copy/bundle logo hashes match and API health is OK. UI direction §32 and UI review record evidence and browser/native limits. Preview: `netz-mobile-prototype/test/ui-review/opening-signature/net-z-signature-preview.gif`.

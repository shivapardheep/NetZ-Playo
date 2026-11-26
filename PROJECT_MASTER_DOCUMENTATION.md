# Net Z — project master documentation

Source-checked: 26 November 2026. This file consolidates the repository as it exists now. It does not replace the original planning documents. Where those documents disagree with the code, the conflict is stated here.

**How to read statuses**

| Label | Meaning |
|---|---|
| Working locally | The path exists in source and is covered by local tests or a recorded walkthrough. It is still a development demo, not a production launch. |
| Partial | A usable slice exists. Important production pieces are missing. |
| Not started | Described in planning documents only. No application implementation was found. |
| Needs confirmation | A business rule or count could not be verified from current source. |

This review did **not** re-run `npm test` or `flutter test`. Test totals below are taken from `brain.md` (25 November 2026) and older status files. Those totals conflict with each other. See section 11.

---

## 1. Project overview

### What is this project?

**Net Z** is a badminton platform for Bengaluru branches. The workspace is a **connected local development edition**: a Flutter mobile app, a customer website, a web administration desk, and one Node.js API backed by SQLite.

It is a client project. The owner has asked for a complete connected app, website, backend and administration. What runs today is a local demo with synthetic branches, staff and learners. No real payment provider, courier, SMS, email, push service, GPS or video stream is connected.

### What problem does it solve?

People need one place to find courts, book a slot, join a game, train in an academy, follow scores, and buy shop items. Branch staff need to run batches, admissions, attendance, fees and matches without double-booking the same court.

### Main objective

Build that platform in two confirmed stages (`brain.md`, 25 November 2026):

1. **Stage 1 — Academy first.** Unified coach/teacher roles, coach attendance, admissions, batches, fees, documents, class switching, rankings and branch isolation.
2. **Stage 2 — Finish the rest.** Home, venues, court booking, games and tournaments as a production product.

Stage 1 has a large local implementation. The full production platform is unfinished.

### Target users

| User | What they use |
|---|---|
| Player / customer | Flutter app and customer website. Books courts, hosts games, shops, follows scores. |
| Academy student | Same app, with My Academy once they have an active batch seat. |
| Coach ranks | Flutter Coach studio, and the web academy desk when they also have a web-admin grant. |
| Branch and platform staff | Web administration only. The native app has no admin workspace. |
| Umpire | A match-specific web page, or the Flutter umpire screen, using a link. No account is required for a competition link. |

### Major features that exist in code

- Account registration, sign-in, avatar and profile photo.
- Shared court inventory, priced quote, temporary hold and demo reservation.
- Public games: host, request to join, host approval, chat for accepted players.
- Academy discovery, batch requests, published batches, dated classes, leave, attendance, coach remarks with up to five photos, class switching, documents, recorded fees, announcements and batch-match rankings.
- Store catalogue, bag, collection or delivery demo order, stock update and demo fulfilment.
- Tournament interest on the older match table, plus a newer competition module: singles/doubles knockout draws, umpire links and demo season points.
- In-app notifications, support tickets and an audit log.
- Web admin: branches, academy desk, courts, commerce, people, support and activity.

### Explicitly not in the running product

Real card payments and refunds, guardian accounts, junior-only profiles, venue rentals, push/email/SMS, production hosting, PostgreSQL, and official ranking policy.

---

## 2. Technology stack and architecture

### Technologies in this repository

| Layer | What is actually used |
|---|---|
| Mobile | Flutter / Dart (`netz-mobile-prototype`, SDK constraint `^3.13.0`). Packages: `http`, `image_picker`, `file_picker`. |
| Customer website | Static HTML, CSS and JavaScript in `platform/web/`. |
| Administration | Same origin. `admin.html`, `admin.js`, `academy-operations-ui.js`, `competition-admin.js`. |
| API | Node.js HTTP server (`platform/server.mjs`). Engine requirement: Node `>= 22.17.0`. No Express. |
| Database | SQLite through Node’s built-in SQLite API. File: `platform/data/netz.sqlite`. |
| Documents | PDFKit for academy ID cards, receipts and certificates. |
| Tests | Node test runner (`platform/test/*.test.mjs`). Flutter widget tests. Playwright is installed for web checks. |
| State | Flutter: one API client object in `lib/api.dart`, listened to by screens. No separate state library. Web: page scripts keep their own data. |
| Navigation | Flutter bottom dock (`WaveNav`): Home, Venues, Games, Tournament, Academy. Other screens are pushed on top. |

Older planning documents propose PostgreSQL, TypeScript/Next.js and a `/v1` contract. Those are **proposals**. They are not the running stack. `specs/m1/` was not found in this workspace.

### Authentication and authorization

- Passwords are stored as scrypt hashes.
- Sessions are random tokens, stored hashed. Login sets an 8-hour expiry (`Date.now() + 8 * 3600000` in `server.mjs`) and a cookie `Max-Age` of 28800 seconds.
- The app sends `Authorization: Bearer …`. The website and admin use an HttpOnly cookie named `netz_session`.
- **Admin routes require a cookie session** (`admin()` in `server.mjs`). A mobile bearer token cannot open administration.
- Rights live in the `grants` table: `user_id`, `role`, `scope`. Scope is a branch id, a match id (umpire), or `*` for platform-wide roles.
- Extra academy abilities are also stored as grant rows (`staff_admit`, `head_leave`, and so on). Holding a title does not include every privilege.
- One account can hold several grants. Revoking a grant removes that access. The personal account stays.

### Third-party services

None are provisioned. Payments, email, SMS, push, maps, couriers and video are absent. “Live scores” means the app polls the API (about every five seconds). Orders use status `demo_placed`. Bookings use a demo confirmation, not a captured payment.

### How the pieces talk

```mermaid
flowchart LR
  App["Flutter app /app/"]
  Site["Customer site /"]
  Admin["Web admin /admin"]
  Umpire["Umpire page"]
  API["Node API server.mjs"]
  DB["SQLite netz.sqlite"]
  App --> API
  Site --> API
  Admin --> API
  Umpire --> API
  API --> DB
```

- `START_NET_Z.ps1` installs Node dependencies if needed, can rebuild Flutter, starts the server and opens a browser.
- Default local URLs: `http://localhost:8095/` (site), `/app/` (Flutter web build), `/admin`.
- The server binds to loopback. Links do not open from other devices until the API is deployed.
- Court time is shared. Bookings, academy classes and maintenance blocks all write the `allocations` table. A second use of the same court, date and hour is rejected.

Main server modules:

| File | Responsibility |
|---|---|
| `platform/server.mjs` | HTTP routing, sessions, bookings hand-off, games, orders, legacy admissions, admin hierarchy |
| `platform/db.mjs` | Schema, seed venues/products/staff |
| `platform/booking.mjs` | Quotes, holds, confirm, expiry |
| `platform/academy.mjs` | Batches, classes, leave, attendance, assessments, batch-match results |
| `platform/academy-switches.mjs` | One-class switch and monthly quota |
| `platform/academy-operations.mjs` | Desk: team, fees, documents, announcements, coach attendance |
| `platform/academy-documents.mjs` | PDF layouts |
| `platform/competition.mjs` | Events, draws, umpire links, demo standings |

---

## 3. Complete module inventory

**Total modules in this document: 20.**

- 14 have application code.
- 1 of those is complete for its confirmed local rule (class switching).
- 13 are partial.
- 6 are not started.

A “module” here is a product area, not a single source file. Academy is split because discovery, daily training, money/documents and switching have different completion levels.

| # | Module | Purpose | Features in code | Screens | Status | Missing |
|---|---|---|---|---|---|---|
| 1 | Accounts and profile | One login for the app and site | Register, login, logout, name, six avatars, photo crop, terms acknowledgement row | Auth, Profile | Partial | Email/phone verification, password recovery, MFA, account deletion, guardian link |
| 2 | Court booking | Reserve one court hour | Catalogue, availability, quote, hold, countdown, accept terms, demo confirm, cancel, staff maintenance block | Venues, Booking, Checkout, Activity | Partial | Real payment, refund, reschedule, multi-hour booking, check-in, approved cancellation fees |
| 3 | Community games | Find or host a social game | Create game, join request, host accept, close/reopen, leave, chat | Games, Host, Game | Partial | Invite-only games, co-host, paid seats, report/block, linking a paid court booking |
| 4 | Academy discovery and admission | Find a batch and take a seat | Public batches and coaches, request a seat, staff admit into a published batch with a future class and space, student number from NETZ5021 | Academy explore, Batch, legacy Admission enquiry | Partial | Paid plan acceptance, waitlist, withdrawal, transfer, guardian admission, trial booking |
| 5 | Academy training | Run dated classes | Schedule a one-hour class on a free court, roster, leave request and decision, attendance after start, private skill notes and up to 5 photos | Timetable, Leave, Progress, Reports, Coach studio, Attendance, Assessment | Partial | Repeating schedules, absence-case workflow, breaks/freeze, level-up approval, inactivity review |
| 6 | Academy fees and documents | Record money and issue papers | Branch fee, custom fee request and approval, recorded payment, ID, admission receipt, enrolment certificate, payment receipt, award certificate, announcements, fee paid/unpaid card | My documents, Coach documents, Profile downloads, web desk | Partial | Payment provider, invoices, automatic debit, refunds, proration. A recorded payment is not a bank confirmation |
| 7 | Class switching | Move one class, keep the batch | Options, confirm, history. Server limit: 3 successful switches per student per India calendar month. No rollover. Cutoff: 5 minutes before start (`academy-switches.mjs`) | Switch a class | Working locally | This does not move the permanent batch. Paid-plan effects are not implemented |
| 8 | Academy desk and team | Branch staff operations | Create staff and coach logins, one chief coach per branch, privilege flags, student directory, coach attendance, batch edit, time requests | Web Academy desk; Flutter coach tools where granted | Partial | Expiring grants, substitute workflows beyond a status flag, full HR |
| 9 | Competitions | Matches, draws, rankings | Public scores, test/trial matches, tournament create on web, singles/doubles entries, knockout draw, umpire link, approve result, demo season points, academy batch-match board | Tournament tab, Student matches, Rankings, Umpire, web Tournaments | Partial | Official eligibility, protests, offline scoring, payments, ranking policy. Training matches do not award tournament points |
| 10 | Store | Sell a small catalogue | List, search, bag, collection or delivery address, stock decrement, commerce-only price edit, demo fulfil | Store, Bag, web Pro shop, web Commerce | Partial | Real checkout, shipping, returns, tax, variants, wishlists |
| 11 | Calendar and activity | Personal history | Bookings, holds, accepted games, academy classes, notifications | Activity | Partial | Full shared calendar, consented staff birthdays, tournament fixtures as a calendar |
| 12 | Support and notifications | In-app messages | Notification rows, support ticket, super-admin resolve, audit rows | Support, notification dot, web Support, Activity log | Partial | Push, email, SMS, assignment, SLA |
| 13 | Customer website | Public browser site | Venues, games, academy blurb, live scores, shop, sign-in, bag | One page plus dialogs | Partial | Content management, SEO release, full checkout parity with the app |
| 14 | Web administration | Staff operations | Overview, branches, academy desk, courts, legacy academy panel, competitions, commerce, people, support, audit | `/admin` workspaces | Partial | Finance exports, partner onboarding, production hardening |
| 15 | Venue rentals | Rent equipment | None in the API | Visual concept only inside `prototype.dart` | Not started | Stock, deposit, pickup and return |
| 16 | Guardians and juniors | Parent-managed children | None | None | Not started | Verified guardian link, junior privacy, parent as actor |
| 17 | Real payments | Take and refund money | Disabled. Status strings say demo | None | Not started | Provider, settlements, receipts of captured funds |
| 18 | Outbound messaging | Reach people off-app | None | None | Not started | Push, email, SMS workers |
| 19 | Wellness and growth | Nutrition, strength, rewards, franchise | Planning documents only | None in the connected app | Not started | Whole area |
| 20 | Production platform | Run it for real users | Loopback server and local SQLite only | None | Not started | HTTPS hosting, PostgreSQL migration, backups, MFA, security audit |

There is also a preserved design prototype at `netz-mobile-prototype/lib/prototype.dart` (`flutter run -t lib/prototype.dart`). Its role picker does **not** grant server access. It is not counted as a product module.

---

## 4. User roles and permissions

There is no single role named Admin, Coach, Player or Staff. Access is a set of **grants**. A player is any signed-in customer. A student is that person with an active `academy_members` row. Coach work needs a `coach` grant on the branch **and** assignment as that batch’s `coach_id`, unless a chief or privileged head coach path applies.

### Roles stored in `grants`

| Role | Scope | What the code allows |
|---|---|---|
| `super_admin` | `*` | Create Tier-2 admins, create branches, hand off roles, assign or revoke most grants, resolve support, read the activity log, oversight of commerce. Cannot delete the super-admin grant from the grants API. Retail price edits still need `commerce`. |
| `academy_admin` | `*` | Create branches, hand a branch to `branch_manager`, `chief_coach` or legacy `academy`, revoke those three, open academy operations for branches. Cannot hand off venue or commerce roles. |
| `venue_admin` | `*` | Create a branch and assign a `venue` owner. Cannot hand off academy roles. |
| `commerce` | `*` | Edit products and fulfil orders. Appointed by super admin. |
| `branch_manager` | One branch | Create admissions staff and the branch chief coach. See students, fees and documents for that branch. Does not by itself publish batches. |
| `chief_coach` | One branch | One person per branch. A second assignment returns **409**. Publish batches, coach accounts, head-coach privileges, payments, awards, fees, schedule, leave, attendance override after the class hour, documents. |
| `head_coach` | One branch | Base coach grant is added automatically. Extra powers only if a privilege row exists (table below). |
| `senior_coach`, `assistant_coach`, `coach` | One branch | If they are the batch’s assigned coach: mark attendance **during the class hour**, write remarks and photos. They cannot decide leave or run training matches unless they are also a privileged head coach. |
| `admission_staff` | One branch | Needs `staff_admit` to approve a seat and `staff_time_request` to ask the chief for another time. |
| `academy` | One branch | Older “academy manager” seed role. Can open the legacy Academy admin panel and cancel a class. Still in the database seed. |
| `venue` | One branch | Court operations and maintenance blocks for that branch. |
| `umpire` | One legacy `matches.id` | Update that older demonstration match score. Newer competition umpires use a link, not this grant. |

Seeded local staff (`platform/db.mjs`), created once into an ignored credentials file: platform owner, store manager, venue manager (branch `b1`), academy manager (`b1`), Coach Maya (`b1`), match official (match `m1`). Extra academy desk accounts are optional via `platform/seed-academy-desk.mjs`.

### Privilege flags (also grant rows)

| Flag | Who it is attached to | Effect |
|---|---|---|
| `staff_admit` | Admissions staff | Approve or decline a batch request |
| `staff_time_request` | Admissions staff | Ask the chief for another batch time |
| `head_students` | Head coach | Student directory |
| `head_student_edit` | Head coach | Edit student contact details |
| `head_batches` | Head coach | Create or update batches |
| `head_schedule` | Head coach | Schedule classes |
| `head_leave` | Head coach | Decide leave for an assigned batch |
| `head_matches` | Head coach | Training matches and batch scores |
| `head_documents` | Head coach | Read issued PDFs |
| `head_fees` | Head coach | Fee visibility with chief/manager paths |
| `head_coach_attendance` | Head coach | Mark coach/teacher attendance |

Head-coach document read in the desk also allows a plain `head_coach` grant (`access.documents` in `academy-operations.mjs`). Directory detail still follows `head_students`.

### Permission matrix

Cells describe the **implemented** action, not the planning matrix.

| Module / feature | Super admin | Academy admin | Venue admin | Branch manager | Chief coach | Head coach | Other coach | Admissions staff | Student | Customer | Commerce | Venue role | Umpire link |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| App Home, Venues, Games, Store | Personal use | Personal use | Personal use | Personal use | Personal use | Personal use | Personal use | Personal use | Yes | Yes | Personal use | Personal use | No account |
| Web admin sign-in | Yes | Yes | Yes | Yes, if granted | Yes, if granted | Yes, if granted | No, unless a web role is granted | Yes, if granted | No | No | Yes | Yes | No |
| Create a branch | Yes | Yes | Yes (venue owner) | No | No | No | No | No | No | No | No | No | No |
| Hand off branch owner / chief | Yes, wider set | Academy roles only | Venue role only | No | No | No | No | No | No | No | No | No | No |
| People and access, support resolve, audit | Yes | No | No | No | No | No | No | No | No | No | No | No | No |
| Publish a batch | Via chief tools if also chief | Desk if operations access | No | No | Yes | Only with `head_batches` | No | No | No | No | No | No | No |
| Admit a student | No, unless also staff | No, unless also staff | No | No | No | No | No | Yes, with `staff_admit` | No | No | No | No | No |
| Request a batch seat | As a customer | As a customer | As a customer | As a customer | As a customer | As a customer | As a customer | As a customer | Yes | Yes, signed in | As a customer | As a customer | No |
| Mark learner attendance | No, unless assigned or chief/head | No | No | No | Yes, including after the hour | Yes if assigned or head; after the hour if `head_coach` | During the class hour if assigned | No | View own | No | No | No | No |
| Leave request | — | — | — | — | — | — | — | — | Own classes | No | — | — | — |
| Decide leave | No | No | No | No | Yes | Assigned batch and `head_leave` | No | No | No | No | No | No | No |
| Coach remarks | No | No | No | No | If assigned to that batch | If assigned | If assigned | No | Read own reports | No | No | No | No |
| Switch a class | — | — | — | — | — | — | — | — | Own seat, 3 / month | No | — | — | — |
| Record a payment / award | No | Through desk if fee access | No | Fee access on the desk | Yes | Only with fee privileges | No | Can request a custom fee | Sees paid/unpaid | No | No | No | No |
| Court maintenance block | Yes | No | Through venue tools | No | No | No | No | No | No | No | No | Own branch | No |
| Edit shop prices | Only with `commerce` | No | No | No | No | No | No | No | Buy | Buy | Yes | No | No |
| Score a competition match | No | Organiser tools on web | If venue can admin the event | No | If coaching match rights | With `head_matches` for training | No | No | View own | View public | No | Web create if venue admin | Yes, until revoke or expiry |

### Restrictions that matter

- Hidden buttons are not the security check. The server rejects the call.
- Coach A cannot open Coach B’s batch roster.
- A second chief coach on the same branch is rejected.
- Customer chat does not return phone or email.
- Admin screens are not in the Flutter app.
- Legacy enquiry approval (`/api/admin/admissions/.../approve` and daily `attendance`) is separate from academy batch seats. Approving an old enquiry is not a paid plan and is not the new batch workflow.

The September 2026 roles document still says, in its opening line, that it is “not implemented access controls.” The 14 November section of that same file, and the code above, **do** implement branch grants. Treat the opening line as outdated. Many rows in sections 3–6 of that file (guardians, medical data, refunds, rental catalogue) are still proposals.

---

## 5. Development status

Evidence is the source files named in section 2, plus tests under `platform/test/` and `netz-mobile-prototype/test/`. Latest memory claim: **49/49 backend tests and 56/56 Flutter tests** on 25 November 2026 (`brain.md`). Older files cite 46, 47 or 34 backend tests and 49, 52 or 54 Flutter tests. Those files were not rewritten when later work landed.

### Working locally

| Area | Evidence |
|---|---|
| Register, login, profile photo, session | `server.mjs` `/api/auth/*`, `/api/me`; Flutter `AuthPage`, `ProfilePage` |
| Quote, hold, confirm, cancel, shared courts | `booking.mjs`, `allocations` unique key, `platform/test/booking.test.mjs` |
| Games, join approval, chat membership | `server.mjs` `/api/games/...` |
| Academy batch, class, leave, attendance version check, assessments with photos | `academy.mjs`, `platform/test/academy.test.mjs` |
| Three switches per IST month, no rollover | `academy-switches.mjs`, `platform/test/academy-switches.test.mjs` |
| Branch create, handoff, one chief coach, domain isolation | `server.mjs`, `platform/test/academy-operations.test.mjs` |
| Fees, fee requests, documents, announcements, coach attendance, batch match results | `academy-operations.mjs`, document layout test |
| Knockout competitions, umpire token, demo points | `competition.mjs`, `platform/test/competition.test.mjs` |
| Orders and commerce-only edits | `server.mjs` orders and `/api/admin/products` |
| In-app notifications and support | `notifications`, `support` tables |

### Partial

Everything in the “working locally” list is partial as a product: synthetic data, no provider payments, loopback only, and several lifecycle steps from the academy and booking plans are absent (section 9).

Specific partial gaps inside otherwise working modules:

- Attendance can be saved only from class start. After the hour, only a chief coach or `head_coach` can correct it.
- Seat approval requires a **published** batch, an upcoming class at the published hour, capacity and no timetable clash. It writes a demo seat. The notification text says “No payment collected.”
- Fee “Paid / Unpaid” compares recorded `academy_payments` with the branch or custom amount. It does not talk to a bank.
- Competition rules in code are a demo rulebook (win by two, cap, best of 1 or 3, finish points). They are not an approved official policy.
- The older `matches` / `entries` tables still power a simple public score and “interest registered” entry. The newer `competition_*` tables are the real draw system. Both exist.

### UI present, backend missing

| Item | Where |
|---|---|
| Venue rentals | Only the old prototype visuals. No rental tables or routes. |
| Full screen map in `NET_Z_First_Release_Screen_Map.md` | Many planned screens (guardian, wallet, rental, wellness) have no connected page. |
| Website academy section | Marketing/discovery content. Seat approval is not completed on the website; the app and admin do that. |

### Backend present, dedicated UI thin or admin-only

| Item | Notes |
|---|---|
| Branch creation and handoff | Web admin “Branches & handoff”. Not in Flutter. |
| Maintenance blocks | Web “Court operations”. |
| Product edit and order fulfil | Web Commerce. |
| Grant appointment | Web “People & access” for super admin; team creation also on the academy desk. |
| Legacy daily attendance and enquiry approval | Admin academy panel. The student app emphasises the newer batch timetable. |

### Not started

Rentals, guardians, payment capture/refund, push/email/SMS, wellness, production hosting, PostgreSQL, MFA, waitlists, transfers, financial breaks, official ranking governance, recurring class generation.

### Blocked or needs confirmation

Open decisions D01–D20 and L01–L09 are listed in `NET_Z_Open_Discussions_and_Gap_Audit.md`. They cover real branch data, plan prices, billing, absence rules, cancellation numbers, production login, guardians, migration and hosting. The four-branch / twelve-court seed is synthetic. Do not treat demo rupee amounts or the three-minute quote / five-minute hold as approved commercial policy.

Android device builds and iOS builds are unverified (`README.md`, `brain.md`). Browser checks of the Flutter URL were blocked for the agent on 3 October 2026. Later web-admin browser checks are recorded for the academy desk (14 November 2026) and a visual cleanup (25 November 2026).

---

## 6. Application screens and navigation

### Flutter dock

`WaveNav` labels: **Home → Venues → Games → Tournament → Academy.**

```mermaid
flowchart TD
  Home --> Venues
  Home --> Games
  Home --> Academy
  Venues --> Booking
  Booking --> Checkout
  Games --> Host
  Games --> Game
  Tournament --> Event
  Tournament --> Umpire
  Academy --> Explore
  Academy --> MyAcademy
  MyAcademy --> Timetable
  MyAcademy --> Switch
  MyAcademy --> Reports
  MyAcademy --> Leave
  Profile --> Activity
  Profile --> Support
  Profile --> Store
```

Home also opens venues, games and academy. The notification control and avatar open activity-related and profile screens. Signed-out users can browse. Booking, joining, academy requests and orders require sign-in.

**Academy navigation rule:** if the account has an active batch membership, Academy opens **My Academy** and hides Explore. Requested, declined, withdrawn and guest accounts still see discovery (`connected_academy_student.dart`, academy build status).

**Coach navigation:** a coach grant surfaces Coach studio from the academy/profile area. Pages for attendance and assessments are hidden when the grant disappears. Admin grants do not add an admin tab.

### Connected Flutter screens (38)

| Screen | What it does | Typical entry |
|---|---|---|
| Home | Hero, services, invitations | Dock |
| Venues | Search courts, open a venue | Dock or Home |
| Booking | Pick court, date, hour | Venue |
| Checkout | Quote, hold countdown, accept terms, confirm | Booking; resume from Activity |
| Games | List games and empty state | Dock |
| Host | Create a game | Games |
| Game | Join, members, chat | Games |
| Tournament | Public events and scores | Dock |
| Student matches | Own played matches | Academy |
| Competition rankings | Demo season table | Academy / Tournament |
| Competition event | One event | Tournament |
| Competition create | Coach creates test/trial | Coach studio |
| Competition entry | Add players | Event tools |
| Competition umpire | Score with a link | Link or coach |
| Academy explore | Batches, coaches, levels | Dock, if not enrolled |
| Batch detail | Request a seat | Explore |
| My Academy | Next class, fee card, shortcuts, announcements | Dock, if enrolled |
| Timetable | Upcoming and past classes | My Academy |
| Switch a class | Alternatives and confirm | Timetable |
| Leave request | Ask before the class starts | Class |
| Leave history | Status of requests | My Academy |
| Progress | Skill ratings | My Academy |
| Coach reports | Assessments and older feedback | My Academy |
| Documents | Download own PDFs | Profile / My Academy |
| Coach studio | Assigned batches, tools | Profile / Academy |
| Attendance | Mark the roster | Coach studio |
| Assessment | Remark, rating, photos | Coach studio |
| Coach documents | PDFs for assigned branches | Coach studio |
| Academy rankings | Batch match table | Academy |
| Record match | Enter a batch score | Coach studio |
| Legacy admission | Branch enquiry, not the batch seat | Older academy entry |
| Store | Catalogue | Profile / Home |
| Bag | Demo order, collection or delivery | Store |
| Auth | Register and sign in | Profile |
| Profile | Identity, downloads, links | Avatar |
| Activity | Bookings, games, classes, notices | Profile |
| Support | Write a ticket | Profile |
| Legacy coach page | Older teaching feedback list | Profile, if that grant exists |

`CoachPage` in `connected_account.dart` is the older teaching view. The newer studio is `AcademyCoachPage`.

### Role-based navigation

| Person | Flutter | Web |
|---|---|---|
| Guest | Browse dock. Actions that change data ask for sign-in. | Browse site. Sign-in dialog. |
| Customer | Full personal app. Academy stays on Explore until a seat is active. | Same public site. Orders if signed in. |
| Student | My Academy instead of Explore. | No student admin. Documents are in the app. |
| Assigned coach | Coach studio for own batches. | Academy desk only when they also have a web grant such as `head_coach` or `chief_coach`. |
| Branch staff | Personal app plus any coach context they hold. | Academy desk tabs depend on privileges. |
| Super admin | Personal app only. | Every admin workspace, including People, Support and Activity log. |
| Umpire | Umpire screen for a token. | `umpire.html` for a token. No admin menu. |

### Website

`platform/web/index.html` is one page: Courts, Games, Academy, Live scores, Pro shop, account dialog, bag, terms preview. Navigation is in-page anchors, not separate routes.

### Web admin workspaces

Shown only when `admin.js` says the grant matches:

| Workspace | Who sees it |
|---|---|
| Overview | Every admin session |
| Academy desk | When `academy_operations` data is returned for the user |
| Branches & handoff | `super_admin`, `academy_admin`, `venue_admin` |
| Court operations | `venue`, `venue_admin`, `super_admin` |
| Academy (legacy panel) | `academy`, `academy_admin`, `super_admin` |
| Tournaments & matches | Academy or venue admin roles, or `super_admin` |
| Commerce | `commerce` or `super_admin` |
| People & access | `super_admin` |
| Support | `super_admin` |
| Activity log | `super_admin` |

Academy desk tabs, each shown only with the matching privilege: **Batches, Admissions, Students, Calendar & attendance, Matches & rankings, Team, Documents & payments** (or Documents).

### Missing screens

From the product plans, these have no connected screen: guardian home, child switcher, wallet/refunds, rental catalogue, check-in, reschedule, waitlist, transfer, break/freeze, wellness, and any admin screen inside the app. The prototype may draw some of them; that does not make them live.

---

## 7. Database and API

### Core tables (`platform/db.mjs`)

| Table | Stores |
|---|---|
| `users` | Name, unique email, password hash, avatar, photo |
| `sessions` | Hashed token, user, kind, expiry |
| `grants` | Role and scope. Unique per user + role + scope |
| `venues` | Branch name, area, court count, price in paise |
| `allocations` | One row per venue + court + date + hour. Kind: booking, academy, maintenance |
| `bookings` | Demo reservation |
| `booking_quotes`, `booking_holds`, `booking_acceptances` | Checkout |
| `games`, `members`, `messages` | Community |
| `products`, `orders`, `order_lines` | Shop. Prices in paise |
| `admissions`, `attendance`, `feedback` | Legacy enquiry and daily note. Separate from batch seats |
| `tournaments`, `entries`, `matches` | Older single demo event and live score |
| `notifications`, `support`, `audit`, `idempotency`, `acceptance` | Notices, tickets, audit, retry keys, terms version |

### Academy tables

| Table | Stores |
|---|---|
| `academy_batches` | Branch, assigned coach, level, capacity, focus, plan label |
| `academy_members` | `requested`, `active`, `declined`, `withdrawn` |
| `academy_classes` | Date, hour, court, topic, `scheduled` / `completed` / `cancelled`, version |
| `academy_roster` | `unmarked`, `present`, `late`, `absent`, `approved_leave` |
| `academy_leave` | Reason and decision |
| `academy_assessments`, `academy_assessment_photos` | Skill or “Coach remark”, rating, note, photos |
| `academy_switches` | From class, to class, month key |
| `academy_publications` | Chief-published hour for a batch |
| `academy_time_requests` | Staff request for another time |
| `academy_contacts` | Branch phone for the chief, used so staff can call |
| `academy_student_contacts` | Student phone, school, emergency name and phone |
| `academy_student_numbers` | Serial. Display number starts at NETZ5021 |
| `academy_payments` | Recorded amount, method, reference, date |
| `academy_branch_fees` | Fixed fee per branch and plan |
| `academy_fee_structures` | Per-student custom fee |
| `academy_fee_requests` | `requested` / `approved` / `declined` |
| `academy_coach_attendance` | Coach present, late, absent, substituted |
| `academy_match_results` | Batch or player scores inside the academy |
| `academy_announcements` | Branch or batch reminder |
| `academy_documents` | PDF blob and payload |

### Competition tables (`competition.mjs`)

`competition_events`, `competition_entries`, `competition_matches`, `competition_links` (token hash, expiry, revoked), `competition_actions` (idempotent score posts).

### Relationships

```mermaid
erDiagram
  users ||--o{ grants : has
  users ||--o{ bookings : makes
  venues ||--o{ allocations : reserves
  venues ||--o{ academy_batches : offers
  academy_batches ||--o{ academy_members : enrolls
  academy_batches ||--o{ academy_classes : schedules
  academy_classes ||--o{ academy_roster : marks
  academy_members ||--o{ academy_roster : attends
  academy_members ||--o{ academy_documents : receives
  competition_events ||--o{ competition_matches : contains
  competition_matches ||--o{ competition_links : authorizes
```

### Authentication flow

1. `POST /api/auth/register` or `POST /api/auth/login` (app) or `POST /api/admin/login` (staff cookie, `kind = admin`).
2. Later calls send the bearer token or the cookie.
3. `GET /api/me` returns the public profile and grants.
4. `GET /api/account` returns private bookings, holds, orders, academy, competition, notifications and support.
5. `POST /api/auth/logout` ends the session.
6. Mutations check origin, and many use an idempotency key so a retry does not double-book.

### API catalogue

Public or session:

| Method and path | Purpose |
|---|---|
| `GET /api/health` | Process is up |
| `POST /api/auth/register`, `/api/auth/login`, `/api/auth/logout` | Account |
| `GET` or `PATCH /api/me` | Profile read or update |
| `GET /api/catalog` | Venues, products, games, old tournaments, academy discovery |
| `GET /api/availability?venue&date` | Blocked courts |
| `GET /api/account` | Signed-in personal payload |
| `POST /api/booking-quotes` | Server price and policy snapshot |
| `POST /api/booking-holds` | Hold the quoted court |
| `GET /api/booking-holds/:id` | Read own hold |
| `POST /api/booking-holds/:id/release` | Release hold |
| `POST /api/bookings` | Confirm a valid hold. Direct time booking is not the path |
| `POST /api/bookings/:id/cancel` | Cancel own demo booking |
| `POST /api/games` | Host |
| `POST or GET /api/games/:id/{join,members,accept,close,leave,messages}` | Game lifecycle and chat |
| `POST /api/orders` | Demo order |
| `POST /api/admissions` | Legacy academy enquiry |
| `POST /api/support` | Ticket |
| `GET /api/teaching`, `POST /api/teaching/feedback` | Older coach notes on enquiries |
| `POST /api/tournaments/:id/entries` | Interest only |
| `POST /api/matches/:id/score` | Legacy umpire grant |

Academy:

| Method and path | Purpose |
|---|---|
| `GET /api/academy/teaching` | Coach workspace |
| `POST /api/academy/batches/:id/request` | Ask for a seat |
| `GET /api/academy/classes/:id/switch-options` | Alternative classes |
| `POST /api/academy/classes/:id/switch` | Perform one switch |
| `POST /api/academy/classes/:id/leave` | Request leave |
| `POST /api/academy/teaching/leave/:id` | Approve or decline |
| `POST /api/academy/teaching/classes/:id/attendance` | Save full roster and version |
| `POST /api/academy/teaching/assessments` | Remark or skill, optional photos |
| `POST /api/academy/teaching/match-result` | Academy batch score |
| `GET or POST /api/academy/teaching/documents` | Coach PDF list / issue |
| `GET /api/academy/documents/:key` | Student download |

Admin (cookie):

| Method and path | Purpose |
|---|---|
| `GET /api/admin/overview` | Dashboard numbers, alerts, branch network |
| `POST /api/admin/attendance` | Legacy daily attendance |
| `POST /api/admin/blocks` | Maintenance allocation |
| `POST /api/admin/accounts` | Create `academy_admin`, `venue_admin` or `commerce` |
| `POST /api/admin/branches` | Create a venue and optional owner |
| `POST /api/admin/branch-handoff` | Grant a branch or tier role |
| `POST /api/admin/grants`, `DELETE /api/admin/grants/:id` | Assign or revoke |
| `POST /api/admin/admissions/:id/approve` | Legacy enquiry |
| `PATCH /api/admin/products/:id` | Commerce price/stock |
| `POST /api/admin/orders/:id/fulfil` | Demo fulfilment |
| `POST /api/admin/support/:id/resolve` | Close a ticket |
| `GET /api/admin/academy` | Legacy academy workspace |
| `POST /api/admin/academy/batches` | Create batch |
| `POST /api/admin/academy/classes` | Schedule class |
| `POST /api/admin/academy/members/:id/decision` | `active` or `declined` |
| `POST /api/admin/academy/classes/:id/cancel` | Cancel class and free the court |
| `GET /api/admin/academy-operations` | Desk payload and `access` flags |
| `POST /api/admin/academy-operations/{team,publish,admit,issue,leave,contact,time,payment,student-contact,branch-fee,fee-request,student-fee,fee-reminder,batch-update,coach-attendance,match-result,announcement}` | Desk writes |
| `GET /api/admin/academy-operations/documents/:id` and `.../portraits/:id` | Staff PDF and portrait |
| `GET /api/admin/competition` and `POST /api/admin/competition/events` | Web events |
| `POST /api/admin/competition/events/:id/{entries,remove-entry,draw,link,revoke,approve,schedule}` | Draw operations |
| `GET /api/competition/teaching` and the same `.../events/...` actions | Coach test/trial, not public tournaments |
| `GET /api/competition/public` | Published tournaments and standings |
| `POST /api/competition/umpire/view` and `/score` | Token scoring |

Request and response bodies are validated in code (string length, allowed enums, integer ranges). This file does not paste every JSON schema. Failures return an HTTP error and a message string. Important conflicts use **409** (full court, stale attendance version, second chief coach, class already started).

### Missing API and database work

No tables or routes were found for: payment provider charges, refunds, guardians, rental stock, push devices, email outbox, waitlist, branch transfer, training-credit ledger, or the draft PostgreSQL `/v1` contract.

---

## 8. Important business workflows

### Registration and login

1. The person opens Auth in the app, or the website sign-in dialog.
2. They register with name, email and password, or sign in.
3. The server stores a hashed password and returns a session.
4. The app loads `/api/me` and `/api/account`.
5. Staff who need the desk use `/admin` and `/api/admin/login`. That cookie is what unlocks admin routes.
6. There is no email verification or “forgot password” flow.

### Student admission (current batch path)

1. A chief coach, or a head coach with `head_batches`, publishes a batch and a start hour.
2. A dated class must exist at that hour, with space.
3. The student opens the batch and requests a seat (`requested`).
4. Admissions staff with `staff_admit` approve it. The server checks publication, future class, capacity and overlapping classes.
5. Approval sets the membership to `active`, fills the roster for future classes, assigns a student number, and generates the ID, admission receipt and enrolment certificate.
6. The student’s Academy tab becomes My Academy.
7. If the time is wrong, staff with `staff_time_request` can send a time request to the chief instead of inventing a class.

The older enquiry (`POST /api/admissions`) still exists. It does not create this batch seat.

### Batch creation and student assignment

1. Chief (or privileged head coach) creates the batch: branch, assigned coach who already has a `coach` grant, name, level (`Beginner`, `Intermediate`, `Advanced`), capacity 1–30, focus, plan label (`Monthly programme` or `Session package`).
2. They publish the hour.
3. They or a scheduler with `head_schedule` add one-hour classes up to 90 days ahead. The court, the coach and each learner must be free.
4. Students enter by request and staff decision, not by the coach dragging names in from outside that flow.

Editing an existing batch is a desk action (`batch-update`). Moving a student to another permanent batch, waitlists and withdrawals are not implemented. `withdrawn` exists as a status value.

### Coach assignment

1. Super admin, academy admin or branch creation assigns the branch manager and one chief coach.
2. The chief creates `head_coach`, `senior_coach`, `assistant_coach` or `coach` accounts and ticks privileges for head coaches.
3. The batch stores `coach_id`. Only that coach is “assigned” for roster attendance and remarks.
4. A second chief coach on the same branch is rejected until the first grant is revoked.

### Attendance

1. The class must have started, and must not be cancelled.
2. The assigned coach marks every learner once: present, late, absent, or approved leave.
3. Approved leave is allowed only when a leave row is already approved.
4. The client sends the class `version`. A stale save is rejected.
5. When the hour has ended, the class can become `completed`. Later edits need the chief coach or a head coach.
6. Unmarked is not treated as absent.
7. Coach/teacher attendance is a separate desk record (`present`, `late`, `absent`, `substituted`).

The planned “three absences create a follow-up case” rule is **not** implemented.

### Player progress and notes

1. The assigned coach posts a skill (`Footwork`, `Serve`, `Control`, `Tactics`, `Teamwork`) with a rating from 1 to 5, or a `Coach remark` with rating 0.
2. Up to five PNG or JPEG photos can be attached.
3. The student sees them under Coach reports. They are private to that training relationship.
4. These notes do not change public tournament ranking.

### Leave

1. The student requests leave before the class start time, with a reason.
2. The chief coach, or the assigned head coach with `head_leave`, sets `approved` or `declined`.
3. The student is notified.
4. A switch can supersede the original leave. Guest attendance on the destination class does not copy private assessments.

### Class switch

1. From the timetable, the student opens alternatives at the same academy, level and programme, with a free seat.
2. They confirm one class. The regular batch stays.
3. The server allows three successes in the current India-time month, and blocks a move in the last five minutes before start.
4. The roster row moves. The monthly counter does not roll over.

### Court booking

1. The player picks a free court hour.
2. The server returns a quote (about three minutes in the fixture).
3. The player holds the court (about five minutes) and accepts the exact terms version.
4. Confirm creates the booking and the allocation.
5. They can release the hold or resume it from Activity.
6. Cancel removes their own demo booking. No refund is calculated because no money was taken.
7. Venue staff can block a free court for maintenance. A block cannot overwrite an existing allocation.

### Competition

1. A web organiser creates a tournament, or a privileged coach creates a test or trial.
2. They add branch students or guest names, publish a knockout draw (2–32 entries), and may schedule a court.
3. They issue a match link. The umpire opens it without an account and posts points. The server checks the version and stores a retry receipt.
4. An organiser approves the result. Ranked tournament finishes can add demo season points. Training does not.
5. Revoke, expiry or final approval stops further link writes.

### Shop order

1. The customer adds in-stock products and chooses collection or delivery.
2. Delivery needs an address.
3. The server prices the lines, reduces stock and stores `demo_placed`.
4. A commerce manager marks fulfilment in the web desk. Nothing is shipped by a carrier.

### Fee override

1. The chief or authorised desk user sets a fixed monthly branch fee per plan.
2. Staff can request a different amount for one student.
3. The branch manager or chief approves or declines.
4. An approved custom row replaces the fixed fee for that student.
5. Recording a payment stores the amount and can generate a PDF receipt.
6. The student sees Paid or Unpaid from that ledger. No automatic debit runs.

---

## 9. Pending development and action plan

Priority follows the confirmed two-stage plan: finish Academy as a real operation, then production-harden booking, games and tournaments. Items that need an owner decision stay blocked until that decision exists.

| # | What to build | Why | Depends on | Priority |
|---|---|---|---|---|
| 1 | Confirm real branches, plans, prices, absence, proration, freeze and withdrawal rules | Demo labels must not become silent policy | Owner decisions D01–D09 | High |
| 2 | Paid plan publication and acceptance | A demo seat is not an entitlement | Item 1, terms text | High |
| 3 | Real fee collection, invoices and refunds | Recorded payments are manual | Payment provider and item 1 | High |
| 4 | Guardian and junior onboarding | Planning assumes many learners are minors | D14–D17 | High |
| 5 | Withdrawal, transfer, waitlist, permanent batch move | Status `withdrawn` exists; the workflow does not | Item 1 | High |
| 6 | Repeating timetables and series edits | Classes are one date at a time | Court inventory rules | Medium |
| 7 | Absence streaks, inactivity review, breaks and level approval | Written in operating rules, not in code | Item 1 | Medium |
| 8 | Production login: verified email, recovery, MFA | Local passwords are for test data | D14 | High |
| 9 | Deploy the API on HTTPS and point the app at it | Server is loopback; umpire links do not work off the machine | Hosting account | High |
| 10 | PostgreSQL migration and backups | SQLite is single-process | Item 9, foundation contract | High |
| 11 | Booking payments, reschedule, check-in, real cancellation fees | Checkout is a demo reservation | D10–D13, item 3 | High for stage 2 |
| 12 | Finish games: invites, co-host, link to a real booking, moderation | Hosting is separate from paying for a court | Stage 2 scope choice (P1E vs P2 is still open) | Medium |
| 13 | Official tournament eligibility, protests and ranking rules | Demo points must not be treated as official | Owner ranking policy | Medium |
| 14 | Store shipping, tax, returns | Fulfilment is simulated | Commerce terms | Low until stage 2/3 |
| 15 | Rentals | No API | Venue rental rules | Low |
| 16 | Push, email and SMS | Only in-app rows exist | Provider accounts | Medium |
| 17 | Native Android and iOS test passes | Scaffolds exist; device builds are unverified | Android SDK, Mac/Xcode for iOS | High before a store release |
| 18 | Security review | Tests are not an audit | Items 8–10 | High before real personal data |
| 19 | Wellness, rewards, franchise | Master-plan later phases | Earlier stages | Low |

---

## 10. Project folder structure

| Path | Responsibility |
|---|---|
| `START_NET_Z.ps1` | Local launcher |
| `README.md` | How to run the connected edition |
| `brain.md` | Short memory. Read before older plans |
| `AGENTS.md` | Working rules for design and memory |
| `PROJECT_MASTER_DOCUMENTATION.md` | This file |
| `NET_Z_*.md` | Domain plans, screen map, roles, gap list, UI direction, build diaries. Plans are not proof that a feature ships |
| `platform/server.mjs` | API entry |
| `platform/db.mjs` | Schema and first-run seed |
| `platform/*.mjs` | Booking, academy, documents, competitions |
| `platform/seed-*.mjs` | Optional demo imports. They do not run on every startup |
| `platform/test/` | API tests |
| `platform/web/` | Customer site, admin, umpire page |
| `platform/data/` | SQLite database and ignored credential text files. Do not commit secrets |
| `platform/package.json` | Node app `netz-connected-platform` 0.2.0 |
| `netz-mobile-prototype/lib/main.dart` | Connected app entry |
| `netz-mobile-prototype/lib/api.dart` | HTTP client and session |
| `netz-mobile-prototype/lib/connected*.dart` | Live screens |
| `netz-mobile-prototype/lib/design.dart` | `MobileSize`, `NetzIcon`, dock |
| `netz-mobile-prototype/lib/prototype.dart` | Old visual prototype |
| `netz-mobile-prototype/assets/` | Logo, photos, 3D art, provenance notes |
| `netz-mobile-prototype/test/` | Widget tests and UI review images |
| `design/` | Design references. UI authority for new mobile work is `NET_Z_UI_Design_Direction.md` |

`output/` print kits mentioned in `brain.md` (logo kit, GAME Z menus) were **not** in this workspace listing on 26 November 2026. Treat those paragraphs as history of separate artwork, not as files you can open here.

Visible brand is **Net Z** with a space. The lockup is the word Net, a gap, then the Z symbol. Academy and “Pinnacle of Badminton” are separate logos.

---

## 11. Issues, risks and missing information

### Known limits (not all are coded bugs)

- No production payment, so every “booking”, “order” and “fee” can be mistaken for collected money. The code uses the words demo, recorded and unpaid on purpose.
- Two competition systems share the product: legacy `matches` and newer `competition_*`. Public Tournament can show both kinds of data. Needs confirmation on which one Stage 2 should keep.
- Two academy entry systems share the product: legacy `admissions` and `academy_members`.
- Admin and Flutter academy tools overlap (legacy Academy panel and Academy desk).
- Loopback hosting means phone-on-cellular and shared umpire links fail until deployment.
- Native camera, Android install and iOS build are not verified in the status notes.
- Password recovery does not exist. Lost test passwords stay lost unless a new account is created.
- Credential files under `platform/data/` hold local passwords. They are gitignored and must stay private.

### Documentation conflicts

| Topic | Conflict |
|---|---|
| Test counts | `brain.md` (25 Nov): 49 backend, 56 Flutter. `README.md` and `NET_Z_Connected_Build_Status.md` still quote 46 backend / 49 or 52 Flutter, and an 11 Nov academy note says draws were still missing. The competition code now has draws. Prefer the code, then the newest memory line. This document did not re-run the suites. |
| Roles file header | `NET_Z_Roles_and_Permissions_Matrix.md` opens with “not implemented access controls” (16 Sep) and later documents the 14 Nov workflow that **is** in the code. |
| Academy “not implemented” list | `NET_Z_Academy_Build_Status.md` still says invoices/payments are not implemented. The code now **records** payments, branch fees and PDF receipts. It still does not charge a card or issue a tax invoice. |
| Stack | Master and execution plans describe a future PostgreSQL/`/v1` platform. The repository runs Node and SQLite. |
| Attendance window | `brain.md` says senior, assistant and coach have attendance-window control. The code matches that for the **assigned** coach during the class hour. After the hour, only chief coach or `head_coach` can save. |
| Stage plan vs module priority | Older plans say booking and academy are P1 and tournaments are P2. The 25 Nov decision says Stage 1 is the full academy and Stage 2 finishes home, venues, booking, games and tournaments. Follow the 25 Nov decision. |
| UI direction vs later cleanup | Design direction describes electric blue, lime scores and photo heroes. A 25 Nov cleanup moved Flutter and web admin toward a slate surface and one court-blue accent. Later user direction wins. Check `NET_Z_UI_Design_Direction.md` before changing shared layout. |

### Unclear requirements

Real branch list, plan prices, who may refund, guardian rules, official ranking formula, whether community games are paid, and the legal entity for terms. Listed as D01–D20 and L01–L09.

### Technical risks

- SQLite on one process will not be the production database without a migration.
- PDFs and photos are stored in the database (including data URLs). That will grow quickly.
- Grant checks are spread across `server.mjs`, `academy.mjs` and `academy-operations.mjs`. A new endpoint can forget a check.
- Idempotency and version fields exist for several writes, not for every write.
- No automated backup job is in the server.

---

## 12. Final project summary

| Item | Value |
|---|---|
| Project objective | A complete Net Z platform. Stage 1 is a full academy. Stage 2 finishes home, venues, booking, games and tournaments. Current code is a local demo of a large part of that scope. |
| Total modules | **20** (14 with code, 6 not started) |
| Total user roles | **14 grant roles**, plus **11 privilege flags**. “Player” is a signed-in customer, not a grant. “Student” means an active batch membership. |
| Total screens | **38** connected Flutter screens, **10** admin workspaces, **1** customer website, **1** umpire page. The old prototype is extra and is not live. |
| Completed modules | **1** — class switching, for the confirmed local rule only |
| Partially completed modules | **13** — accounts, booking, games, academy admission, academy training, fees and documents, academy desk, competitions, store, calendar, support, website, web admin |
| Pending modules | **6** — rentals, guardians, real payments, outbound messaging, wellness, production platform |
| Current stage | Stage 1 academy is far along as a local demo and is not a paid academy launch. Stage 2 surfaces exist as demos. Production is not started. |
| Next steps | 1. Lock real academy business rules. 2. Replace recorded fees with a real payment and entitlement design. 3. Add guardians if minors are in scope. 4. Deploy HTTPS and move off loopback SQLite. 5. Then close booking payments, games and official tournaments. |

Original Markdown files were left in place. Use this file as the map, and open the named source file when you need the exact rule.

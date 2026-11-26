# NET Z — Implementation backlog and release evidence

**3 October checkout increment:** local BKG-01 groundwork now includes persisted quote/policy snapshots, expiring court holds, recovery after restart and Flutter checkout/resume, with scoped admin visibility. See `platform/BOOKING_CHECKOUT.md`. M1 remains open: this does not verify payment capture/refund, multi-slot inventory or production services.

**3 October 2026 update:** Flutter is now selected by the owner. A connected local app/API/customer website/web-admin edition has been implemented in this workspace. See `NET_Z_Connected_Build_Status.md` for executed tests and the exact partial coverage. The older production packages below are not marked complete by this local demonstration; provider/M1, guardian, full academy, competition, rental and production-readiness work remains.

Updated 17 September 2026. Consolidated execution index for the existing specifications, not another scope expansion. All production engineering packages below are **planned**. No production implementation, deployment, security assessment or application test passes are recorded here; historical local UI previews are not production evidence. Owners are required responsibilities, not named/hired people. No dates, budget or effort commitments have been approved. Section 7 is the owner's start-to-launch roadmap.

## 1. Build order and milestones

| Milestone | Deliverable | Exit evidence |
|---|---|---|
| M0 — Setup and contracts | Business-owned development accounts, named responsibilities, identity/access contracts, pilot data shape and provider feasibility | Recorded decisions and review; synthetic data clearly separated from real pilot imports. |
| M1 — First complete booking | One venue/court setup, one protected academy interval, another available slot booked from mobile/web, verified sandbox payment and customer/staff ticket | Working end-to-end demonstration plus automated overlap, duplicate-payment and cross-organisation denial tests. |
| M2 — Booking and academy operations | Booking changes/recovery, monthly and package enrolment, calendar, attendance, breaks, private feedback and credentials | Calculation/integration/device evidence; venue and academy operator acceptance. Actual policies needed before live commitments. |
| M3 — Complete P1 service | Host-paid games/private chat, support, notifications, scoped reports, reconciled pilot migration | Guardian/participant access tests, role revocation, complete customer/staff journeys and signed-off opening balances. |
| M4 — Controlled P1 launch | Security review, measured load/recovery, staff training and release rehearsal | Independent security findings addressed/retested; no blocking defects; backup restore and financial reconciliation evidence. Activate one owned branch then remaining three after checks. |
| M5 — Competition P2 | Registration/draws, umpiring/live scores, approved records, rankings/statistics | Referee rehearsal and TR test evidence against published event/ranking rules. |
| M6 — Commerce P3 | Collection and delivery, returns and venue-specific rentals | Retail/rental operator rehearsal and EC evidence including stock races and deposit/refund recovery. |

P1E paid participation/organised games remains a required later capability. Its order relative to P2 is **unresolved (L02)**, not silently fixed by this table. P4/P5 broader master-plan services and integrations remain mapped below; they are not deleted. The latest user-authorised Home reference and its design plan now govern design work; the earlier design pause no longer describes current direction. No Figma creation is established by that plan.

## 2. Engineering backlog

Dependencies are prerequisite implementation contracts, not permission to postpone all review/testing to the end. Start QA/security with foundations. The table is a package-level backlog; the technical lead splits packages into reviewable implementation tasks, keeping these IDs for traceability. Proposed stack/provider choices still require foundation validation.

Owner abbreviations: PO product/business owner; TL technical lead; BE backend; APP mobile/web engineers; OPS infrastructure/operations; QA quality engineering; SEC security reviewer; FIN finance/payment operator; AC academy operator; VN venue operator; RF referee; CO commerce operator. Named assignments remain D19/D20.

| ID | Release | Package / acceptance boundary | Depends on | Lead; reviewer | Decision gates |
|---|---|---|---|---|---|
| FND-01 | P1 | Repository, builds, separate environments, migration/release skeleton; clean checkout builds without production secrets | — | TL/OPS; SEC | D19 |
| FND-02 | P1 | Organisation/branch/resource ownership and scoped permissions; unrelated partner API/file/export access denied | FND-01 | BE; SEC/QA | D13, D16 |
| FND-03 | P1 | Accounts, guardians, staff invitations/MFA/recovery and revocation | FND-02 | BE/APP; SEC | D14 |
| FND-04 | P1 | Audit history, retry-safe commands, durable jobs and operator-visible failed work | FND-02 | BE; QA | D13, D20 |
| FND-05 | P1 | Policy version/acceptance, optional consent, private media and scoped public credential access contracts | FND-03, FND-04 | BE/APP; SEC/PO | D14, D16; legal identity/text |
| QA-01 | P1 | Reusable permission, inventory, payment and guardian fixtures; tests detect injected representative defects in isolated test environment | FND-02, FND-04 | QA; TL/SEC | Synthetic fixtures permitted; real data needs D18 |
| SCH-01 | P1 | One authoritative court allocation engine, holds/expiry and concurrency enforcement | FND-02, FND-04 | BE; QA/VN | D01, D10 |
| SCH-02 | P1 | Recurring class occurrences, exceptions, coaches and protected booking horizon | SCH-01 | BE/APP; AC/QA | D01, D07 |
| FIN-01 | P1 | Provider feasibility, supplier/payment-recipient contract and sandbox setup; unsupported paid use remains disabled | FND-01 | FIN/BE; PO/SEC | D12, D19 |
| FIN-02 | P1 | Verified payment/refund state integration, callback replay defence and reconciliation | FIN-01, FND-04 | BE; FIN/QA | D11, D12, D13 |
| BKG-01 | P1 | Venue onboarding/discovery and one-slot booking through sandbox payment to shared customer/staff ticket | SCH-02, FIN-02, FND-03, FND-05 | BE/APP; VN/QA | D01, D10–D13 |
| BKG-02 | P1 | Multi-slot selection, cancellations/reschedule, price differences, late/duplicate payment and partial-refund recovery | BKG-01 | BE/APP; FIN/QA | D10, D11 |
| BKG-03 | P1 | Reception walk-ins/check-in/waitlist, closures, receipts and assigned finance exceptions | BKG-02 | BE/APP; VN/FIN | D10–D13 |
| CAL-01 | P1 | Source-linked role calendars, events, festival/closure distinction, consented birthdays and substitutions | SCH-02, FND-05 | BE/APP; AC/QA | D01, D07, D16 |
| ACA-01 | P1 | Versioned monthly/package plans, financial and service ledgers, period invoices/receipts, adjustments and reminders | FIN-02, FND-05 | BE; FIN/AC/QA | D02–D07 |
| ACA-02 | P1 | Trial/admission, guardian-linked enrolment and dated batch-seat placement | ACA-01, SCH-02, FND-03 | BE/APP; AC/QA | D01–D05 |
| ACA-03 | P1 | Attendance/corrections, three-absence concern, inactivity review, breaks/return and lifecycle balances | ACA-02, FND-04 | BE/APP; AC/QA | D04, D06, D07 |
| ACA-04 | P1 | Private text/image feedback and basic annotations, progression, transfer, completion, student/teacher IDs and certificates | ACA-03, FND-05 | BE/APP; AC/SEC | D08, D09, D16 |
| COM-01 | P1 | Host/co-host, unbooked status, booking links, join/accept/leave/capacity and game cancellation | BKG-02, FND-03 | BE/APP; VN/QA | D14, D15 |
| COM-02 | P1 | Membership chat, restricted media, blocking/reporting and case-based moderation | COM-01, FND-05 | BE/APP; SEC/QA | D14, D15, D16 |
| NOT-01 | P1 | In-app inbox and selected channels; consent/access recheck, obsolete-reminder suppression and delivery-failure handling | FND-03, FND-04, FND-05 | BE/APP; OPS/QA | D17 |
| OPS-01 | P1 | Support queues, scoped reports/exports, basic enquiries including corporate enquiries and eligible venue reviews | BKG-03, ACA-03, COM-02, NOT-01 | BE/APP; operators/SEC | D13, D16, D17, D20 |
| MIG-01 | P1 | Import approved opening student/guardian records, plans/balances, bookings and classes; dry run and reconciliation | BKG-03, ACA-04 | BE/AC; FIN/QA | D01, D18 |
| REL-01 | P1 | Real-device/accessibility/load/security checks, restore and release recovery, support training and pilot sign-off | QA-01, CAL-01, ACA-04, COM-02, NOT-01, OPS-01, MIG-01 | QA/OPS; SEC/PO/operators | D19, D20 and all applicable P1 policy gates |
| PAYGAME-01 | P1E | Paid participant seats, host onboarding, withdrawals/refunds/settlement and platform-organised sessions | REL-01, COM-01, FIN-02 | BE/APP; FIN/QA | L01, L02 |
| TRN-01 | P2 | Event/category/rulebook, eligibility, entry payments, doubles/team contracts, draws and conflict-aware fixtures | REL-01, SCH-02, FIN-02, FND-05 | BE/APP; RF/QA | L03 |
| TRN-02 | P2 | Restricted umpiring, offline queue/takeover, live snapshots, score validation, result approvals/corrections | TRN-01 | BE/APP; RF/SEC/QA | L04 |
| TRN-03 | P2 | Category finishes, versioned annual points, doubles/pair history, public/private stats, identity corrections and event reports/certificates | TRN-02 | BE/APP; RF/QA | L05, D16 |
| EC-01 | P3 | Exclusive retail catalogue roles, variants, location stock, collection and serviceable delivery checkout | REL-01, FND-02, FIN-02, FND-05 | BE/APP; CO/SEC/QA | L06 |
| EC-02 | P3 | Picking/collection/shipping, delivery exceptions, return inspection, exchanges and reconciled refunds | EC-01 | BE/APP; CO/FIN/QA | L06 |
| RENT-01 | P3 | Venue rental catalogue/assets, interval availability/recommendations, booking-linked reservations and handover | REL-01, BKG-02, FND-02, FIN-02 | BE/APP; VN/QA | L07 |
| RENT-02 | P3 | Return/inspection, cleaning/repair, deposits/disputes, overdue/future shortages and booking-change recovery | RENT-01 | BE/APP; VN/FIN/QA | L07, D13 |
| GROW-01 | P4 | Retained master scope: professional/wellness services, advanced memberships/rewards, corporate/business/franchise workflows | REL-01 | PO/TL; relevant operators | L08; refine package dependencies before build |
| INT-01 | P5 | Retained supported integrations, historical sports import and advanced analytics/tagging with provenance | REL-01 | TL/BE; SEC/QA | L09; relevant TRN/commerce/service prerequisites before build |

P2 and P3 also require the same security/recovery/operator release gate as REL-01, tailored to their modules. A dependency on REL-01 describes planned production sequencing; independent specification and synthetic integration work can proceed earlier. No paid provider scenario can go live merely because a sandbox demo worked.

## 3. Immediate implementation packet

First priority is FND-01–05, QA-01, SCH-01–02 and FIN-01–02, leading to BKG-01. Build one end-to-end slice before expanding screen count. The technical lead should prepare entity relationships and API/operation contracts for identity, scope grants, court allocations, accepted policies, payment attempts and tickets, with error/retry behaviour from existing lifecycle documents.

Use clearly labelled synthetic organisations, a protected academy slot, another bookable slot and a synthetic independent partner for isolation testing. Real branch names/counts/hours and student balances are needed for actual pilot configuration, not to invent production data during foundation tests.

Foundation contract packet drafted: `NET_Z_Foundation_Data_and_Operation_Contracts.md` specifies logical records, scoped commands, quote/hold/acceptance/payment/ticket operations, transaction boundaries and M1 test expectations. This is contract-design progress only; package implementation and EV evidence remain planned/not executed. No database/API or seed data exists from this packet. Next engineering handoff converts reviewed contracts into schema/API definitions and estimates against named team capacity.

Machine-readable review artifacts now exist in `specs/m1/`: draft PostgreSQL DDL, eight-operation OpenAPI 3.1.1 subset, README and first work package. Structural validation passed for OpenAPI, 38 internal references, 12 schema sample checks and SQL parsing (31 statements); hashes/limitations are in `validation-report.json`. No database migration, actual constraints/concurrency, application APIs, permissions or payment provider tests were executed. These are design-validation results only and do not mark EV-01/02/03 or any implementation package accepted. Provider checkout/webhook and guardian contracts are explicitly unfinished; adult one-slot M1 narrowing does not remove full P1 scope.

Parallel engineering, once staffed, can divide into: access/contracts and infrastructure; court/calendar integrity; provider/finance integration; mobile/web clients against reviewed interfaces; QA/security fixtures. Assign one owner to each shared contract. This is a staffing suggestion, not a claim that agents or developers have been dispatched.

## 4. Decision gates: what can proceed and what must wait

| Decision set | Can progress now | Must be resolved before |
|---|---|---|
| D01 pilot inventory/student distribution | Synthetic fixtures and configurable models | Real schedules, load assumptions and migration |
| D02–D09 academy plans/lifecycle values | Versioned plan schema and confirmed attendance/progression rules; labelled example calculations | Actual plan enrolment, invoices, break/expiry computations and operator acceptance |
| D10/D11 venue policies | Configurable booking/recovery flows and synthetic cancellation examples | Live checkout and binding refund/reschedule calculations |
| D12 funds/provider | Evaluate declared provider/supplier model and sandbox adapter | Real customer funds, partner payouts and settlement promises |
| D13/D14 access and identity | Confirmed role boundaries and denial fixtures | Final sensitive-operation approvals, real guardian/account recovery and privileged access |
| D15–D17 privacy/chat/notifications | Versioned consent/audience interfaces and synthetic messaging | Real child/private-data workflows, retention and enabled communication channels |
| D18 migration | Mapping/reconciliation templates | Importing real student/guardian/financial data and opening pilot balances |
| D19/D20 ownership/team/service targets | Task-level planning and technical risks | Infrastructure ownership/procurement, reliable dates/costs, production operations and release sign-off |
| L01–L09 later settings | Architecture extension points and module specifications | Corresponding paid community/competition/commerce/advanced capability activation |

User authorised random/sample pilot data on 16 September (“give randomly”). Use the following fictional owned-branch fixtures. Neighbourhood names are labels only, not verified business locations. Ten students combined is an explicitly selected synthetic scenario, not confirmation of the real student total.

| Fixture ID | Demo branch label | Courts | Synthetic students |
|---|---|---:|---:|
| DEMO-B01 | NET Z Demo — Rajajinagar | 3 | 3 |
| DEMO-B02 | NET Z Demo — Malleshwaram | 4 | 3 |
| DEMO-B03 | NET Z Demo — Whitefield | 2 | 2 |
| DEMO-B04 | NET Z Demo — JP Nagar | 3 | 2 |
| Total | Four fictional owned branches | 12 | 10 |

Use identifiers DEMO-STU-001 through DEMO-STU-010 without real contacts, DOB, addresses or payment credentials. These fixtures may support staging examples; no database seed or actual branch record is created by this document. Add a separate synthetic independent organisation for isolation tests, not as a fifth confirmed pilot branch. Actual operating hours, batch assignments, inventory, existing balances and branch identity still require verification before real launch under D01/D18. Do not invent live prices or business policy from permission to choose sample branches.

## 5. Evidence tracker — initial baseline

All evidence cells intentionally start empty of implementation claims. Source documents contain test specifications, not passing results. Counts below refer to their local scenarios and must not be added up as independent test coverage; scenarios overlap and require additional tests as code is designed.

| Evidence ID | Packages / source | Current status | Evidence required before acceptance |
|---|---|---|---|
| EV-01 | FND/QA; Roles and Permissions Matrix, existing negative scenarios plus CH01–CH08 channel/context cases | Planned; not executed | Reviewed permission map, code/build references, denial/revocation, child/context switching and web-only admin tests; security review |
| EV-02 | FND-05; Terms and Consent Development Plan, 10 scenarios | Planned; not executed | Versioned acceptance records, guardian/optional-consent tests and authorised published text |
| EV-03 | SCH/BKG/FIN; Booking and Payment Lifecycle, BP01–BP16 | Planned; not executed | Allocation concurrency, sandbox callbacks/refunds/recovery, reconciliation and customer/staff journey evidence |
| EV-04 | ACA/MIG; Academy Lifecycle, AC01–AC15 | Planned; not executed | Approved plan examples, exact balance/invoice results, attendance/break corrections and migration reconciliation |
| EV-05 | COM/CAL/NOT; Community Lifecycle, CM01–CM17 | Planned; not executed | Membership privacy, host-closed/capacity handling, calendar consistency, consent withdrawal and failed-delivery/role-revocation evidence |
| EV-06 | TRN; Tournament Lifecycle, TR01–TR16 | Planned; not executed | Rulebook-linked scoring/draw/ranking results, offline rehearsal and referee approval |
| EV-07 | EC/RENT; Commerce Lifecycle, EC01–EC16 | Planned; not executed | Stock races, carrier/pickup, inspected returns, rental shortages/deposit reconciliation and operator approval |
| EV-08 | Every release; Execution Plan §16 | Planned; not executed | Threat review, dependency/secret/code/configuration checks, independent security report, fixes and retest |
| EV-09 | REL and later releases | Planned; not executed | Real Android/iOS/web, accessibility, agreed performance targets, backup restoration, deployment recovery and incident rehearsal |
| EV-10 | MIG/REL | Planned; not executed | Approved input mapping and data counts/balances, dry run, discrepancy closure, staff training and pilot acceptance |

For each task/test record maintain: requirement and package IDs; policy/rule version; named owner; state (planned/in progress/implemented/tested/operator accepted/released); code change and build; environment and synthetic/approved dataset; expected/actual result; dated evidence; defect links; reviewer. A reviewable commit is not automatically tested; a passing test is not automatically business acceptance. Keep fixtures and evidence free of unnecessary private information.

Never mark a whole package complete while required exceptions or tests remain unresolved. Track deferred work explicitly by release and impact. For security findings, document severity, affected workflow, mitigation, fix and retest; cosmetic reclassification cannot bypass the release gate.

## 6. Release and estimate discipline

Proposed gate from execution §16: no unresolved critical/high security vulnerabilities or release-blocking privacy, payment, inventory or data-loss defects. Other known issues need explicit disposition/owner, not a zero-bug claim. Core user/operator journeys, provider reconciliation, real-device testing, restore/recovery and support readiness must have actual evidence. Apply the same gate after material later-module changes.

Estimate packages only after technical lead review of dependencies, current codebase, unknowns and acceptance work. Include integration, privacy/security review, migrations, real-device QA, independent testing, remediation, training and launch support. Track one-time development separately from hosting/media/maps/notifications/payment/carrier/support costs. Choose dates from available named-team capacity and first-slice results; no fixed duration can be responsibly inferred from the planning documents alone.

Next planning-to-build action: review the existing foundation contracts and specs/m1 draft packet, resolve the relevant auth/runtime/provider boundaries, assign ownership and begin FND-01. Do not recreate the already drafted contract packet. Use the authorised synthetic pilot fixtures; real pilot data remains a launch requirement. Section 7 explains the implementation order to the owner. This tracker is not a live software implementation.

## 7. Owner's start-to-launch roadmap — 17 September 2026

User wants to begin development and requests the complete execution path. This roadmap organises the existing packages; it does not mark them implemented or authorise buying services/publishing an unfinished app. Budget is flexible but not unlimited. Estimate spending and effort per milestone, then revise forecasts using actual throughput. Existing detailed specifications remain the source of business rules.

23 September channel/scope update: all admin interfaces in this roadmap are WEB ONLY. Native mobile is ordinary NET Z plus explicitly granted student/parent, coach/teacher and umpire contexts. See §9 below; older “staff” wording must not be read as native admin access.

### Stage A — Project ownership and build setup (M0 / FND-01)

Owner outcome: one organised project that can be built and recovered, with business-owned access.

- Confirm the proposed mobile/web/backend stack from execution plan §26: React Native + Expo, Next.js customer/admin web, TypeScript backend and PostgreSQL. Figma is the design tool; Antigravity is the AI coding environment. Flutter is an alternative, not a second mobile build. Select supported pinned versions after compatibility checks.
- Keep code, design assets, contracts and automated checks in an owner-controlled private repository. Proposed layout: apps/mobile, apps/web, apps/admin, services/api, packages/contracts, packages/design-tokens, docs and tests. This is a proposed layout, not created directories. Avoid competing edits to the same files and avoid placing secrets or customer data in the repository.
- Establish development (synthetic data), staging (release rehearsal) and production (real use) separation, automated build/checks and a secrets store. Name an integration lead, design reviewer, operator and release reviewer; agent tasks may cover implementation responsibilities but do not replace accountable owners.
- Configure Antigravity project rules to read brain.md and relevant specifications, report changes/test evidence, and preserve source history. Inspect/install only needed trusted skills. No automatic access to live money or unrestricted customer records.
- Start app-store/payment-provider ownership/onboarding preparations early; accounts remain owned by the business. Provider identity/supplier/payment recipient and support responsibilities must be resolved before transactions go live.

Exit: clean checkout builds starter projects, configuration is reproducible, environments are isolated, and changes have a working review/check path. No production secrets are needed to show this.

### Stage B — Design foundations and screen contracts (parallel with M0)

Owner outcome: the chosen Home design translated into a consistent, usable system.

- Use the exact latest reference recorded in UI design direction. Prepare logo, racket/shuttle hero, coaching cutout, membership artwork, court photography and community banner; track asset provenance/licences. Approve one normal-size Home screen before expanding.
- Create reusable colours, type, spacing, icons, buttons, cards, tabs, forms, sheets, calendars and status states. Specify responsive behaviour and restrained logo/UI motion with reduced-motion alternatives.
- Design the first booking flow and its failure states, then academy and admin layouts. Include guardian/role switching, empty/loading/error/offline views, long names, keyboard and large text. Show personal tabs Home / Explore / Book / Community / Profile as agreed.
- Design public website entry pages for Home, Venues, Academies, About, Contact and relevant published policies. Signed-in web journeys share the same customer records. Later-module pages appear only when enabled.

Exit: owner approves visual comparison with the reference and a designer/implementer can build the booking screens from components and clearly stated behaviour. Static screens do not count as working payments or permissions.

### Stage C — Shared access, data and scheduling foundation (FND-02–05, QA-01, SCH, FIN)

Owner outcome: all branches use one consistent system with correctly limited access.

- Implement reviewed database migrations and seed the four fictional branches/12 courts/10 synthetic students, plus a separate synthetic partner for isolation checks. Replace no real records.
- Implement account sessions, staff invitation/revocation, privileged-account protection and scoped organisation/branch permissions. Resolve guardian/recovery choices before implementing real junior account access.
- Implement policy acceptance versions, private files, limited QR verification contracts, audit records, safe repeated commands and durable background work.
- Implement shared court inventory, class reservations, slot holds/expiry, calendars and provider sandbox contracts. Test against the actual selected database, not only mocked storage.

Exit: another branch cannot read or edit protected records; revoked staff lose access; concurrent holds cannot overlap; replayed requests cannot duplicate actions. Verify actual outcomes and record failures as well as passes.

### Stage D — First working booking from customer to staff (M1 / BKG-01)

Owner demonstration: a customer sees a free court, selects it, accepts terms, completes a sandbox payment and receives a booking visible to the assigned venue admin; an academy-reserved slot remains unavailable. Run on a real Android/iPhone build and customer web, with the admin browser view connected to the same service.

Review the existing M1 draft rather than treating it as deployable. Its adult one-slot subset is deliberate. Cover two customers competing, expired holds, interrupted payment, duplicate/late provider messages, mismatched amounts and recovery. Demonstrate restart/reload persistence and staff/customer consistency. No simulator pass is represented as provider-sandbox proof.

Exit: automated and operator-observed evidence for this complete slice. Use measured effort here to forecast the remaining packages and spending.

### Stage E — Complete booking and academy operations (M2)

- Booking: multi-slot selection, clear price/policy review, confirmation/check-in, reception bookings, closures, cancellation/reschedule, permitted refunds and finance exceptions.
- Academy: trial/admission, guardian-linked students, branches/coaches/batches, monthly and session plans, invoices/receipts/dues, attendance and corrections, three-miss follow-up and inactivity review.
- Lifecycle: approved breaks freeze eligible unused training/release seats; controlled return; coach-recommended/admin-approved progression; transfer, completion and withdrawal remain distinct.
- Learning records: private text/image feedback and basic mistake annotations, student/teacher ID cards, certificates and minimal QR verification.
- Calendar: timed classes/bookings/events, staff event creation, festival versus closure distinction, and consented staff-only birthdays.
- Management: Super Admin, academy group/branch, venue group/branch and coach workspaces built together with their actual operational flows. Future commerce roles do not expose inactive retail functions.

Exit: academy/venue operators rehearse full workflows and verify financial/training balances. Resolve actual plan prices, absences, break calculations, slot/cancellation settings and other applicable D01–D14 decisions before live commitments.

### Stage F — Complete P1 community and service operations (M3)

- Playo-style hosting: public/invite-only, host/co-host, proposed versus booked venue, requests/acceptance, capacity, manual close/reopen, accepted-player chat, leaving/cancellation and calendar updates. Phone/email/DOB stay private. Ordinary hosting grants no venue-admin authority.
- Add guardian restrictions, blocking/reporting, scoped moderation, support queues and notifications. Finalise retention/audience/channel decisions; a push notification is not guaranteed delivery.
- Complete customer web, responsive admin use, scoped reporting/exports and public site content. Prepare verified real pilot data, migration dry run and reconciled opening fees/entitlements/bookings.

Exit: complete player/guardian/host/coach/venue/academy/Super Admin journeys work in staging with permission and recovery evidence. P1 remains host-paid; do not advertise participant Pay & Join as live yet.

### Stage G — Release rehearsal and independent checks (M4 / REL-01)

- Test actual Android/iPhone and supported desktop/mobile browsers, accessibility, slow/interrupted networks and the agreed peak-load profile.
- Review security independently; fix and retest blocking access/privacy/payment findings. Verify logs/support tools do not reveal hidden contact or child information.
- Restore backups into a test environment; rehearse deployment rollback, outage response and pending-payment reconciliation. Define incident/support owners, response targets, retention and recovery objectives before acceptance.
- Finalise user-facing terms/consents, privacy disclosures, refund/support processes and app-store materials, including reviewer access to protected flows where required. Obtain appropriate business/legal review; store approval remains external.
- Train branch operators and rehearse opening-day support, refunds, attendance corrections and escalation.

Exit: evidence EV-01–EV-05 and EV-08–EV-10 accepted as applicable; no unresolved critical/high security issues or blocking privacy/payment/inventory/data-loss defects. Other known issues have an explicit owner and disposition. This is a release gate, not a zero-bug promise.

### Stage H — Controlled launch and monitoring

Activate one owned branch first, observe real booking/payment/attendance/support outcomes, then expand to the remaining three after reconciliation and operator acceptance. Verify actual branch details and student counts instead of deploying demo fixtures. Coordinate existing reception/external booking processes to avoid two systems selling the same inventory.

Use controlled release availability and verified recovery procedures. Monitor failed checkout, refund backlog, booking conflicts, permission failures, crashes, slow screens, notification failures and operator support requests. A live incident has an assigned responder and pause/recovery process. Do not promise untested external-booking integrations.

### Stage I — Add the remaining platform modules

| Release | Scope | Before activation |
|---|---|---|
| P1E | Pay & Join, participant seat/payment flow, host settlement, refunds/disputes, organised sessions | Final funds/host model and policies; payment/seat races and cancellation reconciliation. Recommend addressing this soon after P1 because user prioritises Playo-style hosting; order relative to P2 still needs a decision. |
| P2 | Tournament categories/eligibility, entries/draws/fixtures, restricted umpire access, offline scoring/recovery, live spectator scores, approved results, rankings and player history | Published scoring/age/ranking rules; referee rehearsal; offline conflict and correction tests; privacy approval. All eligible approved calendar-year results/equal weights/individual doubles history remain confirmed. |
| P3 | E-commerce-admin retail control, variants/stock, collection and home delivery, fulfilment/returns, venue-admin rentals and deposits | Seller/carrier/return policies; stock and time-availability tests; never recommend unavailable local rentals. |
| P4 | Nutrition/professional consultations, private plans and progress, extended memberships/rewards and business/franchise services | Qualified service ownership, consent/access/retention, complete service and financial policies. |
| P5 | Supported integrations, historical match imports, advanced analytics/video tagging | Data provenance, mapping/reconciliation, required capture workflow and security review. |

Each expansion repeats design, implementation, QA/security, operator rehearsal and controlled release. Casual game participation never silently becomes approved tournament ranking data.

### Stage J — Ongoing product operation

Maintain dependency/security updates, device/OS compatibility, backups with periodic restore drills, payment/stock reconciliation, content/moderation support and performance/cost monitoring. Schedule regressions before releases and maintain migration/rollback compatibility. Prioritise improvements from measured use and support issues. No final launch removes the need for maintenance.

### Immediate first work cycle and owner decisions

Start with FND-01 and the approved Home/component work in parallel once implementers are assigned; review existing M1 contracts, then implement access/scheduling/payment foundations and the complete booking slice. Each task must state requirement IDs, expected behaviour, code changes, actual checks, remaining defects and a demonstrable result. Use one integration owner and isolated changes for parallel agent work.

Owner decisions needed progressively: stack/provider selection and account ownership first; login/guardian and admin approval model before identity rollout; actual booking/academy pricing and break/cancellation values before operator acceptance; real pilot inputs, published policies, support owners and measurable service targets before launch. Not every later tournament/retail decision must block initial development.

Dates and spending are milestone estimates, not a fixed promise: include design/assets, implementation, provider integration, human technical/security review, testing/fixes, migration, launch support and recurring operations. AI subscriptions alone are not the total cost. Request a revised forecast after M1 and when adding scope. The owner approves business behaviour and spending; technical reviewers assess implementation evidence.

## 8. Review of Antigravity implementation proposal — 17 September 2026

Source: user-supplied attachment `C:/Users/admin/.codex/attachments/597ed39d-bf4e-4af1-874b-bbae6f5d4dd7/pasted-text.txt`. This review checked the actual Desktop project AppRoot.tsx and package.json, plus this workspace's M1 contracts. It did not modify application code or execute browser/native/backend checks. Desktop M1 work-package and validator paths exist, but their contents were not compared for version identity in this review. Coordinate a canonical specification copy before implementation rather than silently diverging the two workspaces.

Disposition: proceed with bounded structure/Home work after corrections; revise Phase 3 before treating it as the real M1 booking implementation.

1. `netz-app/src/booking/bookingService.ts` may be an API client, not the authority for prices, inventory, payment or permissions. Put business handlers in a separately running backend with persistent PostgreSQL transactions and overlap constraints. Specify actual server routes, migrations, jobs and customer/staff reads; name authenticated session and scoped-authorisation enforcement. A client-side role switch is not isolation evidence.
2. Separate local payment simulation from an actual provider sandbox. Finalise checkout bootstrap, trusted event verification, provider/account/environment association, amount/currency checks, pending/unknown reconciliation, duplicate/out-of-order events and recovery. Do not claim full M1 completion while only “simulated payment verification” exists.
3. Ten minutes is an unapproved hold setting: configurable, labelled demo default until decided. Persist server expiry and transition it transactionally; a client timer is display-only. Keep payment state separate from hold/booking/refund state.
4. Test actual concurrent database/API requests, process restart, expiry racing capture, late capture after another customer acquires the court, multiple captured attempts, changed payload with reused idempotency key, invalid payment evidence, stale quote/terms and revoked access. Preserve late/excess payment evidence and recovery obligations instead of silently confirming or dropping it.
5. Structural spec validation and TypeScript checking remain useful but do not prove executed reservation constraints, payment integration or private-data isolation. Record simulator, real provider sandbox, browser and real-device results separately; mark unexecuted items honestly. M1 still includes matching customer mobile/web and assigned staff visibility.
6. Custom navigation is not automatically suitable because an existing-project skill discourages churn. Inspected code tracks route/history only in React state; Android Back on Home calls reset() and returns to preview login. Correct this unintended authentication transition, then verify browser history, refresh, invite/deep links, checkout return/recovery and protected screens before claiming readiness. Migrate only if requirements justify it; preserve the raised tab design.
7. Visual fidelity: retain the reference greeting/layout; do not add a family/workspace badge to the header without a design need. A “3 courts” label is not distance; use actual/labelled sample km or a correctly named court-count badge. Do not introduce extra ratings/counts/prices that change the reference layout unnecessarily. Avatar status must not imply a real presence service unless implemented.
8. Reduced motion must work when the setting changes, not only at initial render. Keep the logo reveal non-blocking and check actual native builds in addition to a 390px browser preview. Screenshots demonstrate appearance, not authentication or provider correctness.

Source inspection confirms a local Expo application exists; it does not establish the attached claims that all routes are fully functional, SDK integrations have passed native testing, or backend/payment work has begun. Engineering package/evidence statuses stay unchanged until actual executable results are recorded.

## 9. Web-only admins, mobile context switcher and academy discovery — 23 September 2026

Confirmed user direction from 18 September, continued 23 September. Roles and Permissions §1A is the access contract; screen map AD-01–AD-05 and revised SH-02 specify UI. Super Academy Admin is the existing Academy Group Admin role, not a newly invented global superuser.

Implementation changes to existing packages:
- FND-02/03/QA-01: separate web-admin and permitted mobile capabilities, return current eligible contexts from the server, bind actor/subject/branch scope, handle grant expiry/revocation, and run CH01–CH08. Review the draft /v1/me/workspaces contract before using it; raw administrative grants must not become native switcher entries. Do not trust a client platform/role flag as authority.
- APP/shared SH-02: ordinary NET Z is available without academy access; avatar/profile entry exposes only granted contexts. Support multiple linked children/academies with clear labels and separate caches, subscriptions and pending-response handling. No mobile admin routes, even for Super Admin. Responsive web admin remains accessible in a browser.
- ACA-02/04 and OPS-01: public academy/branch directory, academy profile, coach profile, academy ratings/reviews and private My Academy entry. Add AD-01–05 to acceptance scope; actual review-submission rules require owner agreement before activation. Permissions distinguish published profile editing through web admin from private teaching/student data.
- TRN-02: restricted umpire context remains mobile in P2, enabled by assigned rights; tournament management stays web. Other specialist contexts require explicit scope and release readiness.
- BKG-01/M1: assigned venue-admin confirmation is demonstrated in the web portal. A client-side admin role dropdown is not an acceptable implementation. Ordinary customer's mobile/web booking flow is unchanged.

Recommended build order: access/channel contracts and SH-02 states first; public academy/coach screens and authorised My Academy shell next; then connect real scoped data and execute separation/revocation cases. Preserve the approved Home look and existing code; inspect the current application before changes. No app code was changed or tests executed by this planning update.

Additional directory verification: published-only results; unlinked customer denied private academy endpoints; empty review state; average/count derived from approved eligible reviews; academy ratings kept distinct from court ratings/rankings; moderated public identity for minors; academy/coach profile IDs never grant access. Review policy still needs eligibility, duplicate limits, aggregation, edit/removal/appeal and moderation ownership. No fake review counts or independently verified coach credentials may be claimed.


## 10. New mobile visual reference and Flutter design prototype — 23 September 2026

The latest five attached screenshots supersede the older monochrome Home. UI direction and screen-map navigation were updated. Reference originals copied unchanged to design/reference-2026-09-23/. Historical design evidence archived, not overwritten as new test evidence.

Figma file creation succeeded (1ATh1kLaq9wDeQupHQeMCD), but Starter-plan MCP limit blocked the next calls. The file is empty. User explicitly allowed a Flutter alternative: netz-mobile-prototype is a separate mobile UI prototype with sample local interactions, not a production stack migration. No change to the existing Expo app or M1 backend evidence.

Prototype source includes shared components/motion, public discovery, booking/rental/review, academy/guardian and assigned teaching contexts, community hosting/chat, commerce bag/fulfilment choice, and tournament/player/umpire concepts. All admins remain web-only. Test/build/visual outcomes must be read from its README and review evidence; empty Figma file and simulated state must not be called completed live services. Final production phase order is unchanged.

Verification update, 24 September: separate Flutter prototype passed 10 widget tests, analyzer reported no issues and release browser build succeeded. Route layout sweeps covered 360/390/430px; targeted large-text check used 1.3×. Five initial golden screenshots were inspected; local browser slot/rental smoke passed. Evidence in netz-mobile-prototype/README.md and logs. No native/device, production backend/payment/security or completed Figma evidence.


Revision verification, 24 September: 12 widget tests passed; analyzer clean; release web build succeeded. New checks cover nearby filtering, pending requests without seat consumption, per-game accepted membership/chat and full games. Layout sweeps retain 39 routes at 360/390/430px; seven major screens including Games pass 1.3× text checks. The Games review image and running browser Home venue rail / Games participant-and-seats cards were visually checked. No real location service, shared capacity backend or native device test is implied.


## 11. Compact mobile density and animated navigation — 24 September 2026

User requested smaller UI and a professional curved animated navigator. Updated shared Flutter tokens/components, Home/venue/game sizing and header. Replaced the fixed gradient wave with a smaller white dock whose curved recess and gradient active bubble travel to the selected destination. Preserves Games discovery, court booking and granted-context rules. Reduced motion makes dock movement immediate. UI direction §13 records exact sizes and motion.

13 widget tests pass, including the new navigation intermediate/end position, reduced-motion and deselection checks; prior route sweeps and seven larger-text screens remain covered. Updated six local golden images; inspected Home/Venues/Games. Analyzer reported no issues. These are local prototype results, not native device performance or backend/security evidence.


## 12. Reference sizing contract and Store composition — 24 September 2026

Latest user references saved under design/reference-2026-09-24. Navigation explicitly excluded: retain the modern dock. Added shared MobileSize contract and future-feature rule to AGENTS; details in UI direction §14. Rebuilt Store with six icon categories, independent product imagery, featured grid, save/add controls, offers and brands. Reference Home/Store banners and compact venue cards align the composition. All 14 widget tests pass, including the new Store interaction checks, width sweeps and 1.3× text. Analyzer clean. Reviewed updated Home/Venues/Store/Store-bottom images. No change to production scope, no real commerce or brand partnership. Native builds and Figma remain unverified/blocked as previously recorded.

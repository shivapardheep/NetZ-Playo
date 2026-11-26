# NET Z — development execution plan

15 September 2026 · Planning baseline · Design work paused at the user's request

This document turns the agreed platform scope into engineering work, dependencies and release evidence. It does not claim production software has been built or tested. Existing interactive previews use temporary sample data; they are references, not the backend, account system, inventory or payment implementation. Their demonstration capacities, dates, prices and training balances are not approved business policy.

## 1. Authority and scope

Use the user's confirmed decisions first, then the [master scope](NET_Z_Master_Platform_Plan.md), [operating rules](NET_Z_Operating_Rules_and_Scenario_Review.md), and [Playo feature register](NET_Z_Playo_Reference_Feature_Plan.md). The original PPT is reference material; its coverage register remains in master-plan section 15. Playo is a behaviour benchmark based on documented public features, not a verified specification of private operations. No fresh design work is included in this plan.

Booking and academy remain the first customer release. Calendar, necessary administration, guardian access, discreet community hosting/chat, support and financial reconciliation are part of that release. Tournaments and commerce remain committed later modules, not forgotten scope. The 68-screen baseline and 34 Playo reference families are traceability aids, not a final size or effort estimate.

Every build task must record: requirement source, permitted actors, owning module, inputs/output, business rules, state changes, failure/recovery behaviour, dependencies, acceptance examples, test evidence and release package. Unresolved commercial rules stay marked open; sample defaults must not enter production unnoticed.

Latest confirmed inputs: the first academy release supports both monthly plans and session packages. The pilot covers four owned branches and approximately 10 students. For estimation, treat 10 as the total across the four branches unless clarified; the distribution is not yet supplied. No partner-venue pilot count has been provided. Partner capability remains required, but paid partner launch is not assumed to be part of this initial cohort.

## 2. Product structure

Build one NET Z account system and shared backend serving:

- Android and iOS applications for ordinary NET Z use plus granted student/guardian, coach/teacher and umpire contexts; no administrator workspaces in the native app (23 September confirmed update).
- A responsive public website and personal account area.
- A separate responsive web administration portal for all administrator roles, detailed calendars, finance, reports and configuration. One identity/backend is shared, with channel-appropriate authenticated sessions and explicit scoped permissions; administrative operations are not exposed by native-app role switching.
- In P2, a restricted umpire workspace for assigned matches. A separate installable umpiring app can reuse this backend if distribution needs justify it; it must not create separate player or result databases.

Website marketing pages may be publicly readable. Student, staff, financial and operational records require authenticated access. One codebase does not mean every role receives every function, or that mobile and web must use identical layouts.

## 3. Administration and ownership

| Role | Implementation responsibility | Boundary to enforce |
|---|---|---|
| Platform Super Admin | Organisations, platform rules, integrations, commissions, privileged appointments and oversight | Owner-authorised role only; sensitive actions need strong authentication and an audit record |
| Platform Operations Admin | Assigned onboarding and support portfolio | Cannot grant Super Admin or E-commerce Admin, change platform policy or browse unrelated private records |
| Academy Group Admin | Owned branches, branch-admin appointments, network reporting, explicit affiliations | Independent partners share only contracted records and actions |
| Academy Branch Admin | Admissions, students, guardians, batches, timetable, attendance, progression, fees and credentials | Assigned branch; finance, exports and refunds can be separate grants |
| Venue Group Admin | Assigned venue network and venue-admin appointments | No implied academy/student access |
| Venue Branch Admin | Listing, courts, prices, walk-ins, bookings, closures and assigned rental inventory | No retail catalogue editing or overriding another organisation |
| Coach | Assigned batches, attendance, feedback, assessments and progression recommendations | No automatic fee export, promotion approval or unrelated student access |
| E-commerce Admin | Retail products, prices, offers, stock and permitted order operations | Only Super Admin appoints/removes this role; venue rental access is separate |
| Tournament organiser / umpire | Assigned tournament operations / assigned match scoring | Umpire has no finance or academy-administration rights |
| Player / guardian / host | Own bookings, linked children, accepted games and own hosting | Hosting a game never grants venue ownership or staff access |

The Super Admin can appoint a branch admin directly, including for Rajajinagar. A person may hold several explicit roles. Retail catalogue editing still requires the E-commerce Admin role even when performed by the platform owner.

Engineering rule: check actor, organisation, branch, resource, requested action and any affiliation grant on the server. Do not trust a selected role or branch identifier from a phone. Apply the same check to files, exports, searches, background jobs and live subscriptions. Revoke active access when assignments end; do not leave cached private records accessible. Support investigations must have a reason and a limited scope.

## 4. Technical direction

Current owner decision, 2–3 October 2026: **Flutter/Dart for the mobile app**, with a connected customer website, web-only administration and shared backend. This overrides earlier React Native/Expo recommendations, including §26. A working local Flutter + Node/SQLite + responsive web edition now exists; see `NET_Z_Connected_Build_Status.md` for exact coverage and evidence. It is not full M1 acceptance or a production deployment.

Production proposal for the remaining system: responsive web, a modular backend, PostgreSQL for authoritative records, private object storage and background workers. Next.js/TypeScript remain possible web/backend choices rather than a claim about the current plain-JavaScript local implementation. Select and pin production services after integration review; no procurement is implied.

[Expo](https://docs.expo.dev/) documents a shared JavaScript/TypeScript approach across platforms. [Next.js](https://nextjs.org/docs) provides the proposed web framework. [PostgreSQL constraints](https://www.postgresql.org/docs/current/ddl-constraints.html) support integrity controls at the database level. Supported versions, native payment/maps compatibility, accessibility and deployment configuration must be validated in the foundation build and pinned there.

Use distinct modules for identity/access, scheduling, booking, academy, community, finance, competition, commerce and operations. Each owns its data and write operations. Shared web/mobile types reduce integration mistakes, but the backend remains authoritative for prices, permissions, eligibility and state changes.

Keep provider integrations behind defined interfaces: payments/marketplace settlements, maps, email/SMS/push, delivery and media processing. Razorpay Route remains a candidate inherited from the master plan, subject to account approval and the actual merchant/partner arrangement. Its [linked-account documentation](https://razorpay.com/docs/payments/route/linked-account/) describes split recipient funds and related operations; that does not establish NET Z account eligibility or commercial terms. Do not promise split settlements or accept partner payments before this arrangement works for NET Z.

A transaction saves the business change and a corresponding delivery job together. A worker sends confirmations, generates documents or updates derived statistics after the transaction commits. Retry keys prevent duplicate effects. Notifications must never decide whether a booking or payment succeeded.

## 5. Core data model and invariants

| Module | Core records | Non-negotiable invariant |
|---|---|---|
| Accounts | Account, private identity, public profile, guardian link, consent | Contacts and DOB are excluded from public responses; phone changes do not create a new sports identity |
| Access | Organisation, branch, role assignment, affiliation grant | No cross-organisation access without an active explicit grant |
| Scheduling | Physical court, series, occurrence, allocation, closure, coach availability | One physical court has one authoritative inventory |
| Booking | Price quote, order, slot line, policy snapshot, booking, check-in | Multiple dates/courts are individual lines; accepted terms and amounts are retained |
| Academy | Student, enrolment, programme, batch seat, session attendance, assessment, feedback | Training level, enrolment status, attendance concern and fee status are separate |
| Finance | Invoice, payment attempt, allocation, refund, commission and settlement entries | Exact minor units and currency; reconciliation retains the origin and history of every amount |
| Community | Game, host/co-host grant, participant membership, conversation, message | Interest/request is not accepted membership or a confirmed court |
| Credentials | Issuer, holder, credential, verification token, status | QR verification reveals only the permitted minimum; revocation remains discoverable |
| Competition | Rule version, category, entry, pair, fixture, score event, approved result | Only authorised verified results feed the appropriate statistics/ranking calculation |
| Commerce | Product/variant, sales stock, rental asset/pool, hold, order, shipment, return | Sales quantities and time-based rental availability are distinct |

Allocation intervals include any configured changeover buffer. The database must reject overlaps for active holds and confirmed allocations even when requests arrive simultaneously. A cache may accelerate discovery but cannot authorise a sale. Hold expiry releases only that hold's allocation, not a later booking.

Booking, payment, refund and settlement are separate state machines. A cancelled booking may still have a processing refund; a successful payment may require recovery if its court hold expired. Never collapse those cases into one paid/unpaid flag.

For each privileged write, retain actor, scope, previous/new state, reason where required and server time. Mask private information in logs and crash reports. Define retention and deletion procedures before live collection; this plan does not set legal retention periods.

## 6. First-release work packages

| Package | Concrete development output | Dependency / completion evidence |
|---|---|---|
| P0.1 Requirements | Approved/open decision register, task backlog, module contracts and test cases | No silent policy defaults; source attached to each requirement |
| P1A.1 Delivery foundation | Repository structure, development/staging/production separation, automated checks, secrets, deployments and migrations | Reproducible mobile/web builds; tested failed-deployment recovery |
| P1A.2 Accounts | Sign-in/recovery, sessions, guardian linking, staff invitations and strong admin authentication | Recovery cannot take over another person's history or dependants |
| P1A.3 Access | Organisation/branch setup, role grants, affiliation scopes and audit | Two independent organisations pass isolation and revocation tests |
| P1A.4 Shared services | Court identities, uploads, notification jobs, finance records and payment sandbox adapter | Retried jobs and callbacks do not duplicate state changes |
| P1B.1 Venue onboarding | Ownership/application review, branches/courts, facilities, prices, policies, publication and payment readiness | Incomplete/unapproved venues cannot accept paid bookings |
| P1B.2 Scheduling | Published booking horizon, recurring academy allocations, exceptions, closures, staff leave/substitutions and conflict review | Online, reception and academy use the same allocation rules; substituted coaches pass availability checks |
| P1B.3 Booking vertical slice | Discover → quote → hold → pay → confirm → receipt on mobile and web | Simultaneous buyers cannot obtain the same court interval |
| P1B.4 Booking recovery | Multi-slot orders, cancellation/refund, rescheduling, late/duplicate payment handling | Preserve unaffected lines and original booking during failed reschedule |
| P1B.5 Venue operations | Walk-ins, check-in, waitlist, finance exceptions, receipts and scoped reports | Reception cannot bypass inventory; cash is identified as staff-recorded |
| P1B.6 Calendar | Personal/staff schedules, batch dates, events, birthday consent, festivals and approved closures | Visibility tests; no implicit reservation from an informational event |
| P1C.1 Academy admission | Enquiry/trial, guardian/adult registration, enrolment, batch placement and basic membership | Enrolment reserves an eligible seat without duplicating physical court allocation |
| P1C.2 Student lifecycle | Attendance, absence follow-up, inactivity review, breaks, return, transfer, progression and completion | All agreed lifecycle scenarios pass, including corrections |
| P1C.3 Academy finance | Fee plans, invoice generation, instalments if selected, receipts, renewal reminders and approved adjustments | Correct plan arithmetic and reconciliation; no duplicate invoices |
| P1C.4 Coaching/credentials | Private text/image feedback with basic image annotations, correction/practice assignments, assessment evidence, student/teacher IDs and certificates with verification | Upload privacy, draft/published versions, guardian audience, expiry/revocation and minimal public verification; advanced video tagging remains later |
| P1C.5 Community | Host/co-host, proposed vs confirmed court, join/accept/leave, discreet chat, block/report and moderation | Removed users cannot read/send via old sessions; contacts stay private |
| P1C.6 Operations | Customer support cases, notifications, basic enquiries, eligible venue reviews, reporting and exports | Operators can resolve booking/payment problems without unrestricted access |
| P1D Pilot | Real-device checks, security review, load tests, restore exercise, staff training and controlled launch | Release gate in section 11 satisfied |

Implement narrow journeys end to end. The first working slice should onboard a venue, protect an academy court interval, book a different available interval, verify a sandbox payment, issue a ticket and expose the same result to venue staff. This proves the shared foundation before adding a large catalogue of disconnected screens.

## 7. Required workflow behaviour

### Booking and money

1. Calculate a server-side quote for the requested venue, dates and slots; retain all price, discount, fee and policy components.
2. Revalidate the whole selection and create bounded holds. For the proposed initial one-venue checkout, fail the requested set clearly if any line cannot be secured; never silently charge for dropped items.
3. Create a payment attempt linked to that order. Confirm only after verified provider evidence matches the amount, currency and reference.
4. Reopening the app retrieves the existing outcome. Pending payment is reconciled; it is not an invitation to pay again immediately.
5. A late success after lost inventory goes to an explicit recovery/refund process. Never take the court from another confirmed customer.
6. Cancellation calculates line-level refundable amounts from the accepted venue-policy version. Customer cancellations follow the agreed Playo-style model; exact cutoffs, deductions and NET Z fee amounts still need configuration.
7. Rescheduling retains the original allocation while securing the replacement and any payment difference. A successful customer reschedule disables ordinary self-service cancellation as previously selected. Failed attempts do not consume that right.
8. Reconcile customer refunds and partner settlements separately. An operator must own each unresolved payment/refund exception.

### Academy and calendar

- Admission links an adult or verified guardian, a programme, fee plan and batch seat. A student may have multiple enrolments; attendance concerns belong to the relevant enrolment.
- Three consecutive finalised missed classes create one follow-up case. Approved leave/cancellations do not count; unmarked attendance is unresolved and cannot be skipped to prove a streak. Corrections recalculate the concern while retaining history.
- After 30 days without attendance and at least three expected classes after exclusions, flag inactivity for review. Do not automatically suspend the account, erase history or cancel fees.
- An approved break in an owned branch freezes eligible unused training and releases the batch seat. The entitlement formula, permitted duration and future-invoice treatment remain open. Return needs fresh capacity and timetable checks; restore credit once.
- Coach recommendation precedes academy approval. Approval checks evidence, effective date, target capacity, timetable, applicable guardian/student acceptance and fee effect. Future moves are scheduled; they do not rewrite earlier attendance or create a graduation certificate automatically.
- Distinguish level progression, programme completion, alumni status, branch transfer and account closure. Completion retains authorised history and awards the correct credential only after completion requirements are met.
- Publish recurring class occurrences only over a controlled horizon. Resolve protected classes before selling public court time for that horizon. Review affected reservations when changing a series or closing a branch.
- Teachers/admins create only permitted events. Birthdays require staff-only adult/guardian consent, expose day/month only, and disappear from future reminders on withdrawal. Festivals are informational unless a closure is separately approved.

### Private community and credentials

The first host pays the court bill; paid participation is a later work package. Proposed games must say when no court is booked. Host acceptance grants the appropriate game membership, not access to private account details. Co-host rights must be explicit.

Use account identifiers rather than phone/email as chat identity. Do not expose contacts in participant APIs, exports, push previews or shared links. Include message reporting, blocking, moderation and a guardian-aware child communication model. Discreet contact handling is not a promise of anonymity from authorised platform operations; end-to-end encryption has not been selected.

Use unguessable verification tokens for student/teacher cards and certificates. A QR code opens the issuer-controlled current status, with limited holder information and no contacts, full DOB, fees or coaching notes. Reissue/expiry/revocation must be supported. Verification must not become a searchable student directory.

### Monthly plans and session packages — confirmed for P1

Build one fee-plan catalogue with two explicit plan types. Snapshot the selected plan version on enrolment so later price or policy edits cannot change an existing agreement silently. An invoice represents money owed; a training entitlement represents service available. Keep those records separate.

| Plan type | Required configuration | Attendance/break behaviour to specify |
|---|---|---|
| Monthly plan | Billing anchor and period, programme/batch eligibility, price, included service, renewal, joining proration and allowed adjustments | Define missed/make-up classes, partial-month changes and how approved unused training is measured and preserved; do not divide the fee by an invented number of classes |
| Session package | Purchased session quantity, eligible programme/branches, validity/expiry, price and consumption policy | Consume at most once for an eligible finalised session under the agreed absence policy; freeze eligible unused units and define whether expiry extends |

Use a training ledger for grants, reservations where required, consumption, correction, freeze, release/restore, expiry and authorised adjustments. Entries reference the enrolment and source transaction/session. Repeated attendance finalisation, payment callbacks or break/return jobs must not deduct or restore training twice. Package cancellation or payment refund has its own financial adjustment; a credit change is not proof of money returned.

The user has approved both plan types, not their unresolved arithmetic. Before implementing billing, settle: monthly included service and proration, package size/validity, absence consumption, make-up entitlement, maximum break duration, expiry extension and future-invoice treatment. No sample six-session balance from the preview is carried into real student accounts.

Monthly invoicing is separate from automatic recurring payment collection. Choosing a monthly plan does not authorise a bank/card mandate. Any automatic-charge capability needs its own product decision and payer acceptance flow.

## 8. Later releases retained in the backlog

| Package | Build order | Required gate |
|---|---|---|
| P1E Community expansion | Confirmed-court paid games → seat holds/payments → participation refunds/host finance → organised sessions → connections/groups/community ratings | Confirm host payout and withdrawal rules; review moderation and paid-seat recovery |
| P2 Competition | Category/rulebook setup → eligibility/registration → draws and court schedule → assigned umpiring → live scores → result approval/corrections → statistics/rankings | Referee-led rehearsal including disconnection, correction and appeal |
| P3 Commerce | Central retail catalogue/stock → pickup and home delivery → fulfilment/returns → branch rentals → booking recommendations → settlement reporting | Real stock/dispatch/handover/return rehearsal; prevent overselling and overlapping rentals |
| P4 Services/growth | Consultations, professional plans, advanced memberships/rewards, corporate/franchise/partner enquiry and contract workflows | Service ownership, terms, privacy and financial rules ready |
| P5 Advanced integrations | Verified historical import, advanced video tagging, supported external inventory/calendar/health integrations | Proven data quality, supported integration access and recovery behaviour |

P1E versus P2 staffing order is not yet committed; expanded community must not silently postpone tournaments. Basic first-release enquiries, memberships, reports and reminders are not deferred to P4.

Corporate scope is split deliberately: enquiry capture in P1; tournament-based corporate event registration, teams and competition operations in P2; broader corporate relationship, package and growth tools in P4. The one-seller/one-fulfilment-branch retail order model remains a proposed launch simplification requiring a decision.

Tournament categories must have a configurable age rule and cutoff date, discipline, permitted entry criteria and published rulebook version. Labels such as U17/U19 or organiser-created categories are not sufficient eligibility logic. Verify DOB privately; never publish it. Freeze the applicable rule version for entries and results. Choose official federation rules only after verifying the specific event requirements.

Scoring uses ordered, uniquely identified events with one current scoring authority per match. Offline devices retain a local queue; spectators see the last synchronised score and its freshness. Reconnection cannot double-count rallies; official takeover/correction is controlled. Submitted scores are distinct from approved results. Recompute affected statistics and rankings after an authorised correction, retaining provenance and any downstream draw impact.

Confirmed ranking choices remain: finishing-position points, all eligible approved results in the current calendar year, equal event weighting, and individual doubles rankings with pair history. Numerical points, ties, withdrawals/walkovers, minimum fields and appeals remain to be settled before activation. Begin with new verified records; import history later.

Only the Super-Admin-appointed E-commerce Admin edits retail products and sale prices. Venue admins manage their own rental catalogue/rates/condition/quantities. Recommend rentals only at the booked venue, available for the whole interval including buffers and requested size/quantity. Hide unavailable recommendations; if a selected item becomes unavailable, explain and requote before payment. Consumables and reusable rental assets need distinct treatment. Retail shipping orders must not be silently cancelled when a court booking changes.

## 9. Initial engineering backlog

The first implementation packet should contain these tasks before a broad build starts:

| ID | Task | Acceptance example |
|---|---|---|
| FND-01 | Establish repository, builds, environments and versioned migrations | Clean checkout builds; staging cannot access production secrets |
| FND-02 | Define organisation/branch/resource ownership and role contracts | Branch A cannot read, change, export or subscribe to Branch B without a grant |
| FND-03 | Select account/guardian/recovery and admin authentication approach | Recovery and revoked invitations cannot grant stale staff/guardian access |
| FND-04 | Implement audit and retry-safe operations | Repeating the same request produces one committed action |
| SCH-01 | Create authoritative court allocations and expiry handling | Competing overlapping requests yield one winner; stale expiry cannot remove that winner |
| SCH-02 | Model recurring academy sessions and booking horizon | Protected occurrence blocks public booking; informational event does not |
| FIN-01 | Validate provider account and payment/settlement contract | Test linked funds flow or explicitly block the unsupported paid scenario |
| FIN-02 | Build payment-state and reconciliation integration | Duplicate, late and out-of-order events preserve one correct financial outcome |
| BKG-01 | Build a complete one-slot booking slice | Mobile/web and staff retrieve the same confirmed ticket after app restart |
| QA-01 | Maintain reusable cross-tenant, payment and scheduling fixtures | Tests fail when a deliberate permission/overlap/duplicate defect is introduced |

FND-02, SCH-01 and FIN-02 are high-risk foundations. Begin academy contracts while these are built, but do not implement a separate academy reservation engine. Parallel work must respect module ownership and shared interface versions.

## 10. Team, estimates and operating cost

Required responsibilities: product owner, technical lead, backend engineering, mobile engineering, web engineering, QA, infrastructure/security, and academy/venue operational reviewers. People may cover more than one responsibility, but testing, permission review and financial reconciliation must have named owners. These are proposed responsibilities, not a claim that a hired team exists.

Estimate each task after recording scope, dependencies, uncertainty and acceptance work. Include integration, migration, real-device testing, staff training and release preparation. Produce optimistic/expected/conservative effort ranges and a capacity-based schedule; validate those estimates using the first completed end-to-end slice. Do not convert the preview's completion speed into a production deadline.

Separate one-time development from recurring costs: application/database hosting, backups and monitoring, media storage/traffic, notification delivery, maps, payment/settlement charges, app distribution accounts, support and later shipping/returns. Obtain current provider quotes for the selected pilot scale. No budget, team availability, service targets or delivery dates have been committed.

## 11. Verification and release gate

There is no honest guarantee of zero errors. The practical standard is traceable acceptance, failure testing, monitoring and recovery. No historical back-test is claimed: this product starts with new verified records. Current preview tests do not prove production readiness.

| Risk scenario | Required application-test result |
|---|---|
| Two phones and reception request one court interval | At most one accepted overlapping allocation |
| Payment succeeds after app closes or hold expires | Recover the existing outcome or reconcile/refund; no duplicate sale or court theft |
| Provider sends the same callback several times | One payment effect, one correct balance, no duplicate ticket/refund |
| Reschedule fails after replacement selection | Original booking survives; temporary holds and money differences reconcile |
| Partner changes policy after purchase | Existing ticket uses its accepted policy version |
| Staff guesses another branch ID or reuses revoked session | Denied through API, file access, live subscription and export |
| Third absence / intervening unmarked class / corrected attendance | Correct single concern, uncertainty preserved, recalculation with history |
| Two admins approve the last batch seat | At most one placement succeeds; unsuccessful approval changes no level/fee |
| Break/return job runs twice | Eligible credit and seat assignment change only once |
| Birthday consent withdrawn / game member removed | Future reminders/access revoked across affected delivery paths |
| Umpire reconnects with unsent scores | Ordered deduplicated events and a clear official correction path |
| Last sale item or rental pool contested | No oversell; rental interval, buffers, size and condition respected |
| Worker, provider or database operation fails | Visible recoverable state and an operator-owned exception |

Use calculation tests, database/API integration tests, provider sandbox tests and end-to-end journeys. Test normal and adverse paths on real Android/iOS devices and responsive web, including accessibility, large text, weak connectivity, background/resume and notification links. Offline booking cannot promise confirmed inventory; future offline scoring has its own controlled synchronisation design.

Before P1 release: no unresolved critical access/privacy, booking-integrity, money or data-loss defects; all core journeys accepted by academy and venue operators; backup restoration demonstrated; incident owners and runbooks assigned; reconciliations and alerts operational; deployment/rollback or safe forward-fix procedure rehearsed; app distribution requirements checked. Define measurable load, latency, uptime, recovery-time and recovery-point targets using pilot volume before procurement. A backup that has never been restored is insufficient release evidence.

Pilot rollout: configure the four confirmed owned branches and approximately 10 students, with branch distribution and existing balances checked before import. Recommended activation is one owned branch first, followed by the other three after the same operational checks pass. Test both plan types using synthetic enrolments if the real cohort does not contain both. Train staff, rehearse opening/closing and refunds, validate records and opening balances, then enable real transactions gradually. Public court demand is not inferred from the small student count; obtain court counts, opening hours and expected booking peaks separately. Partner launch waits for a specified cohort and payment/onboarding readiness; test partner isolation with synthetic independent organisations meanwhile. Later integrations cannot be assumed to synchronise external marketplaces without supported access and conflict handling.

## 12. Decisions and next planning packet

The [remaining discussions and gap audit](NET_Z_Open_Discussions_and_Gap_Audit.md) expands this register with D01–D20 and L01–L09, preserves settled requirements and records specific omissions/ambiguities identified during review.

Already confirmed requirements are not being reopened. The next answers are needed to finalise dependent calculations and estimates:

| Decision | Needed before |
|---|---|
| Both monthly and session packages are confirmed; settle entitlement/expiry, proration, absence consumption and future-invoice rules | Academy billing and break ledger implementation |
| Four owned branches and about 10 students supplied; confirm distribution, courts, booking peaks and any partner pilot cohort | Staffing estimate, load targets and rollout plan |
| Sign-in/recovery, guardian verification and staff MFA | Account implementation |
| Who supplies each service and receives customer funds; provider onboarding; commission and refund powers | Paid partner launch and settlement implementation |
| Per-venue deadlines, deductions, reschedule limits and hold expiry | Paid checkout enablement |
| Retention, junior public identification, support access and chat lifecycle | Live private-data handling and public competition/credentials |
| Ranking numbers, event eligibility and competition exception rules | Ranked event launch |
| Shipping/return terms, rental buffers/deposits/condition rules | Commerce/rental launch |

Immediate next specification: P1A/P1B data relationships, a detailed action-level permission matrix, booking/payment state transitions, and acceptance cases using an owned academy and a synthetic independent partner. Develop the confirmed monthly/package fee and entitlement contracts alongside it, leaving unapproved calculations explicit. Existing design references can be reused during implementation; no additional mockup work is scheduled.

## 13. Playo-reference clarification — 16 September 2026

The user answered the billing-cycle/missed-session discussion with “do it as it is in Playo.” Apply the documented customisable-plan approach to NET Z rather than treating either previously offered numeric/business default as selected. The user does not need to answer the same two platform-wide choice questions again. Actual plan values become required academy setup data, not inferred competitor constants.

Evidence checked on 16 September:

- Playo's [trainer/academy portal](https://playo.co/trainer/portal-enquiry?openExternal=true) describes flexible monthly, quarterly and half-yearly plans and editable rates/plans.
- Its [business listing page](https://playo.co/list-business) describes customised membership/prepaid packages and operator-set pricing/cancellation/rescheduling policies.
- The [coaching payment FAQ](https://playo.freshdesk.com/support/solutions/articles/1070000107723-where-do-i-find-payment-options-to-pay-for-coaching-), last modified 6 February 2025, says coaching enquiries are supported and trainers handle payments directly. This is public documentation, not a newly tested logged-in app journey. It does not verify a universal academy billing anchor, package absence rule, break formula or complete academic ledger.

NET Z implementation decision, inferred from that configurable approach and the user's existing requirements:

1. Preserve both monthly plans and session packages. Do not replace NET Z integrated academy fees with enquiry-only coaching or remove confirmed academic features.
2. Authorised academy management configures each plan's billing basis, price, included training, package quantity/validity, missed-session treatment, cancellation notice if applicable, make-ups, break treatment and renewal. Those exact fields are NET Z's implementation, not a verified reproduction of Playo's private dashboard.
3. For the four owned branches, an Academy Group Admin can publish shared plan templates within its scope; branch admins use permitted plans and approved overrides. Independent partners configure their own permitted plans under platform controls and their agreements. Retail E-commerce Admin permissions do not apply to academy fee-plan editing.
4. A plan cannot accept enrolments until its applicable policy fields are complete, reviewed by an authorised academy administrator and visible to the student/payer. Never invent an unstated deduction or infer attendance from payment status.
5. Snapshot the accepted plan version. Policy changes apply prospectively; an authorised adjustment to an existing agreement retains reason and history. Versioned rules determine invoice/entitlement calculations and corrections.
6. Preserve the confirmed NET Z rules: staff-only birthday consent, three eligible missed-class follow-up, 30-day/three-class inactivity review, approved break freeze with seat release, and coach recommendation/admin approval. A court-booking no-show rule is not automatically an academy package deduction rule.

D02/D03 are therefore resolved at the product-model level as configurable per-plan policies; branch setup values remain outstanding before enrolment goes live. D04 and other NET Z-specific policy details remain tracked, not falsely closed by this reference. No production code or test status changes result from this planning update.

## 14. Academy privacy and break research — 16 September 2026

The companion `NET_Z_Academy_Privacy_and_Break_Policy_Research.md` compares official academy policies and records proposed controls and unexecuted acceptance scenarios. In the detailed academy specification, separate ordinary absence, make-up, approved financial freeze, withdrawal and provider cancellation. Specify future-dated seat release, monthly-credit/package-expiry calculations, return without capacity, minimum evidence access and consent withdrawal. Existing confirmed decisions remain unchanged; comparator numbers are not approved NET Z defaults. Continue tracking unsettled policies under D04/D07/D15/D16 rather than treating research as implementation or testing.

## 15. Terms acceptance and project memory — 16 September 2026

`NET_Z_Terms_and_Consent_Development_Plan.md` specifies proposed registration, booking, academy and later-module acceptance points; separate optional consent; guardian authority; immutable policy versions; transaction-bound acceptance; publication permissions; and unexecuted acceptance tests. It is not final legal text and adopts no new commercial values. Include these requirements in account, checkout and enrolment implementation. Settle legal identity, supplier responsibilities, final text and effective dates before customer publication.

At the user's request, `brain.md` is the compact working memory and file index. Read it first and inspect only relevant detailed sections. Keep memory and affected specifications consistent after material changes; avoid rereading all source files each turn. `AGENTS.md` records this workspace workflow.

## 16. Completeness and security assurance review — 16 September 2026

Requested assurance: minimise errors, vulnerabilities and private-data leaks and confirm competition coverage. This is a planning review of relevant source sections, not a new full slide audit, penetration test or certification. Controls below are development requirements/recommendations and need implementation evidence. No team can prove the absence of all bugs or guarantee that a breach is impossible.

### 16.1 Competition coverage retained for P2

Master plan section 7 and execution section 8 already cover the following. P2 remains after the booking/academy foundation; this review does not silently move it into P1.

| Area | Required scope and critical checks |
|---|---|
| Tournament operations | Academy/venue/open/team events; singles/doubles/mixed; rule-based age categories and private eligibility checks; entry limits/waitlists, partner confirmation, payments/withdrawals; seeds, knockout/round-robin/group progression and published draw versions. |
| Fixtures | Shared court reservations; player, coach/official and cross-category conflicts; rest periods, delays and call times. Overruns require authorised resolution of downstream bookings. |
| Umpiring | Restricted assigned-match workspace; one scoring authority; service/ends, pause/undo, game completion, incident notes and result submission under a versioned rulebook. Controlled device takeover revokes old authority. |
| Live scores | Spectator score, games, fixtures/brackets and timestamps. Reconnection deduplicates ordered score events; offline/stale states are visible; unsupported or conflicting uploads require review. |
| Official records | Distinguish live provisional score, submitted result and approved result; preserve scorer/referee, event, opponent/pair, outcome, rule version and correction provenance. Post-final corrections consider bracket impact. |
| Rankings | Confirmed finishing-position points, all eligible approved calendar-year results, equal event weighting, individual doubles ranks plus pair history. Publish as NET Z rankings. Numeric points/ties/outcome exceptions remain open. |
| Player statistics | Verified match history, wins/losses, games/points, win rate, streaks and head-to-head. Define denominators and treatment of walkovers/retirements/abandoned matches; distinguish played matches from administrative wins. |
| Privacy | Public sporting fields are separate from phone/email/DOB, age evidence, fee records, attendance, medical details and private coach feedback. Junior public names/photos need a settled guardian/publication policy. |

Additional explicit data-quality requirements: stable player IDs; a reviewed duplicate-account/record merge process with before/after history; no arbitrary user edits to official results; ranking rebuilds reproducible from approved result versions; one coherent published ranking version during recomputation; cached public pages and share links must respect visibility changes. An authorised result correction must update statistics, standings, rankings and affected notifications without duplicate points. Historical import remains later, with provenance and duplicate checks.

P2 rehearsal must include: both doubles partners' eligibility; multiple category conflicts; scorer disconnect/takeover; duplicate point uploads; wrong winner corrected after advancement; tie/walkover/retirement; a year boundary; and a junior whose public visibility changes. The referee/operator accepts these workflows before ranked events go live. Define actual event formats, cutoffs, scoring rule version, numeric ranking points, ties, rest rules, appeals and outcome treatment under L03–L05 before activation; no current federation rule is newly asserted by this review.

### 16.2 Named ownership and evidence

Assign actual people before implementation milestones. One person may cover roles, but sensitive changes need an independent reviewer; the author should not be the sole approver. Do not imply these staff are already hired.

| Protection | Owner responsibility | Required evidence |
|---|---|---|
| Threat review | Technical lead + security reviewer map valuable data, trust boundaries and misuse cases, including rogue staff, unrelated partners, stolen devices and forged payments. | Reviewed data-flow/threat register with mitigations and outstanding risks. |
| Account safety | Backend/mobile engineers implement appropriate authentication, staff MFA, secure recovery, revocable sessions, login/OTP throttling and extra verification for sensitive changes. | Recovery/takeover tests; removed staff and stolen sessions cannot keep access; financial/admin authority cannot be self-granted. Exact identity provider/method remains D14. |
| Branch and role isolation | Backend enforces organisation, branch, role and assigned-resource access on every request, export, file and live subscription; deny by default. | Automated negative tests using unrelated organisations and guessed IDs, plus role-revocation tests. Hiding an interface button is not protection. |
| Private data and media | Engineering + privacy owner minimise fields, encrypt transport/storage/backups, protect keys and issue limited private-file access. Check photos/documents for type/size/malicious content; strip unnecessary location metadata where appropriate. | Public responses contain no private fields; direct file/QR URLs do not expose private records; unauthorised uploads fail. Avoid private information in search indexes, URLs, logs, crash reports, analytics and notification previews. |
| Money and inventory | Backend + finance owner use database-enforced allocation rules, server-calculated prices, verified payment callbacks, replay protection, idempotent operations and reconciled ledgers. | Concurrent last-slot/last-seat tests, duplicate callbacks, expired holds, interrupted checkout/refund, partial failures and rental overlap tests. No raw card/CVV storage; use provider-supported payment handling. |
| Mobile/web boundary | Platform engineers secure device token storage and offline scoring data; validate deep links and redirects; secure browser sessions against request forgery/script injection; recheck live subscription permissions. | Real Android/iOS/browser tests including logout, device loss, background/resume, expired media links, stale permissions and lost connectivity. Do not claim end-to-end chat encryption unless implemented and assessed. |
| Secure delivery | Technical lead + infrastructure owner protect branches, review code, scan dependencies/secrets/code/configuration, keep an inventory of dependencies and separate dev/test/production. | Recorded build checks, reviewed changes, controlled production access, no production secrets in source/mobile bundles and no copied private production dataset in routine testing. Track vulnerability patches and retest fixes. |
| Independent assessment | Security specialist reviews web/API/mobile and actual configuration, with emphasis on business logic and partner isolation. | Penetration-test findings, fixes and independent retest; automated scanning alone is insufficient. Use an appropriately scoped external review before public launch. |
| Recovery | Infrastructure owner runs protected, encrypted backups with separate access, restore rehearsal, monitored jobs and tested deployment recovery. | Demonstrated restore/reconciliation and measured recovery against agreed targets; backup presence alone does not pass. Migration/release checks protect existing records. |
| Operations and incident handling | Named support/security/finance owners receive alerts, triage incidents, contain access, preserve evidence and coordinate recovery and required communications. | Rehearsed response/runbooks, escalation contacts, service/provider outage handling and capability to pause affected new transactions while preserving receipts/support. Establish response hours and severity-based targets before launch. |

Use [OWASP ASVS](https://owasp.org/projects/asvs) as the web/API verification baseline, [OWASP MASVS](https://mas.owasp.org/MASVS/) for mobile controls, and [NIST SSDF](https://www.nist.gov/publications/secure-software-development-framework-ssdf-version-11-recommendations-mitigating-risk) to structure secure development responsibilities. Select applicable controls and versions and record evidence/justified exclusions. Mentioning a standard is not compliance or certification.

### 16.3 Release gates and continuing work

1. Maintain a requirements-to-test register: requirement, owner, acceptance criteria, release, implementation reference, test evidence and open defects. Distinguish planned, implemented, tested and operator-accepted states.
2. Proposed strengthened gate: no unresolved critical/high security vulnerabilities or release-blocking privacy, payment, inventory or data-loss defects. Other defects need explicit impact, owner and follow-up; do not relabel a blocking defect to meet a deadline.
3. Test complete customer/operator journeys and failure paths, calculations, migrations, concurrency, real devices, accessibility, weak networks and realistic load. Pilot size alone does not estimate public booking or tournament spectator traffic.
4. Set measurable capacity/latency, payment reconciliation, alert-response, recovery-time and recovery-point targets under D20; run tests against them. Values are not yet approved and must not be invented as guaranteed service levels.
5. Demonstrate backup restore, deploy recovery, financial reconciliation, access revocation and incident response before real transactions. Record operator acceptance and security retest evidence.
6. Activate one owned branch first as already recommended, then expand to the remaining owned branches after checks. Keep later modules controlled until their own gates pass. A feature flag is not a substitute for server permissions.
7. After launch, monitor failures and suspicious access, triage customer reports, patch dependencies, review privileged access and restore tests, and reassess security after material feature or integration changes. Protect monitoring and support tools from becoming a second source of leaked data.

Remaining work is not only features: actual policy values, action-level privileges, guardian/publication rules, supplier/payment arrangements, retention/deletion, team/budget, operational ownership and measurable service targets still need decisions. The existing D01–D20 and L01–L09 register remains active; this review provides execution controls, not evidence that those issues are closed.

## 17. Detailed access specification — 16 September 2026

`NET_Z_Roles_and_Permissions_Matrix.md` expands the existing role model into appointment, academy/calendar, booking/commerce/community, tournament and sensitive-action permissions. It preserves confirmed role boundaries and labels new approval/support/export defaults as proposals. Implement permissions per action, resource scope, relationship and workflow state across all delivery paths; map the included negative cases to automated tests. D13–D16 remain open for financial caps, exceptional access and identity/privacy decisions. No roles were assigned and no access-control test was executed by creating this specification.

## 18. Booking and payment lifecycle — 16 September 2026

`NET_Z_Booking_and_Payment_Lifecycle.md` defines separate allocation, booking, payment, refund, reschedule and settlement states; customer-visible recovery; concurrency and callback handling; preserved original bookings during reschedule; line-level refund obligations; reception/closure operations and later rental integration. Includes 16 unexecuted acceptance scenarios and proposed operator queues. Late capture after lost hold defaults provisionally to refund/void without automatic reacquisition; customer alternatives require acceptance. D10–D12 configuration and provider readiness remain outstanding; no hold timer, fee amount, refund deadline or production test result is invented.

## 19. Academy lifecycle — 16 September 2026

`NET_Z_Academy_Enrolment_and_Training_Lifecycle.md` defines admission, dated seat assignments, monthly/package plans, invoices versus service entitlements, attendance, absence/inactivity cases, approved breaks/return, progression, transfer, graduation and withdrawal. It includes four illustrative calculations and 15 unexecuted acceptance scenarios. Examples are not approved prices or formulas; D02–D09 plan settings remain required before live enrolment. Prevent duplicate grants/consumption/credit and separate every enrolment's obligations from platform account status. This is a planning deliverable, not implemented functionality.

## 20. Competition lifecycle — 16 September 2026

`NET_Z_Tournament_Scoring_and_Player_Records_Lifecycle.md` details P2 event/category setup, eligibility and doubles entries, draws/shared-inventory fixtures, restricted umpiring, offline authority, spectator updates, result approval/corrections, finishing-position awards, annual rankings and private/public player records. Includes 16 unexecuted tests and a referee rehearsal. Confirmed ranking choices remain unchanged; numeric points, scoring/eligibility versions, ties, event-date season basis and exceptions remain L03–L05. No federation format is newly asserted. Proposed controls prevent provisional scores awarding final points, duplicate awards and unreviewed downstream bracket changes.

## 21. Retail and venue rentals — 16 September 2026

`NET_Z_Commerce_and_Venue_Rentals_Lifecycle.md` details P3 retail collection/delivery, scoped catalogue authority, sellable stock, fulfilment/returns, venue/time-specific rentals, condition and deposit handling, booking changes, operational cases and privacy. Includes 16 unexecuted tests. L06/L07 provider, seller/fulfilment, returns and rental values remain open; single-seller/branch checkout remains explicitly proposed. Product stock and rental capacity are separate; late/damaged returns must flag future commitments. No implementation or real payment/stock changes have occurred.

## 22. Hosted games, chat and calendar coordination — 16 September 2026

`NET_Z_Community_Chat_and_Calendar_Lifecycle.md` details P1 host-paid games, explicit unbooked status, joining/capacity, scoped hosts/co-hosts, membership-based chat, guardian/moderation controls, calendar source records and notifications. Includes 16 unexecuted tests. Chat history defaults, minor participation, moderation and delivery policies remain proposals under D14/D15/D17. Later paid participation stays P1E/L01. No promise of perfect contact filtering, end-to-end encryption, recall of delivered content or guaranteed push delivery is made. Next consolidate the drafted module specifications into implementation dependencies and release evidence instead of duplicating scope.

## 23. Consolidated implementation tracker — 16 September 2026

`NET_Z_Implementation_Backlog_and_Evidence_Tracker.md` is the execution index for package IDs, dependencies, owner responsibilities, decision gates, milestones and EV-01–EV-10 evidence. It preserves the original FND/SCH/FIN/BKG-01/QA-01 IDs, first complete booking milestone and P1E/P2 sequencing uncertainty. All engineering/evidence status remains planned/not executed. Use this tracker for progress instead of creating more duplicate module plans; detailed lifecycle documents remain acceptance sources. User authorised random fixture data: four fictional Bengaluru demo branches, 12 courts and 10 students combined as a synthetic scenario; see tracker §4. Real pilot identities/counts still need verification. Budget/team/provider readiness and live-policy values remain open.

## 24. Foundation data and operations — 16 September 2026

`NET_Z_Foundation_Data_and_Operation_Contracts.md` specifies the first milestone's logical records/relationships, authorisation/version/retry envelope, indicative operations, inventory/payment transaction boundaries and synthetic walkthrough. It is a proposed implementation contract, not database migrations, a callable API, provider integration or test evidence. FND/SCH/FIN/BKG-01 remain planned. Use it for technical review and subsequent machine-readable schema/API definitions; user-facing prices/holds/provider choices remain configurable pending their decision gates.

## 25. Draft SQL/API and first implementation packet — 16 September 2026

`specs/m1/README.md` indexes draft schema DDL, eight-operation OpenAPI 3.1.1, `FIRST_WORK_PACKAGE.md` and `validation-report.json`. SQL parsing and OpenAPI/reference/schema-sample validation passed; no database, service, provider or security runtime test was executed. The draft limits M1 to adult one-slot booking and a prepared academy occurrence; complete P1 guardian/multi-slot/recurrence scope remains. Authentication/delegation enforcement, runtime grants/RLS decisions, immutable history, lifecycle handlers, provider bootstrap/webhook, complete finance and production migrations are not implemented. Treat as technical-review artifacts, not ready-to-deploy code. Runtime implementation follows the work package after resolving applicable foundation choices.

## 26. Owner guide: tools and AI-assisted delivery — 17 September 2026

Status: researched recommendation in response to the nontechnical owner's tooling/Antigravity question. No subscriptions, software installation, infrastructure provisioning, skills installation or application implementation occurred in this step. Existing scope, acceptance cases and first work package remain authoritative. This is not a replacement scope plan or a design prompt.

### What each tool does

Figma Design produces editable layouts, components and visual specifications; it does not implement court availability, payments, permissions or a store-ready native app. Flutter is a Dart framework for building applications. Antigravity is an agent development environment that can work on source code and supporting tools. These occupy different layers and can be used together.

Retain §3's proposed React Native + Expo mobile approach, Next.js web, TypeScript backend and PostgreSQL. This is a recommendation rather than an owner-confirmed procurement decision. Flutter is a credible alternative, particularly with an experienced Flutter maintainer; do not build both mobile stacks. Shared TypeScript reduces language switching and allows API types/validation/client logic to be shared with web, but does not make native and browser UI components identical or remove platform-specific work. Either framework can implement the approved reference; neither creates premium design automatically.

17 September owner clarification: Flutter would replace React Native for the mobile app, while the proposed Next.js customer/admin web and common backend/database remain. This introduces Dart alongside TypeScript. Flutter web is viable for app-centric experiences, but its own web FAQ distinguishes these from text-rich, search-oriented websites; do not assume it is the best public venue/academy site merely to claim one codebase. Day-to-day branch management depends on the admin UX and permissions, not on Flutter versus React Native. Whole-platform maintenance preference remains shared TypeScript, conditional on competent implementation/review rather than a universal claim that one framework is easier.

Owner wants enjoyable polished motion comparable in quality to large consumer apps; no claim about those apps' actual technology is made. Both frameworks support sophisticated animation. Specify a brief non-blocking first-opening logo reveal; responsive pressed states; smooth sheets, transitions and slot selection; honest loading placeholders; and booking-success feedback only after server confirmation. Preserve reduced motion, measured performance on mid-range devices and no forced wait for decoration. Flutter's animation system or Expo-compatible Reanimated can implement the UI motion; specialised vector animation assets are optional. Sources: [Flutter animation](https://docs.flutter.dev/ui/animations/overview), [Flutter web FAQ](https://docs.flutter.dev/platform-integration/web/faq), [Expo animation](https://docs.expo.dev/develop/user-interface/animation/).

| Deliverable | Proposed tool | Purpose / boundary |
|---|---|---|
| Design system and approved screen layouts | Figma Design | Apply latest Home reference, reusable components, typography, assets, states and responsive layouts |
| Android and iOS customer app | React Native + Expo | Shared mobile code, with platform-specific device testing and integrations |
| Public site and customer browser app | Next.js | Public venue/academy pages plus signed-in bookings, academy and account journeys |
| Staff/admin browser portal | Next.js, separate admin app in same repository | One role-aware portal; branch/group/Super Admin/commerce views share components, not unrestricted data access |
| Business service | TypeScript, proposed NestJS | Authoritative permissions, quotes, holds, fees, payments, attendance and audit actions; one modular service plus background jobs initially |
| Records, login, private media | PostgreSQL; Supabase managed database/Auth/Storage is a candidate | Login provider authenticates identity; NET Z still checks roles and branch/resource scope. Keep service credentials on the server |
| Source control and change review | Private GitHub repository | Owner-controlled history, review branches, protected merges and automated checks |
| AI development | Antigravity | Bounded development/review tasks tied to existing specifications; actual integrations/tools depend on installed version and permissions |
| Browser and device checks | Playwright; Maestro as mobile candidate | Automated journeys plus real Android/iPhone checks; backend/database race tests separately required |
| Mobile builds and distribution | Expo EAS candidate | Android/iOS build and submission pipeline; account/signing setup and store approval remain required |

Hosting for Next.js and the API/workers, database region, recovery options, crash/error monitoring, payment gateway, maps and transactional email/SMS must be selected against budget, region, SDK compatibility and support needs. Do not buy several overlapping providers or silently default to free-tier production reliability. Optional animation tooling should follow approved motion requirements; simple transitions do not require another subscription.

### One platform, several entry points

23 September controlling update: all administrator roles are web-only, including Super Admin, Super Academy Admin (Academy Group Admin), branch academy/venue admins, commerce and other administrative work. Mobile remains ordinary NET Z plus granted student/parent, coach/teacher and umpire contexts. Native access for an admin account is personal unless it also holds a separate permitted teaching/umpiring/enrolment relationship. Update identity/context contracts and clients before extending M1 navigation. Public academy/coach discovery with academy ratings is P1 scope; screen map AD-01–AD-05 defines this separately from private My Academy. Review submission rules are proposed, not settled. Later nutrition/consultation/commerce release boundaries are unchanged. Historical mobile-admin suggestions elsewhere are superseded by Roles and Permissions §1A.

Public website and customer web app can share a Next.js application. The admin website and admin web app are the same responsive management product, not a different paid build for each role. Use one native customer app initially; authorised staff can receive scoped mobile workspaces where required. An umpire interface later uses the same identity/results service with match assignment and scoring-only access; a separate store app is optional, not a prerequisite.

All entry points call the same authoritative backend and database. A mobile booking, reception booking, academy class and tournament reservation must compete for the same court inventory. Navigation visibility is never the security boundary. Server checks, scoped database access, private object access, audit and actual isolation tests enforce permissions.

### AI team responsibilities and skills

These are proposed responsibilities; they need not run simultaneously. Do not describe assigned personas as independent human specialists or audited security assurance.

| Responsibility | Required work and evidence |
|---|---|
| Product / technical lead | Break existing backlog into bounded tasks; resolve applicable open policies; accept API/database contracts; prevent conflicting changes |
| UI/UX / art direction | Reconstruct latest approved Home, prepare usable licensed assets, component states, desktop adaptations and screenshot comparisons |
| Mobile | Native screens, navigation, accessibility, gestures/motion, device integrations and platform checks |
| Web/admin | Customer browser journeys, responsive tables/calendars, role-specific operations and keyboard support |
| Backend/data/payments | Transactions, court conflicts, scope checks, verified payment events, reconciliation and auditable record changes |
| QA | Reproduce failures, run acceptance/race/device cases and report exact environment/results; distinguish simulator from provider sandbox |
| Security reviewer | Attempt cross-branch access, privilege escalation, private-field/media exposure and account abuse; review dependency/secrets findings |
| Release/operations | Test environments, builds, monitoring, backups/restore, rollout/rollback and operator/support runbooks |

Verified existing skill source: official Expo skills at https://github.com/expo/skills. Relevant starting skills include expo-overview, expo-project-structure, expo-router, expo-native-ui, expo-design-system, expo-animation and expo-data-fetching. Review source and compatible version before installation. Add distribution skills at the release stage. No installation has occurred.

Project-specific skill candidates (not existing installed packages): NET Z scope/decision discipline; reference-fidelity design review; booking concurrency and payment recovery; multi-branch access/privacy review; academy entitlement/attendance rules; evidence-based release checks. Each should point to current specifications and specify inputs, bounded steps and acceptance evidence. Avoid one enormous “expert at everything” skill and unreviewed third-party bundles.

Antigravity documentation describes SKILL.md packages and currently documents workspace skills under .agents/skills (with legacy .agent/skills support), plus rules under .agents/rules. Configure a project rule to read brain.md first and only relevant detail next. Verify paths in the installed Antigravity variant before setup; do not assume this environment's Figma connectors or other tools are automatically available there. Rules and skills guide behaviour but are not access controls.

### Practical build sequence and reviews

1. Establish owner-controlled source repository/accounts and separate development, staging and production environments. Resolve the first work package's authentication/runtime contracts; use synthetic records while building.
2. Create the approved Home design, reusable components and required photo/cutout assets. Compare at equal width with the user's reference; judge both visual fidelity and normal-size readability.
3. Build one complete vertical slice: show a public court slot, exclude an academy-reserved slot, create a hold, accept terms, use a payment-provider sandbox, confirm once, and show the same booking in the customer's app/browser and assigned venue admin view. Use the existing M1 packet as the starting contract. M1's adult one-slot subset does not remove full P1 requirements.
4. Finish P1: guardian workflows, supported booking/rescheduling/refunds, admissions/batches, monthly/packages, attendance, breaks, fees, feedback, calendar, necessary roles, community/chat, support and reconciliation.
5. Rehearse four owned branches with synthetic fixtures; load real branch/student data only after its verification and migration/privacy checks. Conduct real-device, operator, independent security and restore/recovery review before a controlled pilot.
6. Expand using the existing sequence: P2 tournaments/live scoring/rankings/records; P3 retail/rentals; P4 nutrition and expanded services. P1E paid community order remains open.

For each task: approved behaviour and scope -> small code change -> independent review pass -> executable checks -> visual/operator review -> merge. Keep agents on isolated branches/worktrees for concurrent code changes, agree shared API/data contracts first and designate one integrator. One repository does not mean several agents should simultaneously edit the same files. Update evidence tracker and brain only after actual results.

Definition of done includes proof that two users cannot buy the same slot, retries cannot duplicate money/entitlements, another branch cannot read private records, staff revocation takes effect, provider outcomes reconcile, and backups actually restore. A screenshot and an agent's “done” message are not sufficient. Existing release gates still apply; this guide does not assert any of these tests have run.

### Owner responsibilities and realistic cost planning

The owner decides business policies, approves designs on actual devices, owns accounts and billing, supplies verified operational data/assets and reviews each working demonstration. Use a password manager and provider permissions; never paste production secrets or student records into general agent conversations. Keep agent development access separate from live infrastructure and require controlled release review.

Accounts/resources to plan: domain and business email; private code repository; Antigravity and Figma as needed; chosen hosting/database/storage; Apple Developer and Google Play Console; Expo build service if chosen; payment-provider business onboarding; SMS/email/maps providers; monitoring/backups; Android and iPhone test devices. Local iOS builds/debugging need macOS/Xcode; Expo cloud builds can produce iOS binaries while development is on Windows, but do not replace iPhone testing or developer/store accounts. Flutter iOS also needs a macOS build environment locally or in hosted CI.

Separate spending into AI/design subscriptions, implementation/review labour and assets, operating services, transactional charges and support/maintenance. No numeric budget or timeline is quoted without scope, capacity and current provider quotations. Owner reports no fixed budget. Estimate and approve spending per milestone; this does not authorise unlimited expenditure or subscriptions.

Recommend an experienced technical reviewer at architecture/payment/access-control milestones and independent security review before real customer data/money. AI can perform substantial implementation and testing, but it cannot guarantee a bug-free or leak-free system or remove business accountability. Premium quality comes from approved assets, consistent design, measured behaviour and repeated review, not the framework name or number of agents.

### Research references

Official pages checked for this recommendation:
- [Figma Design](https://www.figma.com/design/)
- [Flutter overview](https://docs.flutter.dev/resources/architectural-overview) and [iOS build requirements](https://docs.flutter.dev/deployment/ios)
- [Expo EAS Build](https://docs.expo.dev/build/introduction/) and [official Expo skills](https://github.com/expo/skills)
- [Next.js](https://nextjs.org/docs) and [NestJS](https://docs.nestjs.com/)
- [Supabase PostgreSQL](https://supabase.com/docs/guides/database/overview) and [Auth](https://supabase.com/docs/guides/auth)
- [Antigravity skills](https://www.antigravity.google/docs/skills) and [rules](https://www.antigravity.google/docs/rules-workflows)
- [Playwright](https://playwright.dev/docs/intro) and [Maestro](https://docs.maestro.dev/)


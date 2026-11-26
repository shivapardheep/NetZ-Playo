# NET Z — master platform and implementation plan

**Current implementation update, 3 October 2026:** the owner now explicitly selects Flutter and requests the complete connected application, website and web administration. This supersedes historical design pauses and the mobile Expo recommendation below. The local connected edition is described in `NET_Z_Connected_Build_Status.md`; unfinished financial, academy, competition, guardian and deployment scope remains part of this master plan.

Revision 3 · 11 September 2026 · Formal product scope and operating-rule baseline

Development-planning update · 15 September 2026: design work is paused at the user's request. The [development execution plan](NET_Z_Development_Execution_Plan.md) is the current engineering handoff: architecture, implementation packages, data invariants, initial backlog, verification gates and open delivery decisions. It supersedes the earlier next-step recommendation to continue design work; confirmed product policies remain unchanged.

Academy policy update · 16 September 2026: the user requested Playo behaviour for billing-cycle and missed-package-session choices. Execution-plan §13 records the verified customisable-plan reference and NET Z's configurable per-plan implementation. Exact billing/deduction values are required academy setup, not invented universal Playo rules. Integrated NET Z academy payments, privacy and previously confirmed student lifecycle rules remain in scope.

Booking-policy addendum · 15 September 2026: user selected Playo-style booking cancellation and rescheduling. See operating review §10 for verified sources, adopted behaviour and unresolved venue values.

Product-scope addendum · 15 September 2026: the user subsequently requested Playo-style booking, venue and wider product features. The [Playo reference feature plan](NET_Z_Playo_Reference_Feature_Plan.md) records 34 publicly identified feature families, source evidence, NET Z adaptations and release assignments. It expands this baseline without claiming complete audited parity or implemented functionality.

Visual-direction addendum · 15 September 2026: the user supplied seven UI references and requested this appearance. The [UI design direction](NET_Z_UI_Design_Direction.md) adopts their white surfaces, blue/violet gradients, colourful cards, badminton imagery and rounded navigation, with responsive adaptations and corrections to sample data/behaviour. It supersedes the earlier navigation mock's visual styling, not the confirmed product rules.

## 1. Purpose, evidence, and decisions

NET Z will connect badminton court booking, academy operations, community games, competition, commerce, and business growth through Android, iOS, and a responsive website. The public experience is designed for mobile first. Confirmed channel update (23 September, following the user's 18 September clarification): all administrator roles operate through the responsive web admin portal, never as native-app workspaces. The native app offers personal NET Z plus explicitly authorised student/parent, coach/teacher and umpire contexts. One account can hold several scoped roles; mobile shows only its permitted non-admin contexts. Roles and Permissions §1A and the updated screen map govern this separation.

This revision rechecks all 28 slides of `GrowBtech_Badminton_Academy_Digital_Ecosystem_Proposal.pptx` against the user's original request, subsequent answers, and new calendar requirements. The proposal is source material, not an instruction to execute every slide literally. Its example statistics and business figures are illustrative, not production data. The slide coverage register below accounts for each slide.

This is the complete scope baseline for discussion. Later modules remain included even when scheduled after the first release. Policy values marked open must be settled before the affected feature is built or enabled; they are not decisions silently delegated to an engineer.

Revision 3 incorporates centrally controlled retail administration, strictly venue-scoped rental management, stock-aware recommendations, and student absence/inactivity/progression rules. The companion [operating rules and scenario review](NET_Z_Operating_Rules_and_Scenario_Review.md) develops these requirements into example-based acceptance scenarios. Formal specification status does not mean the application has been implemented or passed software tests.

### Confirmed by the user

- Brand: **NET Z**, using the supplied blue/violet/purple icon.
- Android, iOS, and web; mobile is the primary design target.
- Initial operation across multiple Indian cities, serving owned branches and selected partners.
- Booking and academy management first; commerce follows.
- The first academy release supports both monthly fee plans and session packages. Plan prices, included service, proration, expiry and break calculations remain to be defined.
- The user supplied four owned branches and approximately 10 students for the first pilot. Treat 10 as a provisional total across branches for estimation; branch distribution and a partner-venue pilot count are not yet supplied.
- Ordinary users can host games; venue operators have a separate venue-listing application.
- Partner court bookings generate an agreed commission.
- Booking cancellation and rescheduling follow the Playo-style venue-specific model selected by the user. Each venue publishes its deadlines, cancellation deductions and reschedule allowance; customers see terms before payment and on the booking. Ordinary customer cancellation retains any disclosed convenience fee, refunds go to the original payment source, and successful customer rescheduling removes subsequent self-service cancellation. Exact venue values and any NET Z convenience-fee amount remain unset. Platform oversight and exception permissions remain scoped.
- In the first release, the game host pays the full court bill; in-app participation payments are deferred.
- Wider Playo-style capabilities are now required in the roadmap: multi-day carts, unbooked game planning/co-hosts, paid participation, organised sessions, groups/connections, community ratings, member-only facilities, prepaid packages and growth features. Paid participation remains outside the initial core pilot, with proposed P1E delivery; it is no longer merely an optional future idea. Existing NET Z privacy, academy, ranking and commerce requirements remain authoritative.
- Recurring academy classes have protected times; existing confirmed bookings cannot be silently displaced.
- Independent academy affiliations share only the access agreed for that partner.
- Children use guardian-managed access initially; their profiles are private by default.
- Birthdays are **staff-only, with consent**, with no birth year or age displayed. For children, the guardian grants consent. The shared birthday entry necessarily reveals day/month to the authorised staff; it does not reveal the full date-of-birth field.
- Calendar supports birthdays, festivals, academy events, and coach batches at particular dates and times. Teachers and administrators can create events within their permissions.
- Public player information must not disclose phone, email, or date of birth. Private coaching strategy and feedback are distinct from public sports statistics.
- Commerce launches with both branch collection and home delivery. Rentals remain tied to branch collection/return.
- Player history starts with new verified records; importing historical results comes later.
- Only the Platform Super Admin may appoint or remove an E-commerce Admin. Only an explicitly assigned E-commerce Admin role may create/edit retail products, sale prices, descriptions, and offers within its scope.
- Venue admins maintain rental listings, rental rates, sizes, quantities, condition, and availability only for their assigned venues. This grants no retail catalogue-editing permission.
- Booking recommendations show only rental items available at the selected venue for the selected time, duration, size, and quantity. Stockout/unavailable items are omitted from recommendations.
- Three consecutive missed classes trigger a staff follow-up task; approved leave and cancelled classes do not count.
- Student progression requires the assigned coach's recommendation and academy administrator's approval.
- The first NET Z competitive ranking awards points for tournament finishing position, using all eligible approved results in the current calendar year. All approved events use the same points table at launch, without event-tier multipliers. Rankings remain separate from academy training levels and skill ratings. Exact point values, ties, and remaining ranking parameters are not yet agreed.
- Doubles rankings are individual player rankings; pair match history is preserved separately. Changing partners does not replace the player's identity or erase their individual doubles results. Fixed-pair annual leaderboards are not part of this initial choice.
- For the user's own academy branches, an approved break freezes eligible unused training entitlement and releases the batch seat. Return is subject to actual availability. This is not automatic cash-refund authorisation; independent partners may publish their own break policy.
- Flag an active enrolment for inactivity review after 30 days without attendance when at least three classes were expected in that period. Exclude approved leave, pauses, closures, and periods without scheduled classes; staff must confirm any status change.

### Proposed defaults, not yet confirmed business terms

- Badminton first, INR, English initially, and Asia/Kolkata for Indian branch schedules. Store timestamps consistently and preserve each venue's named time zone.
- Proposed commerce checkout simplification, pending confirmation: one seller and fulfilment branch per order, with mixed-seller baskets deferred. Each eligible product supports collection, delivery, or both; this is not an approved restriction.
- Historical import later requires a preview, player matching, provenance, duplicate detection, approval, and correction history.
- Performance records are preserved with provenance; public visibility remains separate from retention.
- Budget, staffing, exact launch cities/venues, commission percentages, refund windows, fee policies, and delivery dates are not yet committed.

## 2. Organisation, roles, and access

### Ownership model

An organisation can operate academies, venues, shops, or several of these. A branch is a location within an organisation. A physical court has one identity and one authoritative reservation calendar, even when an academy and a venue business both use it. Independent organisations can have explicitly scoped affiliations without merging their ownership or private records.

The account's active workspace must always show its organisation, branch, and role. Switching workspaces changes authorised context; changing a branch identifier in a request must never grant access.

| Role | Allowed responsibility | Important boundary |
|---|---|---|
| Platform Super Admin | Approve/suspend organisations, appoint group admins, control platform policies, commissions, integrations, and access | Platform-level powers remain exclusively owner-authorised; sensitive actions are audited |
| Platform Operations Admin | Work with the assigned partner portfolio, onboarding tasks, and support cases | Cannot appoint Super Admins, change platform policy, or browse unrelated private records |
| Academy Group Admin | Create owned academy branches; appoint branch admins; oversee agreed academic records and reports | Independent affiliates expose only contracted scopes |
| Academy Branch Admin | Admissions, students, guardians, batches, coaches, timetable, attendance, fees, cards, certificates, and events | Assigned branches only; finance/export permissions can be separate |
| Venue Group Admin | Operate assigned venue network; create branch venue admins | No automatic academy student access |
| Venue Branch Admin | Courts, prices, reservations, walk-ins, closures, check-in, and branch service availability | Cannot override another organisation's ownership or silently displace confirmed bookings |
| Coach/teacher | Assigned batches, attendance, progress, feedback, availability, and batch events | No general finance exports or unrelated student records |
| Reception/finance staff | Explicitly granted check-in, admission, fee, refund, or reporting tasks | A staff role does not imply full branch administration |
| Tournament organiser | Assigned tournament setup, registration, scheduling, officials, and result administration | No unrelated organisation or student access |
| Umpire | Assigned matches, scoring, interruptions, and result submission | No payment, student, or platform administration |
| E-commerce Admin | Super-Admin-appointed retail catalogue, sale prices, offers, retail stock, orders, fulfilment, and approved retail refunds within scope | Cannot appoint other E-commerce Admins or edit venue rentals without a separately assigned venue role |
| Nutritionist / S&C professional | Assigned consultations, assessments, and plans with appropriate consent | Private wellness records do not become public player statistics |
| Player / guardian / game host | Personal bookings, linked dependants, participation, and own hosted games | Hosting a game gives no venue-admin rights |

An academy/venue owner can receive both group roles. The platform owner can also appoint a branch admin directly, as in the Rajajinagar example. Invite named accounts; avoid shared staff logins. Role grants, revocations, affiliation changes, exports, refunds, and payout changes have actor, time, scope, and reason history.

Retail governance follows the user's strict role separation: Super Admin controls appointments, suspension, policy, and oversight; catalogue editing requires an explicitly assigned E-commerce Admin role, including when the platform owner performs that operational job. A person may hold both roles, but no implicit Super Admin catalogue-editing bypass is part of the normal workflow. Venue admins cannot promote themselves or staff to E-commerce Admin. Fulfilment staff may receive narrowly scoped packing/handover permissions without price-editing authority. The same restrictions apply to imports, bulk actions, direct API calls, and background jobs.

Affiliation agreements identify sharing scope, duration, branding rights, reporting rights, and who may change records. Ending an affiliation revokes access and scheduled exports without deleting lawful historical records. No role can grant permissions it does not possess or act beyond its assigned organisation.

## 3. Shared calendar and scheduling — first-release requirement

### Experiences

- Mobile: Today/agenda first, with week and month views; date picker; filters for branch, child, coach, batch, and event type where authorised.
- Coaches: assigned batches, consultations, leave, substitutions, and events at exact dates and times; travel conflicts between branches must be visible.
- Students/guardians: own classes, assessments, trials, make-up sessions, bookings, and permitted announcements. A guardian can combine schedules for linked children.
- Academy admins: branch/network timetable, staff availability, celebrations, holidays, and events within scope.
- Venue admins: court/resource calendar with bookings, academy allocations, maintenance, and tournament reservations. They do not receive birthday/student detail merely because a class uses their venue.

### Calendar entry types

| Entry | Who creates it | Visibility and effect |
|---|---|---|
| Batch session / trial / assessment | Academy admin; coach within assigned scheduling permission | Relevant staff, student, and guardian; reserves required coach and court resources |
| Coach consultation | Availability plus confirmed appointment | Professional, customer/guardian, and authorised staff; court reserved only when the service requires it |
| Academy/batch event | Coach for assigned batch; branch/group admin for broader audience | Draft/published audience; a resource reservation requires separate authority and availability |
| Birthday | Generated from separately consented birthday information | Authorised academy staff only; no year/age, no public feed, no automatic court block |
| Festival / observance | Admin selects/publishes relevant dates and branches | Informational unless explicitly converted into an operational closure |
| Closure / maintenance | Authorised branch/venue admin | Blocks selected resources after impact review; handles existing reservations explicitly |
| Tournament fixture | Tournament scheduling workflow | Published fixture information follows event/privacy rules; reserves the court |
| Leave / substitute | Staff request and authorised approval | Staff availability; affected students see the resulting schedule, not private leave reasons |

### Scheduling rules

1. Every actual class occurrence has its own date, start/end, branch, coach, batch, status, and required courts. Recurring patterns generate these occurrences; attendance attaches to the occurrence.
2. Editing recurrence offers **this occurrence**, **this and future occurrences**, or **the series**. Completed sessions retain their original history. Preview all affected future dates and conflicts before committing changes.
3. Check courts, coaches, overlapping batches, leave, branch hours, and relevant cross-branch travel buffers. Where known, warn about a student's competing commitments without exposing the other private appointment.
4. A festival announcement never cancels classes automatically. A closure previews affected classes, bookings, appointments, fixtures, and rentals, then applies an authorised reschedule/refund/make-up workflow.
5. Coach-created batch announcements can be published within the assigned batch. Events affecting court allocation, other coaches, broader audiences, or fees require the responsible administrator's approval.
6. Multi-resource reservations either succeed together or return a clear conflict. Never show a confirmed event when its required court failed to reserve.
7. Save the schedule and reservation changes before issuing notifications. Cancel obsolete reminders, prevent duplicates, and show old/new times in reschedule notices.
8. Birthday consent can be withdrawn. Stop future entries and reminders promptly. Never include birthday records in public links, general exports, venue calendars, or third-party calendar feeds. Birthday marketing consent is separate.
9. Admin-published festivals may vary by city/branch and year. Do not infer a person's religion or automatically subscribe them to religious messaging.
10. External calendar subscriptions are deferred. If introduced, use revocable personal feeds with deliberately reduced data, because a feed link can be forwarded.

Calendar acceptance: a coach sees the correct batches for a selected day; changing one Tuesday session does not change all Tuesdays; approving leave prompts substitution/rescheduling; adding a birthday or festival does not consume a court; a venue closure cannot quietly cancel paid reservations; private events remain private in notifications and exports.

## 4. Venue discovery, booking, and game hosting

### Venue onboarding

Operator application → ownership/operating authority and business review → organisation and branch setup → court inventory and rules → approved administrator invitation → payment onboarding → listing preview → platform approval → publish.

Capture location/map pin, city, photos, court types, amenities, operating hours, booking durations, prices, equipment options, customer rules, cancellation/rescheduling policy, and support routing. Listing approval is different from payment-provider onboarding. Do not enable paid bookings until both are ready.

### Court booking

Discover by city/location/date → compare venue details and actual available prices → select court/time/duration → see itemised total and applicable policy → temporary slot hold → payment → server confirmation → booking ticket and check-in token.

The expanded booking scope includes multiple dated slots in a same-venue cart. Each slot retains a reservation, accepted policy and refund allocation. Review a changed cart before charging; never silently drop an unavailable line. Member-only access and permitted member pricing are validated at checkout. The reference feature plan specifies these additions and their acceptance scenarios.

- One inventory includes online, walk-in, academy, tournament, maintenance, and partner allocations.
- Validate overlapping time ranges at the database boundary; client availability and caches are advisory.
- Holds expire. Late successful payments without a valid reservation enter reconciliation/refund handling, not double booking.
- Repeated clicks, payment callbacks, or network retries must not duplicate bookings or charges.
- Snapshot the charged prices, commission, discounts, and cancellation terms for each order; later policy edits do not rewrite an old purchase.
- Rescheduling reserves the replacement safely and records any difference/refund before releasing or changing the original according to the chosen transaction workflow.
- Venue-initiated cancellation has a separate reason and financial treatment from customer cancellation. Present the refund breakdown before confirmation.
- Walk-in bookings enter the same calendar immediately and distinguish cash/external payment from gateway payment.
- Waitlists offer a time-limited opportunity to the next eligible customer. A waitlist offer is not a paid booking and cannot charge a person without an authorised payment action.
- QR check-in validates the correct booking, branch, and time window. Keep check-in tokens distinct from public ID verification links; record repeated scans and staff corrections.

External Playo/Hudle sync remains a partner-integration dependency. Do not promise real-time sync before verifying supported APIs, webhook delivery, ownership of inventory, and reconciliation. Use separately allocated channel inventory while no reliable integration exists; manual imports alone cannot eliminate simultaneous cross-channel bookings.

### Games and discreet communication

Two supported starts: create a game from a confirmed court booking, or create an explicitly unbooked public/invite-only game and secure the venue later. Specify level, capacity, time and rules → receive join requests → host acceptance → participant chat → check-in/play → completion/reporting. Venue tagging is not a reservation. Hosts may appoint a co-host with scoped game permissions; booking payment ownership remains explicit.

The first core release has host-paid court bills. The user's wider Playo-style request makes pay-to-join and platform-organised sessions required roadmap capabilities, proposed as P1E after the core pilot. Their seat inventory, participant refunds, host financial handling and operations must be specified and validated separately. A game cancellation may require participant refunds without making its underlying court refundable. See the reference feature plan for adopted source-backed exceptions and unresolved financial details.

Hosts manage participants within game permissions, not court ownership. Removed/blocked participants lose protected access according to the game's access policy. Cancelling or moving the linked booking changes the game and its reminders. Protect invite-only links from becoming publicly indexed.

Use internal IDs and display names. Participant-facing data must omit account phone/email/DOB entirely. Report/block tools, rate limits, abuse review, access logging, and notification previews are part of the design. Moderation access is restricted and auditable; do not promise end-to-end encryption without choosing and implementing that model. A user can still voluntarily type personal information, so do not promise that sharing is technically impossible.

Adult public profiles use a display name, optional avatar, sport/declared level, and permitted verified sports records. Children have no searchable public profile by default. Any public tournament identification of a child needs an explicit guardian-approved event publication policy. Neither public pages nor other users receive a child's date of birth or private academic details.

Begin with game and academy/batch conversations. General venue community rooms need explicit membership/moderation rules before enabling. Guardian-managed children do not receive unsupervised adult-to-child direct messaging.

## 5. Academy, fees, memberships, and credentials

### Academic lifecycle

Enquiry → programme discovery → trial booking → coach assessment → admission → guardian/student linkage → fee plan → batch allocation → attendance → progress review → renewal/transfer/completion.

- Beginner/intermediate/advanced/elite programmes; configurable age/skill grouping and batch capacities.
- Trial slots, waitlists, follow-up tasks, and conversion reporting.
- Student and guardian records, necessary documents, enrolment history, emergency information restricted to authorised purposes, and consent history.
- Coach profile, qualifications recorded by authorised staff, availability, leave, substitutions, and assigned batches.
- Attendance per occurrence, late/absent status, corrections with reason, guardian updates, and attendance trends.
- Batch moves, make-up sessions, progression, withdrawal, and branch transfer with explicit effective dates. Do not rewrite past attendance or move private records to an unrelated affiliate without authority.
- Academic milestones and assessment rubrics; coach notes, practice plans, and visible student progress.
- Coach feedback starts with text, images, and image annotations identifying a mistake, correction, assigned practice, and follow-up status. Video links follow with controlled access; advanced shot/rally tagging is a later enhancement.
- Private coach drafts are distinct from feedback published to a student/guardian. Publishing or changing an assignment sends the appropriate notification.

### Student absence, inactivity, progression, and completion

Keep account access, programme enrolment, batch assignment, attendance concerns, fee balance, and global player history separate. A student can be active in one programme, completed in another, and a regular court-booking customer at the same time.

- Attendance concern: three consecutive finalised unexcused missed sessions in the relevant enrolment open one follow-up case for the assigned coach and branch admin. Present/attended-late resets the streak; approved leave/cancelled sessions are excluded; unmarked attendance remains pending rather than becoming absence. Resolve intervening unmarked sessions before asserting a consecutive streak across them. Notify the guardian for a child, or the adult student, through permitted channels. Corrections recalculate the concern without deleting its audit history. Repeated jobs update the same open case instead of generating duplicate messages/tasks.
- Confirmed inactivity review: after 30 calendar days without attendance while an active enrolment had at least three expected, non-excused sessions within that period, flag it for staff review. Staff must confirm any enrolment-status change. App login inactivity is not evidence of training inactivity. Approved breaks, closures, and off-season programmes do not generate an inactivity flag merely because time passed.
- Approved pause: the academy admin records a reason, effective dates, review/return date, and explicit seat/fee/make-up treatment under the programme's policy. Paused dates do not generate absence alerts. A pause does not silently refund fees or preserve a scarce seat indefinitely.
- Inactive enrolment: only an authorised academy decision changes the enrolment status, with reason and effective date. Review future classes, reminders, outstanding fees, and seat allocation. Do not suspend the global account, erase dues, cancel personal court bookings, or reset sports statistics.
- Progression: assigned coach's assessment/recommendation → academy administrator's approval → check next-level capacity/coach/timetable → disclose fee/terms changes and obtain payer acceptance where needed → create the next effective batch/programme assignment → close the old assignment without rewriting its history. If the target is full, create a progression waitlist/proposal; do not claim the transfer is complete. Academic approval is not authorisation for a new payment or evidence of a higher tournament ranking.
- Completion: mark only the relevant enrolment completed, record achievement evidence, issue the authorised credential when eligible, stop future programme-specific reminders/allocations, and preserve private academic history. Outstanding amounts remain separately visible to authorised staff and the payer.
- Alumni/return: alumni is an academy/programme relationship, not an account lock. Reuse the same player identity when the person returns or joins another programme. Private coaching notes do not become public with graduation, and an independent destination academy receives only authorised shared records.

### Fees and memberships

Admission fees, programme fees, instalments, due dates, approved discounts, partial payments, arrears, refunds/credits, receipts, renewals, and reconciliation need a consistent ledger. Record externally paid amounts without presenting them as gateway-verified transactions. Reversals retain history; do not delete paid invoices to correct balances.

Keep academy fee plans, court memberships, family/corporate memberships, prepaid booking credits, and promotional reward points distinct. Each has different eligibility, expiry, sharing, redemption, and refund behaviour. Membership benefits must specify allowed branches, booking limits, booking windows, and applicable services. An affiliated branch does not accept another branch's membership automatically.

Approved-break policy for the user's own academy branches: freeze eligible unused training entitlement and release the batch seat. A request has no financial or seat-allocation effect until the authorised academy admin approves its dates and treatment. Separate cash refunds, carried-forward training entitlement, future instalments, and seat reservation; the confirmed training freeze does not authorise a cash refund or silently cancel a payment obligation. Preserve the terms accepted for the enrolment. Policy changes apply prospectively unless an explicit, authorised adjustment is recorded. Return is subject to actual batch availability; do not promise the original slot automatically. The maximum break duration, entitlement calculation/expiry, and future-instalment treatment remain to be defined. Independent partners may publish their own break policy.

Launch basic academy and court membership plans with explicit benefits. Add prepaid booking credits only after expiry, refund, and accounting behaviour is approved. Rewards are not a withdrawable cash balance by default. Automatic recurring collection requires an explicitly authorised payment arrangement and is not implied by displaying a recurring fee schedule.

### IDs and certificates

- Student, coach/teacher, and member cards: issuer, relevant identity, identifier, status, issue/expiry dates, and verification code/QR.
- Academic milestone/completion certificates and later tournament participation/winner certificates: scoped issuer permissions and approved templates.
- Verification shows only the necessary holder/issuer/credential/status information. For minors, public identity display needs a guardian-approved policy; no public student directory.
- Use non-enumerable verification tokens, revocation, and rate limiting. PDFs/cards reference the verification record; QR possession is not authority to access a student file.
- Correct/reissue a credential while preserving issuance and revocation history. A verification QR is not interchangeable with an attendance/check-in token.

## 6. App and website experience

Personal mobile navigation follows the latest approved reference: **Home · Explore · Book · Community · Profile**. Academy remains a Home shortcut for public academy/coach discovery with academy ratings. Approved students/parents switch to private My Academy; coaches/teachers and umpires receive only assigned workspaces. The contextual academy experience includes Calendar/Today, attendance, fees, feedback and credentials. Administrators use the separate web portal. See screen map AD-01–AD-05 and Roles and Permissions §1A; public profiles never expose private academic records or create staff permissions.

The public website includes venue discovery, booking, programmes, trials/admission, membership, events, tournaments/live pages, equipment, consultations, business services, and relevant enquiry pages as their modules launch. Administrators use a role-aware workspace with branch switching, search, calendar, approvals, reports, and audit history. Unreleased services must not appear as working purchase options.

Keep the original icon's proportions. Use blue/violet/purple as brand colours, neutral reading surfaces, and supporting category colours. Do not rely on colour alone for status. Design thumb-friendly actions, readable text, accessible contrast, keyboard-accessible web workflows, and predictable back navigation.

Every key screen requires loading, empty, error, offline/stale, permission-denied, and success states where relevant. Show payment pending and unsynced scores honestly. The prototype must include a player, parent with two children, coach, academy admin, venue admin, group admin, and platform owner journey.

Design deliverables: screen inventory; information architecture; permission-aware journeys; reusable colour/type/spacing/components; interactive mobile prototype; responsive web layouts; ID/certificate templates; public scoreboard; state specifications; accessibility review; and implementation annotations.

The [first-release screen map](<C:/Users/admin/OneDrive/Documents/ChatGPT/Net Z 1/NET_Z_First_Release_Screen_Map.md>) now defines shared screens, role workspaces, connected journeys, mobile/web priorities, and future screen families. A conversation navigation preview demonstrates a subset using sample data and the original logo; it has no authentication, live availability, payment, or production permission enforcement and is not the final visual design or a passed usability test. Draft navigation labels do not grant permissions, and unavailable finance actions must be omitted for staff without finance access.

## 7. Tournaments, umpiring, live scores, rankings, and statistics

These are separate deliverables with shared data, not a single scoreboard screen.

### Tournament lifecycle

Organiser access → event/category rulebook → dates and court reservations → registration/payment → entry and eligibility review → seed/draw preview → publish draw and fixtures → assign officials → call/check-in players → score → approve results → advance bracket → publish rankings/certificates/reports.

Support academy, open, club, school/college, and corporate events; singles, doubles, mixed doubles, age categories, open/masters, and team formats. The deck's age categories are configurable examples, not a complete universal eligibility standard. Store the event's age cut-off rule and verify eligibility privately; public pages do not need DOB.

Age-filter presets should cover U11, U13, U15, U17, and U19, with U9 and organiser-defined categories such as U18/U20 available when the event's published rules provide for them. Open/Senior must not silently imply 18+; a separate adult-only category can explicitly require it. Masters presets can cover 35+ through 80+ in five-year steps, enabled only where offered. These are configurable product presets based on documented event examples, not a claim that every tournament recognises every category. The companion operating-rule document cites current federation examples and the limits of that evidence.

Keep category filtering separate from player eligibility. Save the category's precise birth-date bounds, inclusivity, season/reference date, source/rulebook version, and other entry conditions. Verify both doubles partners and check all categories entered for scheduling conflicts. Birthdays, grade promotion, and academy inactivity do not automatically change historical results or award ranking points. On a category/season transition, preserve old results and apply only the new category's published carry-over rule, if any.

Tournament entry needs capacity/waitlist, registration deadline, partner invitations for doubles, confirmation of both players, entry fees, withdrawal handling, seed basis, and event-specific eligibility. A doubles entry references both permanent player IDs and a pair identity. Changing partners must not merge unrelated pair histories.

Draws support knockout, round robin, and group-to-knockout. Before publishing, validate duplicate entries, byes, seeds, group allocation, advancement count, and tiebreak rules. Lock the published draw; changes require a version and notification. A redraw must not silently invalidate a match already played.

Fixtures reserve the shared court inventory and check officials, player conflicts across categories, rest requirements, branch hours, and event overruns. Times are scheduled estimates until called; show delay/revised call time clearly. The umpire cannot independently extend a tournament into a customer's booked slot.

### Competition rules

An approved versioned rulebook defines scoring format, games to win, target/cap, win-by rules, service/ends, intervals, tiebreaks, eligibility date, walkovers, retirements, disqualification, rest periods, appeals, and ranking eligibility. The event selects the approved version before play; later changes do not rewrite completed matches.

Do not hardcode one scoring target throughout the app. Federation announcements confirm approval of 3×15 for international competition from January 2027, while local adoption can differ. A format template must include interval/service/end-change behaviour, not only the points target. Verify the final applicable rulebook for each competition before enabling it. NET Z local rules are not automatically federation rules. Sources: [German federation announcement](https://www.badminton.de/news/badminton/neue-zaehlweise-kommt-ab-2027-wird-international-bis-15-gespielt/) and [Hong Kong federation circular](https://hkbadmintonassn.org.hk/wp-content/uploads/2026/04/Announcement_3x15scoringforlocalcompetition_20260429.pdf).

### Umpire workspace

The initial umpiring product is a restricted, explicitly granted context in the same mobile app and responsive web platform. Ordinary NET Z remains available; the user switches to Umpire to see assigned matches. No tournament-administration rights follow from scoring access. A separate store app is not required to restrict access. Provide large scoring controls, player/side identification, service indication, game summaries, undo/correction, pause/resume, incident notes, and final result submission.

Match states: scheduled, called, live, suspended, awaiting approval, final, disputed, or corrected. Result outcomes separately identify played win, walkover, retirement, disqualification, and abandonment. An organiser/referee approves disputed results and post-finalisation corrections.

Download the assigned match and rulebook before scoring. Each action has a unique ID, sequence, match/device authority, and local persistence. Retry synchronisation without duplicate points. One device is the authorised scorer at a time. Controlled takeover invalidates the old device's scoring authority; conflicting offline uploads enter review rather than automatic merging. Device loss before upload still requires an operational fallback such as the referee's score record.

### Spectator experience

Public event page → category/draw → live match → current game and previous games → player tournament history → next opponent/court/call time → final result.

Display live score, match state, server update time, completed games, bracket, fixtures, and relevant player records. A disconnected scorer causes a visible stale/last-updated state, not an indefinitely misleading live badge. Public share links follow player/guardian visibility rules and reveal no contact or private academy information.

### Rankings and statistics

Keep four concepts separate:

1. **Tournament standings:** position within a group/event according to its tiebreak rules.
2. **NET Z competition rankings:** approved points across eligible events within a category, region, season, or academy.
3. **Player statistics:** matches, wins/losses, games/points, win rate, streaks, head-to-head, and history derived from records.
4. **Skill ratings:** self-assessment, coach assessment, or peer feedback, clearly labelled and separate from official results.

Before enabling a ranked competition, publish the points table, eligible tournaments, period/expiry, tie ordering, category transition, participation treatment, correction process, and handling of non-played outcomes. Do not invent point values in code. Display these as **NET Z rankings**; do not imply official BWF/state ranking accreditation.

The confirmed initial ranking method awards points for tournament finishing position using all eligible approved results in the current calendar year. All approved events use the same points table at launch; no event-tier multiplier applies. Doubles ranks each player individually and preserves pair history separately. Proposed ranking governance: the Platform Super Admin approves rules and eligible events for a platform-wide NET Z ranking. An organiser selects an approved scheme and cannot inflate that ranking by assigning extra points to their own event. Academy-only rankings may use separately labelled academy rules within their authorised scope. Snapshot the applicable rule version before the ranked event opens; mid-season changes need explicit effective dates and a published transition policy. Final-result correction and a new ranking policy are different operations. Numerical point values, ties, partner point-allocation details, event qualification, and exceptional-result rules still require decisions. Calendar-year/all-results counting, equal event weighting, and individual doubles rankings with preserved pair history are settled.

First-release competition history uses new approved records. Players and organisers cannot quietly self-edit official results. Future imports preserve source, importer, approval, and duplicate-detection history. Casual/self-reported results, if later allowed, receive explicit labels and do not enter competitive rankings automatically.

Only derive measurements the system actually captures. Point scoring supports point totals; it does not establish smash accuracy, unforced errors, fitness, or rally length. Advanced video/tagged analytics require an additional data-collection and review workflow.

Final-result corrections recalculate affected statistics, ranking points, certificates, and bracket consequences. If a downstream match has started, freeze affected progression for an organiser decision. Preserve the original result, correction reason, approver, and affected records.

Acceptance: singles/doubles, each supported ruleset, deuce/cap, end changes, byes, all result types, group ties, eligibility boundary dates, one player in multiple categories, offline recovery, device takeover, duplicate uploads, appeals, and corrections after progression.

The companion operating-rule document, section 9, proposes explicit handling for withdrawals, walkovers, byes, retirement, disqualification, interrupted/abandoned categories, and appeals, with twelve additional scenario walkthroughs. It also proposes ranked-event approval, a minimum field, and genuine-play eligibility. These are pending business/competition policy decisions, not confirmed federation rules. Do not activate global ranking awards until the applicable rules are chosen and published. Tournament match outcomes, public statistics, ranking eligibility, court rescheduling, and refunds remain separately controlled but consistently linked.

## 8. E-commerce, delivery, and branch rentals

### Commerce ownership and catalogue

The retail storefront is centrally governed by the Platform Super Admin. Only the Super Admin appoints/removes E-commerce Admins and assigns their catalogue/operating scope. Only that operational role creates or edits retail products, descriptions, variants, sale prices, and offers. E-commerce Admins also manage permitted retail stock, orders, fulfilment, returns, and reporting; task-specific fulfilment access need not include catalogue editing.

Venue admins independently maintain their own venue rental listings, rental rates, sizes, quantities, condition, and rental availability. They cannot edit retail products/prices or another venue's rentals. An E-commerce Admin cannot edit a venue's rental operations unless the same person separately holds the relevant venue role. A rental may reference a retail product model for convenience, but its rental price, stock, and availability are independent. Local rental-only equipment can have a venue rental listing without creating a retail product. Keep any product/rental commission agreements separate from the confirmed court-booking commission model; those commercial terms remain open.

Catalogue: rackets (weight/balance/flexibility/level), shuttles (type/use), shoes (size/fit), grips/strings/bags/socks/supports and accessories. Include variants, images, prices, stock, serviceability, collection branches, return eligibility, warranty information where applicable, bulk/custom enquiry, and product recommendations based on declared level/style/budget.

Recommendations must not invent stock or imply a product is necessary to complete a booking. Show total price clearly and keep add-ons optional. Consumables such as socks and used shuttlecocks are sales by default; reusable rackets/shoes can be rentals.

### Product purchase — both collection and home delivery at launch

Browse → choose variant/quantity → select branch collection or serviceable delivery address → review items, shipping, discounts, and total → stock hold/payment → fulfilment updates → collection/delivery confirmation → eligible return/refund.

- Proposed commerce launch simplification, pending confirmation: one seller/fulfilment branch per order, supporting multiple items, with mixed-seller baskets and split-branch shipping deferred. The data model keeps seller and branch explicit. This is not yet a user-approved restriction.
- Collection: ready-for-collection status, collection window, recipient verification, uncollected-order policy, and recorded handover.
- Delivery: postcode/serviceability check, validated address, shipping charge/estimate, packing, dispatch, carrier/tracking reference, delivery status, failed delivery/return-to-origin, and customer support.
- Home delivery is supported only to declared serviceable areas. Nationwide service is not assumed merely because NET Z launches in multiple cities.
- Return request → eligibility review → collection/drop-off arrangement → inspection → restock/quarantine → refund. Damaged/wrong-item cases and cancellation after dispatch need explicit policies.
- Customer delivery details are visible only to assigned fulfilment staff/carrier for the order. A public player profile remains private.
- Shipping provider selection and any cash-on-delivery offering remain commerce decisions. Default to prepaid payments and a carrier-neutral tracking integration; do not publish delivery promises until the seller/carrier can fulfil them.

### Rentals

Booking branch/time → show available rental models and sizes → select quantities → reserve alongside court → pay rental/deposit if applicable → branch handover/condition record → return → inspection → deposit release or documented adjustment.

For each recommendation, calculate minimum free serviceable capacity across the whole requested interval, including preparation/return buffers and active holds. Validate venue, court applicability where relevant, variant/size, and quantity. Another branch's stock never counts. Show only eligible items with sufficient available capacity; omit the rental recommendation section when none qualify. An admin still sees out-of-stock/repair items for maintenance.

Recompute recommendations whenever the selected venue, court applicability, time, duration, size, or quantity changes. Revalidate and hold selected rentals with the court at checkout. If previously selected stock disappears, explicitly identify the unavailable line and obtain a revised selection; do not silently remove it, substitute it, or charge an altered basket. Restore expired holds safely. Availability search is not itself a reservation.

Rental inventory changes must remain truthful: record damage/loss immediately, stop new offers, and flag any affected future commitments for staff resolution. Do not prevent the damage record solely because an item was promised, and do not silently cancel those customer reservations. Routine quantity reductions preview future shortages before confirmation. Audit every rental rate and inventory change.

Keep sales stock separate from rental stock. Track reusable assets or counted rental pools, branch, variant/size, serviceability, preparation/cleaning buffers, repair/quarantine, and future time commitments. Renting a racket and selling a racket of the same model must not use the same unit twice.

Late returns, loss, damage, substitutions, partial returns, and the next affected reservation need staff workflows. An item becomes rentable again only after the required return/inspection process. Deposit capture/release must follow the chosen provider capability; do not assume an indefinite card authorisation is available.

### Booking-linked checkout and refunds

Reserve the court and selected branch rentals together. If an accessory is no longer available, ask the customer to remove/change it or cancel before confirming a changed charge. Do not substitute size/model silently.

Display separate lines for court, rental, refundable deposit, retail products, delivery, discounts, and fees. Retail delivery should normally remain a linked commerce order with its own fulfilment lifecycle rather than making a court reservation depend on a parcel delivery.

Court cancellation must present the effect on related rentals and purchases. It must not automatically cancel a dispatched product. Refund/reverse commissions and discounts by affected line, prevent double refunds, and reconcile refunds after partner settlement. Refund deadlines and deposit/damage policies must be approved and visible before purchase.

Acceptance: two customers competing for the last shoe size, overlapping rental times, a late return affecting the next booking, a product sold while its rental equivalent is reserved, partial refund, expired holds with successful payment, unserviceable address, failed delivery, returned damaged item, uncollected order, and court cancellation after product dispatch.

## 9. Consultations, wellness, rewards, and growth

### Coach / nutrition / S&C appointments

Service → professional → actual availability → confirmation/payment → calendar/reminder → consultation → private notes/plan → follow-up.

Availability shares coach/staff schedules with classes and leave. The slide's 6–10 consultation slots per coach per week is an illustrative planning suggestion, not a hardcoded limit. Configure service duration, delivery mode/location, buffers, capacity, fees, cancellation, and follow-up. A consultation requiring a court reserves it through the same engine.

Wellness includes educational habits, hydration/recovery, food ideas, exercise/mobility content, assessments, assigned plans, and progress. Qualified professionals own personalised advice. The proposed BMI feature requires separately reviewed adult/child handling and content; do not apply one adult threshold to all students or publish health data in player statistics. Personal wellness records require specific scoped access and retention decisions before launch.

### Rewards, coupons, referrals, and bundles

Define earning triggers, eligible services/products/branches, usage limits, expiry, stacking, minimum spend, referral qualification, and reversals. Prevent duplicate rewards from payment retries and reverse the appropriate benefits after cancellation/return. Birthday coupons require a separate marketing preference, not just staff-calendar consent. Family/corporate benefits have an explicit beneficiary and redemption rule.

Support first-booking, referral, comeback, event, and limited-slot offers; coaching/court/equipment bundles; and reporting on actual incremental use. Keep reward points separate from prepaid paid credits and refundable deposits.

### Corporate events

Enquiry → requirements → quotation/package → company/team registration → individual entries/payments where required → tournament engine → branded pages/live links → certificates/photos → post-event report → renewal opportunity.

Add company contacts, team rosters, singles/doubles/mixed/team formats, referee allocation, branding, corporate payment reconciliation, and annual event packages. Employee phone/email do not become public through the company leaderboard.

### Partnerships, investor, franchise, and academy-builder services

Public service pages route to typed enquiries with an owner, stage, next action, notes, documents, and follow-up history. Track school/college/corporate/club partnerships, brand agreements, renewals, and partner revenue-share agreements. Investor workflows support controlled opportunity materials and a restricted data room; confidential documents are not ordinary public media.

Expansion pipeline: lead → qualification → meeting → proposal → diligence → agreement → launch. Track territory interest, catchment mapping, target institutions/venues, and branch launch status without treating illustrative opportunity claims as verified commercial results.

Academy-builder scope follows the deck: feasibility, planning, build, setup, launch, and operate. Provide service descriptions, enquiry/quotation, stage milestones, documents, responsible people, and progress status. Full construction procurement, payroll, CAD/BIM, and contractor accounting are not implied by these slides and require separate scope if desired.

### Website content and marketing

Provide authorised content editing for home, programmes, coaches, venue/service pages, testimonials, offers, tournaments, store, and enquiry pages. Use draft/preview/publish and scoped editing permissions. Growth work includes local discovery/SEO, campaign landing pages, analytics consent/preferences, lead sources, conversion events, renewal/referral messaging, and campaign reporting.

Paid advertising execution, publishing to social channels, and campaign spending are separately authorised operational work. The platform can support campaign measurement without automatically spending advertising budget.

## 10. Notifications, reporting, and customer support

### Notification system

Use a shared in-app inbox with push, email, SMS, and WhatsApp adapters. Availability of a channel depends on provider setup, authorised templates, user preferences, and delivery status. Start with in-app/push and required authentication/receipt channels; activate WhatsApp/SMS campaigns only after their setup and preferences are ready.

Event types: booking/payment/refund, court changes, trial follow-up, admission, fee due, renewal, attendance, coach feedback, batch reschedule, approved calendar event, consented birthday staff reminder, tournament call/score/result, order dispatch/collection/delivery, rental return/deposit, and support update.

Separate transactional from promotional preferences. Send from committed business events, suppress duplicate sends, invalidate outdated reminders, respect relevant quiet-hour preferences, and retry provider failures. A missed push never means a booking was cancelled. Notification failure cannot roll back a valid payment. Lock-screen content and message templates must not expose DOB, medical details, or private coaching notes.

### Dashboards and definitions

| Audience | Measures |
|---|---|
| Venue | Occupancy by available court-hours, peak/off-peak use, online/walk-in bookings, cancellations, no-shows, revenue, commissions, refunds, settlements |
| Academy | Enquiries, trial/admission conversion, active enrolments, attendance, capacity, fee dues, collections, renewals, retention, coach workload |
| Tournament | Entries, receipts/refunds, fixture progress, delays, approved results, category standings, ranking updates |
| Commerce | Orders, net sales, fulfilment, returns, stock, rental utilisation, overdue assets, deposits and adjustments |
| Platform | Organisation/branch performance within access, support load, failed payments, sync/reconciliation issues, reliability, growth funnel |
| Marketing | Source attribution, enquiry/booking conversion, retention, referral use, campaign spend-linked acquisition/return metrics where spend data exists |

Define each metric's time range, denominator, statuses, and gross/net treatment. Separate cash collected from recognised revenue and money owed to partners. Age rankings do not require showing dates of birth. Exports respect exactly the same access controls as screens.

Support cases can link a booking, class, match, order, or transaction. Include assignment, status, timeline, evidence, escalation, and resolution. Sensitive account recovery, payout changes, scoring disputes, guardian corrections, and privacy requests need controlled workflows. A support agent does not receive global access just because a customer raises a ticket.

## 11. Engineering foundation and shared interfaces

### Proposed technical direction

**Flutter/Dart is confirmed for mobile as of 2–3 October 2026.** The connected local edition currently uses a Node/SQLite service and responsive HTML/CSS/JavaScript website/admin. Production Next.js/TypeScript, PostgreSQL, private object storage and background workers remain architecture proposals requiring implementation and deployment review. Preserve modular boundaries between booking, academy, competition, commerce and finance. Current five-second polling is local update delivery, not evidence of a production realtime service.

Capability references for these proposed choices: [Expo](https://docs.expo.dev/), [Next.js](https://nextjs.org/docs), and [PostgreSQL constraints](https://www.postgresql.org/docs/current/ddl-constraints.html). These sources establish capabilities, not a promise about project cost or delivery duration.

Mobile and web must use the same authoritative permissions and business rules. Database transactions and overlap constraints prevent double allocations. A fast cache can accelerate search but cannot independently authorise a reservation. Financial amounts use exact minor units and explicit currency.

Razorpay Route remains the initial marketplace payment integration target, subject to actual account/provider approval and partner onboarding. Do not build a workaround that quietly changes who receives customer funds if the proposed payment arrangement is unavailable. Maps/geocoding, delivery, notification, and external inventory services sit behind defined adapters so commercial provider choices do not spread through product logic.

Razorpay documents linked accounts, transfers, refunds, and settlement handling in its [Route documentation](https://razorpay.com/docs/payments/route/?preferred-country=IN). NET Z must validate its own approved account setup before committing paid partner launch.

### Core records and interfaces

| Domain | Required records and shared responsibility |
|---|---|
| Identity/access | Account, private identity/contact, public sports profile, guardian link, organisation, branch, membership role, affiliation grant, consent |
| Scheduling | Venue/court, operating rules, coach availability, calendar series, occurrence, reservation/hold, closure, check-in |
| Booking/community | Price quote, booking, game, participant request/membership, conversation, message, report/block |
| Academy | Programme, trial, enrolment, batch, attendance, assessment, feedback publication, fee plan, invoice/receipt, credential |
| Competition | Tournament, category/rulebook version, player/pair/team entry, draw, fixture, scoring authority/events, approved result, ranking rule/version |
| Commerce | Seller, product/variant, sales stock, rental asset/pool/time hold, order/line, fulfilment/shipment, return, deposit adjustment |
| Finance/operations | Payment attempt, charge, refund, transfer/settlement, commission snapshot, credit/reward ledger, notification, support case, audit |

Public interfaces return only approved public fields. Private student, contact, finance, wellness, and coaching records have distinct access paths. Server checks include organisation and resource scope, not merely a role name. Signed media links expire and respect current permissions. Websocket subscriptions, cached responses, reports, search indexes, and background jobs must enforce the same boundary.

Use unique operation keys for retried actions; verify provider callbacks; retain state transitions; and reconcile incomplete workflows. An event emitted from a committed change can be retried safely. Consumers must not apply the same payment, reward, ranking update, or notification twice.

Use account IDs independent of phone numbers. Phone changes/recovery must not transfer someone else's player history or guardian access. Strong authentication and re-authentication protect administrative permissions, financial changes, and sensitive exports. App logs and crash reports redact contacts, tokens, payment details, and private content.

Use transport encryption, encrypted managed storage/backups, secret management, signed webhook verification, upload type/size validation, malware handling for documents where appropriate, and limited expiring access to private media. Never embed provider secrets or privileged access in the mobile app. Support access to private records is purpose-limited and audited.

Account closure must distinguish access removal, profile visibility, retained financial/competition records, and deletion requests. Do not delete shared tournament history or a partner ledger by cascading from account deletion. Retention durations and response procedures require explicit approval before production.

No new application APIs or database schema have been implemented by this document. The above is the contract-level planning baseline for the detailed engineering specification.

## 12. Delivery sequence and responsible disciplines

The full product is planned now; customer availability is phased. Later modules remain in the backlog and design architecture. Do not launch unfinished buttons simply to imply feature coverage.

| Work package | Implementation order and deliverables | Exit evidence / responsible disciplines |
|---|---|---|
| **P0 — Product and design baseline** | Confirm policy register; convert this coverage map to acceptance-based backlog; model permissions/resources/finance; mobile prototype and web layouts; choose launch partners and estimate capacity/cost | Product owner, UX/UI, architect, QA agree journeys and acceptance; open release-blocking decisions resolved |
| **P1A — Shared foundation** | Accounts/guardians, organisations/branches, scoped roles, affiliation grants, court identities, media/privacy, audit, payment sandbox, notification infrastructure | Backend/mobile/web engineers and QA demonstrate isolation, recovery, and reconciliation |
| **P1B — Booking and calendar** | Venue onboarding/discovery, protected timetable, recurring sessions/exceptions, event permissions, birthday consent, festivals/closures, checkout/refunds, walk-ins, waitlist, QR check-in | Venue operator and academy admin simulate a normal day, conflicting bookings, closure, reschedule, and refund |
| **P1C — Academy and community** | Trial/admission, batches, attendance, fees/basic memberships, credentials, coach feedback, guardian views, host/join/chat, initial support and reporting | Parent, coach, staff, and partner test complete end-to-end journeys |
| **P1D — First release** | Accessibility/device testing, realistic load, privacy/security review, backup restore, app-store preparation, selected partner pilot across configured cities | No unresolved critical money, privacy, or booking-integrity defects; operational support and monitoring ready |
| **P1E — Community extension (new proposed package)** | Required wider Playo-style scope: paid participation, NET Z-organised sessions, adult player connections/groups and community ratings | Seat-contention, participant refund, host financial and moderation rehearsals; staffing for organised sessions. Sequencing relative to P2 requires delivery planning, not automatic postponement of tournaments |
| **P2 — Competition release** | Rulebooks/registration/draws → scheduling/officials → offline scoring/live pages → finalisation/appeals → statistics/rankings/certificates → corporate event extensions | Referee-led tournament rehearsal, including network failure and corrected advancement |
| **P3 — Commerce release** | Seller/stock → pickup and home-delivery orders → returns/refunds → branch rentals/deposits → booking add-ons → seller/settlement reporting | Physical fulfilment rehearsal for both collection and delivery, stock contention, rental returns, and partial refund |
| **P4 — Expanded services and growth** | Professional consultations/wellness, advanced memberships/prepaid credits/rewards, bundles, business CRM/contracts, investor/franchise/builder workflows, advanced content and analytics | Each service owner validates policy, permissions, support, and financial effects before activation |
| **P5 — Advanced intelligence/integrations** | Verified historical import, video/shot/rally tagging, supported marketplace sync, optional external calendars/validated health integrations, or multi-seller commerce if approved | Separate data quality, privacy, reconciliation, and operational acceptance. Core paid participation is assigned to proposed P1E, not optional P5 scope |

Basic lead enquiry, membership renewal reminders, reporting, and launch content belong in P1. P4 expands them; it does not postpone these essentials. Tournament/corporate enquiries can exist before the full P2 event engine. Service pages must clearly state whether they offer enquiry or immediate booking.

Team responsibilities: product/business owner chooses policies; UX/UI and graphic design own usable branded flows; architecture/backend own permissions, inventory, finance, and domain consistency; mobile/web engineers own platform experiences; QA tests interactions and failure recovery; infrastructure/security owns delivery, monitoring, recovery, and access; academy/venue/referee/fulfilment representatives validate real operations. These describe required responsibilities, not a claim that a staffed team or fixed delivery schedule already exists.

Estimate only after counting screens, workflows, integrations, data migration, pilot volume, and available people. Record implementation effort, recurring provider costs, ongoing support, and operational staffing separately. Changes to scope enter the same backlog with a release and acceptance criteria.

## 13. Principal risks and required controls

| Risk | Control / practical consequence |
|---|---|
| Birthday calendar leaks DOB | Staff-only consented reminders; exclude year/age; enforce scopes in exports, notifications, and feeds |
| Coach event steals a booked court | Separate event publishing from shared resource reservation authority |
| Recurrence update rewrites history | Concrete dated occurrences; explicit edit scope; preserve completed attendance |
| Festival mistakenly closes venue | Informational holiday and operational closure are distinct actions |
| Public/academy/tournament double booking | One court inventory; atomic conflict checking; no separate module calendars as sources of truth |
| Partner sync claims false availability | Verify partner capabilities; separate inventory until reliable integration and reconciliation exist |
| Payment succeeds after availability expires | Reconcile outcome without creating overlap; refund/exception queue and customer-visible status |
| Admin sees another branch's students | Server checks on every resource, query, export, media link, and live subscription |
| Affiliate departure leaves access behind | Revoke grants, shared jobs/feeds, and cached authority; retain legitimate history |
| Court cancellation breaks rental/delivery order | Separate line/fulfilment states and explicit cancellation effects |
| Last rental unit is oversold | Time-based stock holds with buffers and atomic court/rental allocation |
| Returned equipment immediately rebooked while damaged | Inspection/quarantine before release; alert next affected booking |
| Offline umpire and replacement both score | One scoring authority; controlled takeover; quarantine conflicting streams |
| Wrong score corrupts later matches/rankings | Versioned correction and approval; recalculate; stop disputed progression |
| Misleading performance claims | Derive only recorded measurements; label record provenance and rating type |
| Group/age ranking treated as official federation standing | Clearly label NET Z scope and publish its rules; verify any claimed external accreditation |
| Notification sends an obsolete time | Generate from committed versions; invalidate old reminders; in-app change history |
| Deleting user breaks invoices/results | Purpose-specific retention and identity/profile handling rather than broad cascading deletion |
| Launch has beautiful screens but no recovery | Include failed/pending/offline flows in prototype, tests, and pilot rehearsals |

### Problems noticed in the proposal itself

- Slide 7 describes locking after a confirmed booking. Checkout needs a prior temporary hold plus authoritative confirmation checks to prevent competing payments for one slot.
- Slide 7's manual sync alternative does not provide the same double-booking guarantee as a reliable shared integration.
- Slide 9 displays “Points Won 86,” while the two visible completed wins show 42 + 57 = 99 points for Arjun. Unless these measures have different explicitly labelled scopes, they conflict. All live statistics must be calculated from a defined source and scope.
- Slides 19 and 20 contain sample commercial figures. Do not seed them as genuine usage or revenue.
- Slide 22's automatic waitlist promotion needs capacity reservation, an acceptance deadline, and any required payment; promotion alone is not authorisation to charge.
- Slide 23's competitor checkmarks are proposal assertions, not proof that a competitor lacks a feature. Treat current official documentation and actual authorised testing as the verification method.
- The deck's roadmap puts website work before mobile booking. The user's mobile-first requirement changes the design and build priorities: shared foundations and mobile customer journeys must be planned together.
- The new birthday/events calendar, detailed privacy exceptions, full partner hierarchy, product delivery, rental lifecycle, and private chat require specifications beyond the original slide bullets.

## 14. Verification and release gates

No engineering team can guarantee zero errors. The measurable goal is to prevent critical errors, detect failures quickly, preserve data, and recover correctly. A test pass is evidence for the scenarios tested, not a guarantee about every future condition.

| Test group | Required scenarios |
|---|---|
| Roles and ownership | Same account with several roles; unauthorised branch ID; group/branch boundaries; affiliate revocation; exports/media/live subscriptions; disabled staff |
| Guardian/privacy | Two linked children; wrong guardian claim; coach reassignment; private feedback; birthday consent grant/withdrawal; lock-screen previews; QR/public search leakage |
| Calendar | Exact date/time; recurrence exceptions; holiday information vs closure; coach leave; multi-branch travel; overlapping resources; old reminder invalidation |
| Booking | Concurrent last slot; hold expiry; repeated submit; delayed/duplicate callbacks; walk-in conflict; reschedule price difference; no-show; venue closure |
| Finance | Partial payment/refund; commission snapshot; reversal after settlement; failed refund retry; cash vs gateway receipts; duplicate rewards; reconciliation totals |
| Academy | Trial-to-enrolment; capacity waitlist; partial instalment; transfer; make-up session; attendance correction; credential revoke/reissue; membership expiry |
| Community | Public/invite-only entry; capacity race; host cancellation; removed participant; report/block; guardian communication constraints |
| Competition | Supported rulebooks; doubles service order; tiebreaks/byes; age cut-off; player conflicts; offline replay; device takeover; walkover/retirement; disputed final result |
| Statistics | Known-result fixtures; win-rate denominator; zero matches; singles/pair identity; result correction; ranking rule version; category/season boundaries |
| Commerce | Stock race; shipping eligibility; pickup verification; failed delivery; return inspection; partial return/refund; rental cleaning buffer/late return; deposit adjustment |
| Devices/accessibility | Real iOS/Android devices, small screens, large text, keyboard/web access, screen readers, weak network, background/resume, notification links |
| Reliability | Backup restoration; worker/provider outage; offline queue replay; real-time disconnect; load at launch target; interrupted deployment; migration rollback/recovery |

Use unit tests for rule calculations, integration tests for permissions/reservations/payments, and end-to-end tests for customer/staff journeys. Payment providers and delivery services need sandbox contract tests plus operational reconciliation checks. Use synthetic or appropriately authorised data; sample deck figures are not live records.

Each release requires: no unresolved critical security/privacy, money, booking-integrity, or data-loss defects; owner/operator acceptance; current deployment and rollback procedure; monitored error/reconciliation queues; and a successful restore rehearsal. Define response ownership, service targets, backup frequency, recovery-time/recovery-point targets, and load targets before production procurement and release.

Monitor reservation conflicts, checkout failure/abandonment, payment/refund/settlement backlog, unauthorised access attempts, app crashes, notification failure, score sync delay, stock exceptions, and fulfilment issues. Alerts must identify a responsible operator. Roll out by module/partner and retain the ability to disable a failing feature without corrupting completed records.

## 15. Slide-by-slide coverage register

Sections reference this document; releases reference section 12. Cover/summary slides do not create duplicate features. Every substantive feature family is mapped; the register is a planning coverage check, not evidence that software has been built.

| Slide | Proposal content | Where specified / delivery |
|---|---|---|
| 1 | Complete ecosystem, website, Android/iOS, admin, marketing | Sections 1, 6, 9, 11–12; overall scope |
| 2 | Acquire, operate, compete, grow | Sections 4–5, 7–10; P1–P4 |
| 3 | Public/player/parent/coach/admin experiences, core services | Sections 2, 6, 10–11; P1 foundation |
| 4 | Full website sitemap and enquiry categories | Sections 6, 9; P1 core pages, later service pages with respective releases |
| 5 | Trials, admission, court booking, memberships | Sections 4–5; P1 |
| 6 | Programmes, batches, coaches, fees, attendance, progress | Sections 3, 5; P1, advanced analytics P5 |
| 7 | Shared inventory and external marketplace synchronisation | Sections 4, 11, 13; P1 authoritative inventory, verified external sync P5 |
| 8 | Tournament registration, formats, draws, fixtures, scores, progression | Section 7; P2 |
| 9 | Live/current/previous/next match spectator experience | Section 7; P2; sample data discrepancy in section 13 |
| 10 | Age rankings, points, statistics, milestones, video/tagging | Sections 5, 7; P1 feedback, P2 rankings/stats, P5 advanced tagging |
| 11 | Players/parents, coach, official, staff, admin, super admin | Section 2; P1 roles plus module-specific roles in P2–P4 |
| 12 | Contracts, partnerships, branches, revenue shares, offers, enquiries | Sections 2, 4–5, 8–10; P1 core, P3 commerce, P4 growth |
| 13 | Investor/franchise/expansion pipeline, catchment mapping | Section 9; P4 |
| 14 | Academy-builder feasibility through operation | Section 9; P4 services and milestones, no implied construction ERP |
| 15 | Habits, BMI, nutrition, workouts, professional plans, S&C | Section 9; P4 with professional-reviewed content and private access |
| 16 | Weekly coach availability, consultations and follow-up | Sections 3, 9; P1 class availability, P4 full consultation services |
| 17 | Points, coupons, bundles, referrals, flash offers, CRM segments | Sections 5, 9–10; P1 basic membership/reminders, P4 advanced rewards |
| 18 | Equipment catalogue, guidance, recommendations, bulk/custom enquiry | Section 8; P3 with both collection and delivery |
| 19 | Corporate quotations, teams, fees, tournament operation, reports | Sections 7, 9–10; enquiry foundation P1, full corporate engine P2 |
| 20 | Owner dashboards: bookings, admissions, renewals, staff, sales, marketing | Section 10; incremental P1–P4; sample figures excluded from production |
| 21 | Push, WhatsApp, SMS, email and engagement automations | Section 10; P1 infrastructure, provider/preference-gated channel expansion |
| 22 | Waitlists, check-in, IDs, attendance, certificates, share links, audit, multi-branch, offline scoring | Sections 2–5, 7, 10–11; P1 foundation, P2 tournament links/offline scoring |
| 23 | Playo/Hudle/Athletixs comparison | Sections 1, 13, 17; benchmark assertions require verification, not extra app modules |
| 24 | Web/mobile, backend, data, real-time, payments, maps, analytics, security | Sections 10–11, 14; P1 foundations and subsequent module adapters |
| 25 | Launch branding/SEO, acquisition, conversion, retention, expansion | Sections 6, 9–10; P1 launch support, P4 expansion; ad spend separately authorised |
| 26 | Delivery roadmap | Section 12 replaces coarse slide roadmap with dependency-aware mobile-first packages |
| 27 | Trial/admission, occupancy, membership, competition, store, corporate and marketing metrics | Section 10 with defined metric sources and status filters |
| 28 | Ecosystem summary | Sections 1 and 12; no additional independent requirements |

User additions beyond the slide bullets are explicitly covered: granular owner/group/branch roles and independent affiliations (2); birthdays/festivals/event creation and dated teacher calendar (3); discreet host/join chat and venue onboarding (4); guardian access, teacher/student verifiable IDs, private mistake annotations (5); umpire-only workspace and protected public profiles (7); stock-aware rentals and home delivery (8); cross-module recovery and access tests (13–14).

## 16. Decisions to settle in the next planning sessions

These are a decision register, not a request to answer everything at once. Resolve each before building its dependent behaviour. Confirmed choices in section 1 must not be reopened unnecessarily.

| Session | Decisions / concrete output |
|---|---|
| **Next: academic operating rules** | Define break duration, entitlement calculation/expiry, future-instalment treatment, assessment criteria, and completion workflow. Three-missed-class follow-up, 30-day/three-expected-class inactivity review, training freeze with seat release for owned branches, and coach-recommends/admin-approves progression are confirmed |
| **Roles and calendar** | Named pilot organisations/branches; which staff may create vs approve resource-consuming events; coach travel buffers; make-up class handling; calendar screen and permission matrix; retail/rental role separation is confirmed |
| **Booking/academy money** | Commission percentages and fee treatment; customer vs venue cancellation; reschedule windows; deposits if any; academy instalment/withdrawal rules; membership benefits; payout timing; refund authority; approval of provider arrangement |
| **Account and privacy operations** | Sign-in/recovery and admin MFA method; guardian verification; allowed public identification for junior events/credentials; retention periods; chat access/archive rules; authorised support access |
| **Competition** | First event categories and approved rulebooks; age cut-offs; seed/tiebreak/ranking points/season; referee approval and appeal policy; official/public naming and junior publication consent |
| **Commerce** | Approved sellers; shipping zones/carriers and rates; order return windows; rental duration/buffers/deposit/damage rules; seller commission/settlements; pickup/uncollected-order handling |
| **Expanded services** | Professional availability and plan ownership; reward/prepaid-credit terms; partner contract/data-room requirements; advanced video/analytics scope |
| **Delivery readiness** | Team capacity, budget, service/load/recovery targets, infrastructure/provider accounts, precise release estimate, support ownership, and pilot acceptance schedule |

Recommended next deliverable: detailed **role/access matrix plus calendar screen flows**, using a concrete Rajajinagar example with one parent, two children, two coaches, academy courts, public bookings, and an independent partner branch. This exposes ownership and scheduling errors before visual design is finalised.

For each subsequent module, produce the same packet: screens → permitted actors → normal journey → business rules → failure/recovery journeys → data/interfaces → acceptance tests → release dependency. This is how the master scope becomes implementation-ready without losing later features.

## 17. Source register and research limits

### User materials

- Proposal: `D:/#GrowB/TVSB/NET Z/GrowBtech_Badminton_Academy_Digital_Ecosystem_Proposal.pptx`. All 28 slide text parts were re-extracted and reviewed; available speaker notes were reviewed earlier. This is a content/scope audit, not a claim of visual inspection in PowerPoint.
- Logo: `D:/#GrowB/TVSB/NET Z/NET Z Icon/PNG/Net Z Icon Colored.png`, also visible in the conversation.
- User's original requirements, nine initial planning answers, calendar correction, and three follow-up answers are the product-authority sources.

### Official product and federation references

- Playo [court booking](https://playo.freshdesk.com/support/solutions/articles/1070000107618-how-do-i-book-a-venue-), [game hosting](https://playo.freshdesk.com/support/solutions/articles/1070000107582-how-does-hosting-a-match-work-), and [participant chat](https://playo.freshdesk.com/support/solutions/articles/1070000107581-how-to-find-other-players-on-playo-) establish useful separate customer journeys. NET Z's requirements are its own product decisions.
- Playo [partner console](https://playo-partner.freshdesk.com/support/solutions/articles/1070000137391-what-is-the-playo-partner-console-) describes venue operations; it does not establish NET Z's permissions or promise access to Playo's private APIs.
- Playo [cancellation policy guidance](https://playo.freshdesk.com/support/solutions/articles/1070000107643-what-is-the-cancellation-policy-for-my-booking-and-what-are-the-cancellation-charges-applicable-) documents venue-specific policies. NET Z must define and disclose its own approved terms.
- The [German federation announcement](https://www.badminton.de/news/badminton/neue-zaehlweise-kommt-ab-2027-wird-international-bis-15-gespielt/) reports the approved international scoring change from January 2027. The [Hong Kong federation circular](https://hkbadmintonassn.org.hk/wp-content/uploads/2026/04/Announcement_3x15scoringforlocalcompetition_20260429.pdf) demonstrates a different local adoption schedule. These support versioned event rulebooks; they do not establish automatic Indian event adoption.
- Official technology/payment capability references are linked beside the proposed engineering choices in section 11.

Research was read-only. No competitor account was operated, no private integration was verified, and no account, deployment, payment, or message to a third party was created. This file is a revised planning artifact; implementation and application testing have not started.

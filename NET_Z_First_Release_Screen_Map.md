# NET Z — first-release screen map

**Implementation status, 3 October 2026:** a connected local Flutter app, website and web admin now exist. This screen map remains the full target contract, not a list of finished screens. Use `NET_Z_Connected_Build_Status.md` to distinguish connected functionality, preserved visual-only concepts and unimplemented lifecycles.

11 September 2026 · P0 design specification · Android, iOS, and responsive web

15 September scope note: the [Playo reference feature plan](NET_Z_Playo_Reference_Feature_Plan.md) expands booking/community requirements. The 68 screen IDs below remain the earlier reusable-screen baseline, not a complete count of the expanded product. Add multi-slot cart/line-cancellation states to booking contracts, unbooked/confirmed venue states and co-host permissions to game contracts, and member-only availability to venue contracts. These states are not implemented in the current navigation preview.

New proposed P1E screen families: paid-game seat checkout; participation ticket/refund; host collections and settlement status; NET Z-organised session management; adult player search/connection requests; group membership/moderation; community rating submission and history. Define full screen contracts and failure states before revising the total or estimating delivery. Existing tournament, retail, rental and academy scope remains included.

## 1. Status and release boundaries

This map translates the [master platform plan](<C:/Users/admin/OneDrive/Documents/ChatGPT/Net Z 1/NET_Z_Master_Platform_Plan.md>) and [operating rules](<C:/Users/admin/OneDrive/Documents/ChatGPT/Net Z 1/NET_Z_Operating_Rules_and_Scenario_Review.md>) into screens and connected journeys. It is a planning artifact, not implemented software, a passed test report, or acceptance of previously proposed commercial or ranking policies.

**P1, first release:** shared accounts and permissions; venue discovery and bookings; calendar; academy admissions, attendance, fees, basic memberships and credentials; coach feedback; game hosting and private conversations; initial operational support and reporting. P1A–P1D remain the build and release sequence in the master plan.

**P2:** tournaments, umpiring, live scores, statistics, rankings and tournament certificates. **P3:** retail collection/home delivery, venue rentals and rental recommendations inside court checkout. **P4/P5:** expanded services and advanced integrations. Later screen families are retained in section 10; they are not working purchase options in P1.

Screen IDs identify one reusable screen contract. A filtered view, dialog, mobile layout or a role-specific tab does not automatically create another screen. Every row inherits loading, empty, retryable error, offline/stale, permission-denied and success states where applicable. Specific high-risk states are listed alongside it.

## 2. Navigation and shared experience

23 September visual update: the five new Home/Welcome/Academy/Venues/Store images control styling, superseding the 17 September Home. See current UI design direction and `design/reference-2026-09-23/`. Full-vision prototype tabs: Home / Venues / Games / Tournament / Trainee (24 September user change). Trainee opens public academy discovery; only granted student/parent/staff contexts expose private work. Avatar opens profile/switcher. Home adds venue suggestions immediately above Play together. The compact floating dock raises only the active destination, with an animated travelling curved recess. Games is the central tab and Home entry, showing hosted games by location/radius/skill with seats left. Court booking stays in Home/Venues. Events/Calendar, Nutrition and Store remain Home entries. Future tabs/services must follow release gates. A separate Flutter prototype is being checked; the newly created Figma file is empty because the Starter tool limit blocked editing. Historical preview descriptions below are not evidence about this new prototype.
Visual specification: use the user's seven references as documented in [UI design direction](NET_Z_UI_Design_Direction.md). The booking preview applies the style to Home, discovery, venue/slots and review and now extends to Games, Academy, Calendar, Profile, privacy, sample credentials and account-access designs with local interactions and detail views. The earlier role-navigation preview remains separate. Complete staff workspace styling remains to be done. Sign-in/recovery and credential verification are demonstrations without real authentication, message delivery or issuer verification. Preserve screen responsibilities and role scopes; reference placeholders and decorative content do not change them. The preview calendar's Personal/Coach selector demonstrates proposed visibility and does not implement authentication or access control.

Staff design update: the styled preview now includes Personal, Coach and Academy Admin demonstration workspaces. Coach covers Today, assigned batches and student records, attendance with follow-ups, private feedback drafts and shared-copy previews, progression recommendations and a staff calendar. Academy Admin adds branch student/status views, reviews connected to coach recommendations, sample capacity and scheduled-move decisions, a break/return scenario, read-only fee oversight and local decision history. Other administration workspaces and complete branch operations remain outside the styled preview. The demonstration switcher does not grant or enforce real access.

23 September channel correction: all administrator workspaces are WEB ONLY, overriding the earlier mobile-admin preview. The app opens in normal NET Z mode. The avatar opens a “Switch profile” sheet only when additional permitted contexts exist: My Academy, linked child's academy, Coach/Teacher or Umpire. Always retain “NET Z · Personal”. Show role, academy/branch and child where relevant; do not show unavailable roles, admin entries or a generic role-selection catalogue. Public Academy discovery remains available without academic access. Context selection never grants permissions; recheck access and prevent private cached/back-navigation content crossing contexts. Historical admin preview descriptions above are not the target native design. Roles and Permissions §1A is the authority for channel and access behaviour.

| Workspace | Mobile navigation | Web priority |
|---|---|---|
| Personal player / guardian | Home · Venues · Games · Tournament · Trainee (full-vision); avatar for Profile | Public discovery and the same personal journeys, with responsive navigation |
| Coach | Today · Calendar · Batches · Feedback · Profile | Calendar, attendance and feedback; follow-up tasks on Today; availability and identity through Profile |
| Student / verified parent | My Academy · Schedule · Progress · Fees · Profile; linked-child selector where applicable | Same authorised personal academic records; no management powers |
| Teacher | Assigned teaching workspace, using Coach contracts with action-specific grants | Assigned teaching work only |
| Umpire (P2) | Assigned matches · Scoring · Submissions | Same restricted officiating work; event administration is separate |
| Academy branch admin | Not present in native app | Full management sidebar: admissions, batches, coaches, fees, credentials, reports and settings; Fees only with finance access |
| Super Academy Admin / Academy group admin | Not present in native app | Network reporting, branch setup and explicitly scoped affiliations; approvals in overview and relevant records |
| Venue branch admin | Not present in native app | Court calendar, prices, listing, reconciliation and reports; urgent tasks on Today |
| Venue group admin | Not present in native app | Network oversight and venue/admin setup; urgent tasks on Overview |
| Super Admin / Platform Admin | Not present in native app | Granted administration: people/access, policy, finance oversight, audit and operations; platform powers remain scoped |
| E-commerce Admin | Not present in native app | Retail catalogue, prices, stock, orders and permitted fulfilment/refunds |
| Administrative support / reception / finance / tournament management | Not present in native app | Only granted management/task tools; no assumed full admin menu |

Channel placement above is confirmed by the user; precise contextual tab labels remain design proposals, not new permission grants. Mobile teaching/umpiring flows prioritise assigned tasks; administrative approvals/configuration stay in the web portal, which may be responsive on a phone browser. Display familiar labels such as “My Academy”, “Parent · Aarav” and “Coach · Rajajinagar”.

Shared design rules: preserve logo proportions; use blue/violet/purple with neutral reading surfaces; pair status colours with words/icons; support large text, screen readers and keyboard operation. Keep location, child, enrolment and active workspace visible at decisions where confusing them could change money or records. Do not expose phone, email or date of birth in public profiles or participant responses.

### Shared screens — defined once, reused by workspaces

| ID | Screen and purpose | Main actions and access | Important state or boundary |
|---|---|---|---|
| SH-01 | Sign-in, verification and account recovery | Sign in; verify account; recover access; accept an invitation | Invalid/expired code, retry limits, existing account, revoked invitation; authentication method still follows technical/product decisions |
| SH-02 | Context/profile switcher | Native: personal plus granted student/guardian/teaching/umpire contexts only; web admin: separately authenticated granted management contexts | No assignment, revoked/expired access, pending guardian link, mixed child/branch caches, late responses; preserve global identity and permitted personal access |
| SH-03 | Notifications and action inbox | Open a relevant booking, class, fee or task; manage read state | Notification deep links recheck access; obsolete reminders no longer offer an old action; private previews stay minimal |
| SH-04 | Calendar / agenda | Today, week and month; filter authorised branches, children, coaches, batches and entry types | Mobile agenda first; web timetable/resource view; stale data cannot establish availability |
| SH-05 | Calendar entry / actual session | Inspect exact date/time, branch and permitted participants; open attendance, event or booking | Historical occurrences retained; venue view of an academy allocation does not reveal student roster or birthdays |
| SH-06 | Event editor and impact review | Coach: assigned-batch events; admins: scoped wider events, observances and authorised resource reservations | Recurrence choice: one, this-and-future, series; conflicts and required approval shown before confirmation; informational event does not reserve a court |
| SH-07 | Conversation list and conversation | Member-only game/batch conversations; permitted attachments; report/block | Removed member denied; failed send can retry without duplicate messages; coach drafts are not messages; no unsupervised adult-to-child direct chat |
| SH-08 | Payment status and receipt | Reused by court, trial and fee payment entry points; verify pending/success/failure; view receipt | Never equate client redirect with paid; expired hold/late success enters recovery; hide duplicate pay actions while outcome is unknown |
| SH-09 | Help / case submission and case detail | Customer raises a scoped issue and follows its status | Reference relevant record without broad account export; private evidence restricted; submitting a case does not approve a refund |
| SH-10 | Profile, privacy and consent | Personal contact settings, display identity, permitted public fields, communication preferences | Adult/guardian birthday consent separate from marketing; withdrawing consent removes future birthday displays/reminders |
| SH-11 | Document / credential viewer | View/download an authorised receipt, ID or certificate | Failed generation, expired/revoked/reissued credential; QR does not grant academy-record access |
| SH-12 | Public credential verification | Verify issuer, permitted holder display and current status from code/QR | Invalid/revoked token, reduced minor identity; no full DOB, contacts, fees or private notes; no searchable student directory |
| SH-13 | Approval detail and change history | Scoped approver reviews request, reason, impact and dependencies; approve/reject with record | Request changed since review, role lost, dependency conflict; approval does not imply payment authorisation |
| SH-14 | Report viewer and permitted export | Scoped reporting; select period and authorised branch filters | Missing versus zero distinguished; finance/private fields require explicit access; export rechecks current scope |

Birthday entries in SH-04/05 are **authorised academy staff only, with adult or guardian consent and without birth year or age**. They never appear in player/guardian calendars, venue-only calendars, public feeds or general exports. A parent sees their own child's classes, not other children's birthdays. Festivals are informational until an administrator explicitly approves a closure and handles affected commitments.

## 3. Player, public and guardian screens — P1

| ID | Screen and purpose | Main actions and access | Important state or boundary |
|---|---|---|---|
| PL-01 | Personal Home | Upcoming bookings/classes; next actions; discovery; switch linked child where relevant | New account, no bookings, conflicting upcoming commitments; distinguish confirmed event from pending request |
| PL-02 | Venue discovery | City/date/location filters; list/map; compare actual available venues | Location permission denied allows city entry; no results; stale price; unrelated private venue records excluded |
| PL-03 | Venue detail | Photos, courts, amenities, location, hours and published rules; start booking | Venue not yet published or temporarily unavailable; no paid booking before required onboarding |
| PL-04 | Court and slot selection | Select court/date/time/duration; view conflicts as unavailable; join eligible waitlist | Another customer takes slot; partial availability; **no rental purchase/recommendation section in P1** |
| PL-05 | Booking review / checkout | Itemised total, applicable policy, basic membership benefit, time-limited hold; initiate SH-08 | Price changed, hold expired, payment retry; terms for this purchase remain visible |
| PL-06 | My bookings and booking detail | Upcoming/past bookings, receipt, check-in code, host-game entry; reschedule/cancel when allowed | Payment pending is not confirmed; cancelled ticket not usable; code differs from credential QR |
| PL-07 | Booking change review | Choose replacement or cancellation; see price/refund effect and impact on linked game | Replacement taken, policy not eligible, refund pending; do not silently release original before safe replacement |
| PL-08 | Game discovery and game detail | Games tab: nearby public games by location/radius, skill/capacity/date; host, venue, schedule, confirmed players and seats left; Nearby/My games/Hosted; request to join; open valid invite-only game | Full, cancelled, request pending, rejected or removed; pending requests do not consume confirmed seats or grant chat; private games not public search results |
| PL-09 | Host game and participant management | From own confirmed booking: public/invite-only, capacity, level, requests and accepted players | Booking cancelled/rescheduled, over-capacity join attempts; host pays court bill; no participant checkout |
| PL-10 | Public player view | Permitted display identity and sport/declared level; later authorised sports results | No contacts/DOB/private strategies; children not searchable by default; no invented P1 ranking history |
| PL-11 | Academy discovery / programme detail | Branch/programme information, timetable offer, trial or enquiry, basic membership information | No seats, unavailable trial, enquiry-only programme; published terms must be clear |
| PL-12 | Trial/admission request and status | Adult self or guardian-linked child; choose eligible trial; submit required details; follow assessment/admission | Duplicate request, full trial, missing consent; application is not confirmed admission; payment uses SH-08 if applicable |
| PL-13 | Academy Home / enrolment detail | Own or child's batch, calendar, attendance, fees, feedback, cards and milestones | Multiple enrolments kept distinct; paused/inactive/completed does not lock global account |
| PL-14 | Private progress and published feedback | Assigned practice, coach's image annotation, review history and permitted completion acknowledgement | Draft/private staff notes excluded; removed attachment access; no public sharing of strategy by default |
| PL-15 | Fees, membership and entitlement | View charges, dues, payment/receipt history, basic benefits and permitted renewal | Pending payment, partial payment, external payment label; training credit is not cash; no unsupported prepaid/reward wallet |
| PL-16 | Leave/break request and return status | Request dates/reason; see policy, approval state, frozen entitlement and return placement | Request has no seat/fee effect; owned-branch approved break releases seat; no guaranteed previous slot; partner policy shown separately |
| PL-17 | Household / guardian links | Manage authorised linked children and necessary consents; switch context | Duplicate/link dispute, unverified guardian relationship, revoked access; no free access by typing another child's ID |
| PL-18 | Business/venue enquiry and application | Prospective operator supplies business/venue information; view application progress | Submission grants no venue admin rights and does not publish the listing; early tournament/corporate enquiries can route to staff |

Guardians reuse PL-13–16, SH-04/05 and SH-11 for each child. A combined calendar can display linked children with names/labels; payment and admission always make the selected child/enrolment explicit. An adult player uses the same screens for their own enrolment, avoiding a second app.

### Academy discovery and private academy entry — P1 additions

| ID | Screen / journey | Required content and boundaries |
|---|---|---|
| AD-01 | Academy discovery | Published academies/branches, photos, locality, offered programmes, academy rating and review count; search/filter by offered services/location. Every ordinary user may browse. |
| AD-02 | Academy public profile | Branch-specific photos/location, facilities, programme/age/level information, published fees or enquiry where offered, linked coaches, academy reviews, trial/admission enquiry. No roster, student fee ledger, private contacts or staff-only records. |
| AD-03 | Coach public profile | Approved photo, bio, verified versus self-declared qualifications, experience, specialities, languages and published academy affiliations; enquiry and consultation booking only when that service is active. Public visibility grants no coach permissions. |
| AD-04 | Academy reviews | Academy/branch target, average/count, no-review state and review details. Review submission eligibility/moderation/edit/appeal rules must be published before accepting real reviews; proposed verified student/guardian experience model below. |
| AD-05 | My Academy context | Accessible only through approved enrolment/guardian rights; correct student/academy/branch, schedule, attendance, fee records, coach feedback, IDs/certificates and approved lifecycle actions. Non-members see discovery/application status instead. |

Academy ratings are confirmed scope and distinct from court ratings, coach assessments and tournament rankings. Proposed review baseline: verified relevant student or guardian experience; prevent duplicates/manipulation; minimal public identity for minors; hosts/academy admins cannot rewrite ratings or selectively delete criticism. Provide report/review moderation and an audited appeal process. Exact eligibility window, aggregation, review frequency and guardian/minor display are unsettled; do not invent averages or copy venue ratings. Coach profiles are required; a separate coach-rating system is not newly confirmed. Mark sample ratings as demonstration data. New AD contracts expand the earlier 68-screen baseline; do not claim a fixed final count.

## 4. Coach screens — P1

| ID | Screen and purpose | Main actions and access | Important state or boundary |
|---|---|---|---|
| CO-01 | Coach Today / assigned batches | Next sessions, unmarked attendance, feedback and follow-ups; open SH-04/05 | Cross-branch overlap, leave/substitution, session cancellation; assigned records only |
| CO-02 | Batch / assigned student detail | Relevant roster, learning level, permitted assessment/attendance history | No general fee export, unrelated students or public private notes; assignment revocation enforced |
| CO-03 | Session attendance | Mark present/late/absent; see excused leave; correct with reason | Unmarked stays pending; duplicate submit or stale roster; three-miss concern recalculated on correction |
| CO-04 | Feedback / assessment editor | Draft and publish text/image annotations; assign practice; record evidence; recommend progression | Draft versus published explicit; recommendation is not approval; programme rubric must be supplied by academy |
| CO-05 | Follow-up cases | Review three-consecutive-miss concern, contact outcome, action and review date | One open concern updated rather than duplicated; approved leave/cancelled sessions excluded; unresolved attendance prevents false streak |
| CO-06 | Availability and leave request | Submit availability/leave; see approved substitution and affected classes | Request does not cancel lessons; conflicts require authorised handling; students do not see private leave reasons |

Coaches use SH-06 for assigned-batch event creation. Events needing courts, other coaches, fees or wider audiences route to the relevant administrator. Coach cards use SH-11/12. Conversations use SH-07 rather than an unrestricted messaging directory.

## 5. Academy branch and group administration — P1

| ID | Screen and purpose | Main actions and access | Important state or boundary |
|---|---|---|---|
| AC-01 | Branch overview and work queue | Admissions, capacity, unmarked sessions, concerns, upcoming changes and permitted fee summary | Finance totals hidden without grant; alerts distinguish attendance concern from enrolment status |
| AC-02 | Admission/enquiry pipeline | Review request, trial/assessment, follow-up, guardian linkage and admission | Duplicate identity, no seat, incomplete required documents; invitation not identity proof |
| AC-03 | Student / enrolment administration | Scoped roster, effective status, authorised private records and history | Global account and sports record separate; action applies to named enrolment; transfers respect affiliation scope |
| AC-04 | Programme, batch and timetable setup | Capacity, coach, recurrence, trial and assessment slots; protect court time | Court/coach conflict, leave, travel; completed occurrences immutable history; use SH-06 impact preview |
| AC-05 | Coach and staff assignments | Assign batches, qualifications, substitutions and scoped staff permissions | Cannot grant higher/unheld power; removing coach flags future sessions for resolution |
| AC-06 | Attendance oversight and intervention | Unmarked sessions, corrections, three-miss concerns and inactivity review | Flag inactivity only after 30 days and at least three expected classes; pauses/leave/closures excluded; staff confirms status change |
| AC-07 | Break, progression, transfer and completion review | Review evidence and impact; approve dates, assignments, entitlement and credential eligibility | Coach recommendation required for progression; full destination gives waitlist/interim state; disclose fee changes; preserve past records |
| AC-08 | Fees and basic membership administration | Plans, instalments, approved discounts, dues, receipts, external payments, permitted refunds/reversals | Separate finance authority; cannot delete paid history; break freeze does not erase instalments; unsettled policy blocks affected action |
| AC-09 | Credentials and templates | Authorised student/coach cards and academic certificates; issue, correct, revoke, reissue | Minor display consent, missing eligibility evidence, generation failure; verification token separate from check-in |
| AC-10 | Academy publishing and consent administration | Scoped announcements, approved festivals, birthday-consent status, programme/branch content | Cannot opt people into birthday sharing without consent; festival does not close resources; shared SH-06/07 used for events/conversations |
| AG-01 | Academy network overview / branches | Group admin creates owned branches; selects scoped branch tools AC-01–10 | Independent affiliate is not converted to owned branch; totals include only agreed data |
| AG-02 | Branch admin invitation and access | Group appoints branch admins in scope; inspect/revoke grants | No self-escalation or automatic platform authority; revoked invitation or last responsible operator needs clear resolution |
| AG-03 | Affiliation agreement and access review | Record agreed partner scopes, duration, reporting rights and permitted changes | Ending sharing revokes access/exports; private records not automatically transferred; approval follows actual authority |

AC-07 must show account access, enrolment status, seat assignment, training entitlement and fee balance as separate consequences. For owned branches, approved breaks freeze eligible unused training and release the seat. Return checks capacity. Duration, entitlement calculation/expiry and instalment treatment remain policy decisions, not values the design should invent.

Branch and group administrators use shared calendar, approvals, reports and audit views. Group scope changes the permitted records, not the underlying screen contract.

## 6. Venue branch and group administration — P1

| ID | Screen and purpose | Main actions and access | Important state or boundary |
|---|---|---|---|
| VE-01 | Venue Today and operational queue | Upcoming reservations, check-ins, closures and pending exceptions | Paid/pending/cancelled clearly different; academy allocation visible without student detail |
| VE-02 | Court/resource calendar | Shared SH-04 with court columns and reservation types; open booking or impact review | Online, walk-in, academy and maintenance use same inventory; no silent override of paid booking |
| VE-03 | Booking desk and walk-in | Search scoped bookings; create walk-in; record external payment; permitted reschedule/cancel | Concurrent slot loss, duplicate customer/booking, policy/refund limits; same reservation checks as player flow |
| VE-04 | Check-in scanner / manual lookup | Validate correct venue, booking/time and record permitted correction | Wrong branch, cancelled ticket, repeated scan, invalid token; credential QR not booking ticket |
| VE-05 | Courts, listing, hours and prices | Assigned venue details, amenities, durations, prices, publication readiness | Effective price changes cannot rewrite previous purchases; published listing/payment onboarding distinct |
| VE-06 | Closure / maintenance impact review | Select resources and dates, review commitments, resolve then publish | Conflicting classes/bookings cannot silently disappear; approved reschedules/refunds update notifications |
| VE-07 | Booking finance and reconciliation | Permitted receipts, refunds, commission and settlement status | Late payment, refund pending/failed, gateway versus cash; payouts require specific permission |
| VG-01 | Venue network and branch setup | Group creates assigned venue branches and opens VE-01–07 | No automatic student records or retail permissions; unpublished branch cannot accept paid bookings |
| VG-02 | Venue administrator access | Group appoints scoped branch admins; Super Admin may appoint directly | Cannot appoint E-commerce Admin; invitations and access changes auditable |

Rental inventory is a P3 addition to the venue workspace. It must not appear as available inventory or chargeable equipment in P1. Design should allow the later navigation item without mixing retail products into VE-05.

## 7. Super Admin and narrowly delegated staff — P1

| ID | Screen and purpose | Main actions and access | Important state or boundary |
|---|---|---|---|
| SU-01 | Platform overview | Operational exceptions, onboarding, scope-aware financial/booking summaries | Owner overview does not imply indiscriminate private-record display; metrics state date and definition |
| SU-02 | Organisation / partner review | Review authority and business setup, approve or suspend listing readiness, assign responsible admins | Listing approval distinct from payment-provider approval; suspension needs existing-commitment impact handling |
| SU-03 | People, roles and grants | Super Admin appoints group/branch/operations admins and controls delegated scope | Visible actor/scope and audit; other users cannot assign themselves this power; E-commerce appointments activated with P3 |
| SU-04 | Platform policies and commercial configuration | Commission and platform rules; publish approved settings with version/history | Unagreed percentages/refund windows are unresolved configuration, not defaults; old orders retain accepted terms |
| SU-05 | Finance exceptions and settlement oversight | Review money exceptions and permitted finance actions | Retry/status ambiguity, reconciliation mismatch, refunds requiring authority; no duplicate disbursement |
| SU-06 | Safety, support and audit console | Scope case access; review reports, decisions and sensitive-change history | Restrict message/evidence access to case responsibility; support cannot alter results, fees or permissions by default |
| SU-07 | Platform operations and publishing | Launch content and relevant notifications; system/integration readiness and operational failures | Avoid duplicate broadcasts, unintended audience, unsupported external sync; operational alerts must have an owner |
| ST-01 | Assigned task desk | Reception opens permitted admissions/check-in; finance opens AC-08/VE-07; operations opens assigned partner/support cases | Reuse the underlying screen with allowed actions only; missing permission cannot be bypassed by deep link or export |

Super Admin alone appoints/removes E-commerce Admin in P3. Normal retail editing requires the explicit E-commerce Admin role even when the same person is platform owner. A venue role never confers retail catalogue authority.

## 8. Connected prototype journeys and required states

| Journey | Screen path | Required alternate path |
|---|---|---|
| Player books a court | PL-01 → PL-02 → PL-03 → PL-04 → PL-05 → SH-08 → PL-06 | Slot taken; payment pending; late success after hold expiry; cancellation/refund status |
| Player hosts / another player joins | PL-06 → PL-09; PL-08 → host approval → SH-07 | Full game; participant removed; linked booking moved/cancelled; no contact details exposed |
| Guardian with two children | PL-17 → PL-13 → SH-04 → SH-05; PL-15 → SH-08 | Wrong-child prevention; one child paused and another active; birthday consent unavailable in public view |
| Trial becomes admission | PL-11 → PL-12 → AC-02 → CO-04 → AC-03/04 → PL-13 | Full batch; pending assessment; duplicate person; private guardian link |
| Coach completes a class | CO-01 → SH-05 → CO-03 → CO-04 | Unmarked attendance remains pending; correction resets concern appropriately; draft feedback stays private |
| Three missed classes | CO-03 → CO-05 / AC-06 → agreed action | Approved leave/cancellation excluded; duplicate detection creates no duplicate case |
| Inactivity review | AC-06 → AC-03 / AC-07 → SH-13 | Fewer than three expected classes or approved break prevents flag; review never locks account automatically |
| Break and return | PL-16 → AC-07 → SH-13 → PL-16/15 | Approval freezes eligible training/releases seat; former batch full on return; fee treatment explicit |
| Progression | CO-04 → AC-07 → SH-13 → PL-13 / SH-04 | Full target batch, timetable conflict, payer acceptance where needed; no tournament points awarded |
| Academy calendar change | AC-04 or SH-06 → impact review → SH-13 if required → SH-04/03 | One occurrence versus series; existing booking conflict; festival without closure; consent withdrawn |
| Venue operates a day | VE-01 → VE-02 → VE-03 → VE-04 → VE-07 | Walk-in and online collision, invalid ticket, external payment, closure impacting class |
| Partner/group setup | SU-02 → SU-03 → AG-01/02 or VG-01/02 → SH-02 | Partner access limited, revoked invitation, affiliate sharing ended, no commerce self-appointment |

The prototype should use clearly fictional records. Visual demos of payment, chat, scoring, stock or notifications must be labelled simulations; they are not functioning integrations. Provide both populated and meaningful empty states. Design the player/guardian/coach paths first, then branch operations, then network/Super Admin screens; validate cross-role transitions at every stage.

## 9. Ready-for-design and implementation handoff checks

- Every screen has an owner, release label, access scope, entry/exit and primary action; shared screens resolve context without duplicating data models.
- The navigation prototype covers one player, guardian with two children, coach, academy branch/group admin, venue branch/group admin, Super Admin and a restricted staff member.
- Booking success, pending payment, collision, reschedule and refund states are distinguishable and reachable in the design.
- Calendar shows exact dated occurrences; resource conflicts, recurrence changes, birthday consent and event authority have review states.
- Attendance, break, inactivity, progression and completion screens keep accounts, seats, money and player history separate.
- Every private view and notification specifies its permitted audience; client hiding alone is never the access control.
- Mobile layouts include accessible touch targets and readable totals; web includes keyboard access and responsive dense calendars/tables.
- Financial policies and other unresolved business decisions appear in the decision register and block only the affected production action until settled.
- Review records distinguish expected scenario outcomes from actual test execution. No screen-map checkbox is evidence of successful security, payment, concurrency, real-device or recovery testing.

This screen map is ready to guide wireframes and an interactive navigation prototype. Production implementation still needs screen-level validation rules derived from agreed policy, service/error contracts, final content, responsive visual specifications and traceable QA cases. No release date, staffing promise, zero-defect guarantee or new business policy is created here.

## 10. Retained future screen families

| Release / IDs | Screen family and connections | Access and unresolved boundaries |
|---|---|---|
| P2 · TO-01–05 | Tournament discovery/detail; categories and private eligibility; registration/doubles partner verification; my entries/check-in; rules/refund status | Filter U9/U11/U13/U15/U17/U19, configured U18/U20/Open/Masters etc. only when offered; event's published birth-date rules govern entry; private DOB never exposed |
| P2 · TO-06–10 | Organiser event/category configuration; approval/entry verification; draw and schedule; officials assignment; referee result/appeal review | Authorised event scope; courts share P1 inventory; rule versions and officials roles required |
| P2 · UM-01–03 | Umpire assigned matches; live scoring/interruption; submit/reconcile result | Assigned match only; offline/unsynced state, device takeover and duplicate sync; no academy/retail/finance controls |
| P2 · SP-01–04 | Spectator live match; draw/standings; annual rankings with filters; player statistics and pair history | Actual scores only; public minor identification requires agreed guardian policy; coaching strategy remains private |
| P2 · TO-11 | Tournament credential issuance | Reuse SH-11/12; authorised approved result and permitted holder display |
| P3 · EC-01–06 | Store/catalogue; product/variant; basket; pickup/delivery checkout; order/tracking; return/refund | Collection and home delivery at launch; actual sale stock; rental line not treated as dispatched retail item |
| P3 · EA-01–05 | Retail catalogue/prices/offers; stock; orders/packing/handover; returns/refunds; settlement/reporting | Only Super-Admin-appointed E-commerce Admin edits catalogue/prices; narrowly assigned fulfilment staff have no price power |
| P3 · RN-01–04 | Venue rental listings/rates; size/quantity/time inventory; handover/return/inspection; shortage/deposit resolution | Venue admin assigned venues only; serviceable available capacity, preparation buffers, late/damaged returns; no retail edit permission |
| P3 · PL-04/05 extension | Booking-time rental suggestions and selection; combined court/rental review | Recommend only selected venue/time/size/quantity stock; omit section if none; selected item becoming unavailable requires explanation; atomic reservation and payment recovery |
| P3 · SU-03 extension | E-commerce Admin appointment/revocation and scoped oversight | Super Admin only; operational retail editing requires explicit commerce role; role revocation affects subsequent requests/jobs |
| P4 · EX-01 family | Consultations, wellness, advanced membership/credits/rewards, corporate/business CRM, franchise/investor/builder workflows | Service policies and private-record boundaries agreed before activation; existing basic enquiry remains P1 |
| P5 · IN-01 family | Historical record import/preview/approval; supported external inventory/calendar sync; advanced video analysis and optional new payment models | Source verification, consent, conflicts and rollback; do not present unsupported integrations as available |

Ranking decisions already confirmed: finishing-position points; all eligible approved results in the current calendar year; equal points across approved events; doubles ranked per player with pair history retained. The numerical table, full award per doubles partner, tie-breaks, minimum field, walkover/retirement/disqualification handling, year-attribution details and related eligibility proposals remain unapproved. “Next” progresses the discussion; it does not approve those values.

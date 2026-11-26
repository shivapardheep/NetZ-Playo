# NET Z — remaining discussions and gap audit

15 September 2026 · Development planning review · No design work

16 September update: the user requested Playo behaviour for the billing/missed-session choices. The execution plan §13 records checked public evidence and the resulting configurable academy-plan model. Do not repeat those two questions as mandatory global choices. Applicable values remain required per-plan setup before sale; no universal Playo billing date or academy absence deduction was verified.

## 1. Review basis and finding

Reviewed the current master plan, its 28-slide PPT coverage register, operating-rule/scenario review, Playo reference feature register and development execution plan against the user's stated requirements and answers. This is a requirements/document consistency review; it is not a new visual inspection of the PPT, fresh competitor research or an application test.

The requested core modules are represented. The plan is not yet fully implementation-ready: several commercial and operational decisions remain unresolved, some requirements need explicit engineering tasks, and some release labels need clarification. A module appearing in a roadmap does not mean all its behaviour has been decided.

## 2. Settled requirements — do not ask again

- Booking and academy first; Android, iOS and web with shared accounts and permissions.
- Four owned branches for the pilot; approximately 10 students supplied. Whether 10 means total or per branch remains an assumption to verify, not a settled branch distribution.
- Both monthly fee plans and session packages in the first academy release.
- Super Admin, academy/venue group and branch administrators, coaches and narrowly scoped staff; independent partner data stays explicitly scoped.
- Only Super Admin appoints/removes E-commerce Admin; only that assigned role edits retail products/prices. Venue admins manage rentals at their own venues.
- Stock-aware optional venue rental recommendations; unavailable items omitted. Retail collection and home delivery at commerce launch.
- No public phone/email/DOB; private coaching feedback is separate from public sports statistics. Children use guardian-managed access initially.
- Staff-only birthdays with adult/guardian consent; festivals/events and dated coach batches in the calendar.
- Three consecutive eligible absences trigger follow-up. Unmarked attendance cannot prove absence. Inactivity review after 30 days and at least three expected classes after exclusions; staff confirms any status change.
- Approved owned-branch breaks freeze eligible unused training and release the seat. Return depends on availability. Coach recommends progression; academy admin approves.
- Playo-style venue-specific booking policy model. Exact numeric terms remain open; repeated requests to continue did not approve sample cutoffs.
- Ranking uses finishing position, all eligible approved calendar-year results, equal event weights and individual doubles rankings with pair history. New verified match records first; historical sports import later.

## 3. Decisions needed for booking and academy

“Before” identifies the affected work gate. Independent foundation work can proceed while later decisions remain open.

| ID | Discussion still required | Why it matters / before |
|---|---|---|
| D01 | Four branch names/locations, court counts/hours, batch schedules, coach assignments; clarify the 10-student total and distribution | Configure realistic pilot fixtures, migration and resource capacity |
| D02 | Configurable monthly-plan model adopted following the Playo reference; authorised academy setup selects billing anchor, included training, joining proration, renewal and price changes | Global choice no longer pending; complete/version actual plan settings before enrolment |
| D03 | Configurable package model adopted; authorised academy setup selects quantity, validity, eligible branches/programmes, missed-session consumption and expiry treatment | Global choice no longer pending; complete/version actual plan settings before enrolment |
| D04 | Break duration/approval notice, monthly unused-training calculation, expiry extension, future instalments and reinstatement | Break/return calculations; freeze and seat release are already decided |
| D05 | Trial price/eligibility, admission requirements, joining fees, discounts, partial payment and withdrawal terms | Trial-to-admission and fee setup |
| D06 | Late dues: reminder timing, grace policy and any service restriction; cash/manual payment evidence, receipt correction, waiver/refund approvers | Academy collection operations; never silently delete dues or block a global account |
| D07 | Student make-up classes, coach absence/substitute approval, academy-cancelled sessions and holiday compensation | Calendar exceptions and fair entitlement accounting |
| D08 | Assessment rubric, progression effective dates/fee acceptance, graduation requirements and certificate approver | Progression/completion; coach/admin approval route is already agreed |
| D09 | Cross-branch transfers and memberships: which entitlements move, destination acceptance and what an independent partner may receive | Transfer implementation and partner agreements |
| D10 | Venue-specific prices, slot duration, advance-booking horizon, hold duration, cutoffs, deductions, reschedule limits, no-show rules and waitlist offers | Enable paid booking; Playo reference does not supply one universal value |
| D11 | Venue-caused closure, partial service, replacement offers, fee refunds and exception approval limits | Cancellation/reschedule financial contracts |
| D12 | Service supplier and payment recipient for owned/partner transactions, platform charges, commission, settlement cycle and payout-change authority | Provider setup and paid partner launch; provider eligibility must be validated |
| D13 | Which staff may approve closures, refunds, fee changes, exports and branch appointments; owner recovery and emergency access | Action-level permission matrix and admin operations |
| D14 | Sign-in/recovery method, guardian verification, multiple guardians, disputed links and the transition to an independent adult account | Account and guardian implementation |
| D15 | Chat audience/history after leaving a game, host/co-host powers, reports, moderation access, retention and whether users may type contact details into messages | “Discreet” chat specification; hiding account fields alone does not settle voluntary message content |
| D16 | Who may see junior names/photos in results and credential verification; coaching image/video access, retention/deletion and authorised support access | Live private-data and public-profile workflows |
| D17 | First-release notification channels, reminder timing, recipients, quiet hours and escalation after unsuccessful follow-up | Delivery/provider setup and operational follow-through |
| D18 | Existing student/guardian records, balances, purchased sessions, expiry dates and current bookings/classes; import approval and reconciliation owner | Pilot migration; sports-history import remains separately deferred |
| D19 | Repository, domain, hosting, payment and app-distribution account ownership; engineering/support responsibility, budget and team capacity | Deployment ownership, estimates and handover |
| D20 | Pilot booking peaks, acceptable downtime/recovery, support hours and incident/refund owners | Load targets, monitoring, recovery tests and launch gate |

For privacy/retention and commercial documents, assign an appropriate policy owner and validate applicable requirements before launch; this register does not invent legal conclusions or retention periods.

## 4. Later-module discussions to retain

| ID | Discussion | Before |
|---|---|---|
| L01 | Paid-game host onboarding, participant withdrawal, host settlements, co-host financial rights and organiser responsibility | P1E paid community |
| L02 | Delivery order between P1E community expansion and P2 tournaments, based on team capacity | Committing a release calendar |
| L03 | First tournament categories, age cutoff/evidence, entry limits, disciplines, formats, fees, seeding and schedule/rest rules | Tournament registration |
| L04 | Scoring-rule version, umpire appointment/device takeover, referee approval, disputes and post-result corrections | Live scoring and official results |
| L05 | Numeric ranking points, ties, doubles point allocation, category transitions, minimum field and withdrawal/walkover/retirement/disqualification treatment | Activate ranked events; already-agreed annual counting is not reopened |
| L06 | Seller/fulfilment model, one or multiple fulfilment branches per order, shipping zones/rates, returns, warranty and uncollected/failed-delivery handling | Commerce; pickup plus delivery is already confirmed |
| L07 | Which equipment is rented versus sold, rental sizes/buffers, deposit, condition inspection, damage/loss, late returns and future customer shortages | Rentals and recommendations |
| L08 | Professional services, wellness records, advanced memberships/prepaid credits/rewards, corporate packages and franchise/business workflows | Relevant P4 release; scope remains in master plan |
| L09 | Supported external inventory access, synchronisation responsibility, integration failure handling and historical match provenance | Relevant P5 integration |

## 5. Gaps and inconsistencies corrected or made explicit

1. **Coach feedback media:** the master scope includes text, images and basic image annotation in P1, but the condensed execution task did not say so. Add upload controls, marking a mistake on an image, correction/practice text, draft/published versions and controlled student/guardian delivery. Advanced video/shot tagging stays later. This restores an existing requirement; it is not a new feature decision.
2. **Staff availability and substitution:** calendar exceptions existed in the master plan but needed an explicit task for leave, substitute assignment, coach/court conflicts and affected-session notifications.
3. **Operational migration versus sports import:** the existing academy's opening balances, package units and bookings must be brought into the pilot after verification. Deferring historical match statistics must not defer this essential onboarding work.
4. **Corporate release wording:** distinguish P1 corporate enquiries, P2 tournament-based corporate event operations and P4 broader corporate relationship/packages/reward workflows. These are different deliverables, not one feature silently moved between releases.
5. **Retail order structure:** the master plan sometimes states one seller/fulfilment branch as a launch constraint although its decision list calls it proposed. Treat it as a proposed simplification pending confirmation, not a user-approved restriction.
6. **Monthly plan is not automatic debit:** recurring invoices and payment mandates are separate. No automatic bank/card charge is approved merely by choosing monthly fees. Specify any recurring-charge feature and acceptance separately.
7. **Infrastructure ownership/handover:** name the owner of source code, domain, store accounts, cloud/payment accounts and recovery credentials before deployment. Individual developers should receive delegated access; the business should retain continuity when staff changes. This is a proposed operating control.
8. **Existing marketplace coexistence:** ask whether any pilot court is already sold on another app or through a separate reception system. Either use supported shared availability or a controlled allocation agreement before simultaneous sales. Do not promise live Playo synchronisation from public research alone.
9. **Evidence of completion:** distinguish proposed rule, approved rule, implementation, executed test and operator acceptance. A passed demo test cannot close a production booking/payment/permission requirement.

## 6. Recommended discussion sequence

1. **Academy fees and attendance:** D02–D07. The 16 September Playo-reference decision establishes configurable plans. Define required configuration fields, validation and worked calculations, then record actual branch plan values, break and make-up treatment before publication. Do not repeatedly ask for one global cycle/deduction rule.
2. **Four-branch operations:** D01, D08–D10 and D18. Map actual courts, classes, teachers, students and opening balances; identify any other system selling the same court.
3. **Accounts, money and admin powers:** D11–D17. Finalise permissions, payment ownership, recovery, privacy and exception approval.
4. **Delivery and release:** D19–D20 and L02. Produce estimates after the working scope and team capacity are known.
5. **Competition and commerce:** L01 and L03–L09 before their respective releases. Do not ask the user to settle every later rule before foundation engineering can start.

Each discussion ends with a recorded choice, an effective policy version, example expected outcomes and the dependent task updates. Ask a few related questions per session; keep confirmed decisions intact.

## 7. Academy policy comparison — 16 September 2026

See `NET_Z_Academy_Privacy_and_Break_Policy_Research.md` for published academy absence, freeze and privacy examples, source limitations and proposed acceptance scenarios. The comparison informs D04, D07, D15 and D16. It preserves the approved freeze-with-seat-release and birthday-consent rules. No competitor notice period, freeze cap, retention duration or make-up allowance has been adopted. Monthly freeze calculations, return-without-capacity handling and package validity remain explicit setup/policy decisions.

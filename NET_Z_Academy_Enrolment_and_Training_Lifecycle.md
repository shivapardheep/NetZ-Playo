# NET Z — Academy enrolment, fees and training lifecycle

16 September 2026. Development specification; not implemented or tested software. Confirmed decisions are preserved. All sample prices, quantities and new calculation rules below are illustrative proposals, not approved academy terms.

## Confirmed admissions and document workflow, 14 November 2026

A branch manager provisions named staff accounts with selected privileges. Admissions staff select a chief-published batch with a scheduled class and available seats. When the requested time is missing, staff contact their branch chief and request the time. The chief assigns a coach and court and publishes the batch. Staff can then complete the admission. Chief coaches manage coaches and delegate specific actions to head coaches. Other coaching ranks record attendance and remarks.

Admission creates the student membership and future roster entries. Admission automatically generates the ID, admission receipt and enrolment certificate. Recording a payment creates its receipt. Saving a chief-coach award creates a custom certificate. Each PDF includes the current student profile portrait when available. The certificate has a common layout with a title and text chosen for each student. The student downloads issued documents in My Academy or Profile. The connected implementation and demo boundaries are recorded in `NET_Z_Academy_Build_Status.md`.

## 1. Independent records, one student history

Use a stable student identity linked to a verified guardian where required. A student can hold multiple enrolments across programmes/branches. A break, overdue fee or inactivity concern belongs to the relevant enrolment; it must not automatically disable their entire NET Z account or unrelated paid services.

Keep these records separate:

| Record | What it means |
|---|---|
| Enrolment | Student's participation in a specific programme under an accepted plan version; admission, active, on approved break, completion/withdrawal/transfer history. |
| Batch seat assignment | Capacity reserved for the student for specified dates. Seat availability is distinct from money paid or training credit. |
| Class occurrence | Actual date/time, coach, court, batch and status. A repeating template alone is not evidence a class occurred. |
| Attendance | Present, late, absent, approved leave or unresolved, attached to an occurrence. Cancelled sessions are not student absences. |
| Invoice/payment/refund | Money due, collected, allocated or returned. A payment screenshot does not prove provider capture. |
| Training entitlement | Service available, reserved, consumed, frozen, expired or adjusted, with source and history. A training credit is not a monetary refund. |
| Follow-up/review | Absence concern, inactivity review or support task, with owner, response and resolution. It does not independently alter fees. |
| Assessment/credential | Coach evidence, recommendation, approval and certificate/ID validity. Academy levels do not award tournament ranking points. |

An invoice may be issued, partially paid, paid, overdue or adjusted under finance rules. Enrolment eligibility, seat capacity and payment standing remain separate checks. Never make one ambiguous “active/inactive” flag decide all three.

## 2. Admission through active training

| Step | Responsible party | Required outcome |
|---|---|---|
| Enquiry/trial | Student/guardian; admissions staff | Record interest and optional trial under published terms; do not duplicate an existing student. Trial price and eligibility remain D05. |
| Identity and guardian check | Authorised admissions staff | Correct student/guardian link, necessary emergency contact and scoped privacy choices. Marketing/photos remain optional. |
| Programme assessment | Assigned coach | Recommend appropriate level/batch; preserve assessment evidence privately. |
| Offer | Academy Admin | Display programme, branch, coach/schedule, available seat, price, included service, expiry/break/withdrawal terms and payment requirement. |
| Acceptance/payment | Adult student or verified guardian/payer | Snapshot accepted plan and consent; verified payment or explicitly authorised credit arrangement. |
| Activate | Authorised server workflow | Confirm eligible payment condition and seat/date availability together; create one enrolment and entitlement grant. If capacity is lost after payment, resolve with an accepted alternative or applicable refund. |
| Welcome | System/admin | Publish student's own timetable, next session, fee receipt/balance and relevant ID. Unrelated students' details stay hidden. |

Proposed admission seat holds need a configured expiry like booking holds; no indefinite seat from an abandoned application. Existing confirmed enrolments must not be displaced by a new payment. Retried acceptance/payment events create one enrolment and one service grant.

## 3. Plan publication and billing

Academy Group Admin may publish owned-branch templates; authorised branch staff use allowed plans/overrides. Independent partners publish their own permitted terms. The E-commerce Admin role does not control academy fees.

Before a plan accepts enrolments, configure and version:

- Monthly or session-package type, eligible programme/branches, price/currency, billing anchor or package quantity, taxes/fees where applicable and payment requirements.
- Monthly included service (for example specified classes or a seat-based subscription), joining proration, renewal and future-invoice rules. These models require different arithmetic.
- Package validity, consumption trigger, late/absent treatment, make-ups, reservation policy and expiry.
- Approved break notice/limits, how unused service is protected, expiry extension, future billing, released seat and return without capacity.
- Academy cancellations/holidays, withdrawal, overdue policy, transfer terms and permitted financial exceptions.

Invoices are generated once per enrolment/billing period/version, with adjustments recorded separately. Allocate each payment explicitly, including partial payments and cash receipts under authorised controls. Renewal invoicing does not imply an automatic bank/card debit. Late dues trigger configured reminders/review; no automatic global account block or deletion of historic records. A plan/price change requires the applicable notice/acceptance and effective date; it cannot rewrite past invoices silently.

## 4. Calendar, attendance and service consumption

Generate dated occurrences over a controlled horizon, reserving the shared courts and coaches before selling conflicting public time. Check student/coach overlaps and batch capacity. Changing a series must preview affected dates and distinguish future occurrences from already taught/cancelled sessions. Coach substitutes need permission and assignment before student access.

After class, the assigned coach finalises attendance. If package policy says a finalised eligible session consumes one unit, link that one ledger consumption to the occurrence and student. Repeat submission cannot consume twice. Unmarked attendance is unresolved; it is not automatically absence or attendance. A correction adds reversal/adjustment history and recalculates related concerns and balances.

Approved ordinary leave is distinct from a financial freeze: excluding an absence from alerts does not itself decide whether a session is charged. Apply the accepted plan's consumption/make-up rule. If make-up is granted, link it to the source missed/cancelled session and prevent double service credits. An academy cancellation is proposed to create no absence penalty or consumed package unit, with replacement/credit handling under published terms.

Confirmed follow-up rules:

- After three consecutive eligible finalised missed classes, create one staff case for that concern. Approved leave/cancellations do not count; present/late resets the streak. An intervening unmarked eligible class prevents proving the streak until resolved.
- Flag inactivity only after 30 days without attendance and at least three expected eligible classes, excluding approved leave, closures and unscheduled periods. Staff decides any status change. Keep repeated evaluations linked to the existing open case.
- Notify student/guardian through permitted channels; staff records reason, contact attempt, next action and resolution. Corrections can resolve an erroneous concern while preserving its history.

Festivals are calendar information unless a closure is explicitly approved. Birthdays remain staff-only with consent, day/month only. The student's calendar must not reveal another student's leave reason or medical evidence.

### Confirmed one-class switch allowance — 11 November 2026

The user requests students choose a different available batch time when unable to attend, and explicitly clarified **one class only; keep the regular batch**. Allow at most **three successful switches per student per calendar month**. Unused switches must **not** carry into the next month. This is a class substitution, separate from leave, an ongoing batch transfer, plan progression or a financial break.

The local implementation counts successful requests in the India-time calendar month and starts each month with exactly three. It only offers compatible future class occurrences with capacity, moves the student's single roster place atomically, retains other classes and records history. Failed attempts and duplicate retries do not consume extra allowance. See `platform/ACADEMY_CLASS_SWITCHING.md` for implemented eligibility, API, guest coach privacy and executed checks. This is a confirmed rule, superseding an unspecified class-switch policy; it does not approve unrelated sample financial terms.

## 5. Approved breaks and return

Confirmed owned-academy policy: freeze eligible unused training and release the batch seat; return depends on capacity and does not automatically create a cash refund.

1. Student/guardian requests dates and reason. Show proposed service balance, expiry and invoice effects; separate restricted evidence from ordinary staff-visible leave status.
2. Academy Admin approves with effective dates, plan version and authorised exceptions. A future-dated break must not release today's seat early.
3. On its effective date, move eligible unused service into a protected balance, release the seat and apply the agreed future-invoice rule. No session consumption for a financial freeze merely because old class occurrences remain on a schedule.
4. Break extensions/early return require a new effective decision. Do not freeze twice or extend expiry twice for overlapping requests.
5. Before return, offer valid batch capacity and check timetable/level. Restore usable entitlement once when return is activated; a planned return date alone is not proof a seat exists.
6. When no suitable seat exists, proposed handling is a waitlist/accepted alternative with no invented attendance obligation or automatic new charge. Exact protected-balance validity and eventual refund/withdrawal rights must be stated before the plan launches.

No retroactive leave, balance restoration or cash refund is silently assumed. Authorised retrospective corrections must show dates, evidence, effect and audit history.

## 6. Worked examples — deliberately not approved price/policy settings

**A. Package balance:** suppose a plan grants 12 sessions. Five attended sessions and one chargeable no-show have each consumed one under this example's accepted rules. Balance is 12 − 5 − 1 = 6. An approved break protects those six; they cannot also remain available to spend. Return restores six usable sessions once, subject to agreed expiry. If that plan does not charge no-shows, the balance would instead be seven. This is why the rule must be explicit.

**B. Monthly class-based credit:** suppose a ₹2,400 monthly plan explicitly includes 12 equally valued classes, excluding separate fees/taxes for this example. Eight have been consumed and four qualify for protection. An explicitly selected per-class credit formula gives ₹2,400 × 4/12 = ₹800 training credit. This is not automatically a cash refund, and the same four classes must not also be restored as an additional free package. A flat seat-based monthly subscription cannot inherit this division by 12 unless its accepted policy defines it.

**C. Applying that credit:** if the next eligible invoice is ₹2,400 and the accepted rule applies all ₹800 credit, the amount remaining to pay is ₹1,600. The ledger consumes that credit once. Future price changes, unpaid earlier invoices and separate charges need explicit allocation rules rather than this simple assumption.

**D. Attendance correction:** an absent class charged one unit from a package. Staff verifies that the class was actually cancelled by the academy. Under the proposed no-consumption cancellation rule, reverse that one unit, correct the attendance outcome and recompute the absence concern. Do not create both a restored unit and an additional make-up grant for the same loss.

Calendar-day proration, teaching-day proration, shifted paid-through dates and fixed class credit are alternative plan rules, not interchangeable formulas. Actual rounding/minor-unit allocation, expiry extensions and future billing require plan configuration and boundary tests before use.

## 7. Progression, transfers and completion

- **Progression:** coach recommends based on assessment; Academy Admin approves with rubric, target seat, effective date, timetable and accepted fee effect. Stage a future move without releasing the current seat early. Confirm both sides of the move once; preserve past level/attendance.
- **Transfer:** source and destination review eligible service/financial balances and student agreement. Independent partners share only necessary contracted records. Credit cannot exist as spendable in both branches. Cross-organisation financial transfer needs an agreed arrangement; common NET Z membership is not enough.
- **Completion/graduation:** check published programme requirements and authorised approval, record completion, release future seat/schedule and handle future invoices/unused balances under terms. Do not infer completion merely from age, package exhaustion or inactivity. Issue the correct certificate with limited QR verification.
- **Withdrawal:** follow accepted notice/fee/refund terms, end the specified enrolment and reconcile future obligations. Do not erase verified history or silently cancel other enrolments.
- **Alumni/account closure:** alumni can retain permitted sports history and use other NET Z services. Closing the account is a separate privacy/retention process; graduation is not deletion. Expired/revoked academy IDs and issued certificates need distinct validity rules.

## 8. Admin follow-up queues and acceptance cases

Queues need named owners: incomplete admission/guardian check; paid without seat; overdue/unallocated payment; unmarked attendance; repeated absence; inactivity review; pending break/return without seat; progression waiting approval; transfer reconciliation; certificate correction. Show only the fields relevant to the operator's role.

Planned tests (not executed):

| ID | Expected outcome |
|---|---|
| AC01 | Duplicate admission/payment event creates one enrolment, seat and grant. |
| AC02 | Two approvals compete for the last seat: only one succeeds; the other gets a clear resolution without false activation. |
| AC03 | Repeated monthly invoice job creates one invoice for the period; partial receipts reconcile correctly. |
| AC04 | Duplicate attendance finalisation consumes at most once; unmarked is not charged as absent automatically. |
| AC05 | Absence streak with approved leave/cancelled/unmarked occurrences follows the confirmed rules and produces one concern. |
| AC06 | Inactivity review requires both time and expected-class conditions; no global account suspension. |
| AC07 | Future break preserves current seat until effective date; overlapping jobs cannot double-freeze credit. |
| AC08 | Return with no seat does not fabricate a class obligation, consume frozen service or charge without authority. |
| AC09 | Expiry, invoice date and break boundary coincide: accepted policy determines one consistent balance. |
| AC10 | Coach absence/academy closure preserves the applicable entitlement and sends accurate calendar updates. |
| AC11 | Concurrent progression/transfer checks capacity; no duplicate spendable balance or unintended loss of original placement. |
| AC12 | Attendance correction updates money/service effects and concerns with history and without duplicate make-up. |
| AC13 | Graduation/withdrawal ends only intended future obligations; historical sports records remain correctly linked. |
| AC14 | Guardian revocation, branch transfer and coach reassignment remove obsolete private access. |
| AC15 | Birthday consent withdrawal removes future reminders; public QR contains no contacts, DOB, fees or private notes. |

Before launch, settle actual D02–D09 plan settings and review synthetic calculations against representative monthly/package enrolments. The platform model is already configurable; do not reopen the user's confirmed choice of both plan types or import sample balances into real student records.


## Implementation evidence — 11 November 2026

This document remains the full target lifecycle, including unimplemented financial, guardian, break, progression and operational case flows. A connected local increment now implements demo batch requests/seat approval, explicit court-backed class occurrences, roster-based attendance, private class leave/review and coach skill assessments. See `NET_Z_Academy_Build_Status.md` for exact coverage and executed tests. Demo approval does not grant paid training credit; old date-based attendance is retained separately and is not silently converted into occurrence attendance. None of the illustrative fees or consumption/break formulas above were adopted. The remaining AC01–AC15 contract tests are not all satisfied by this increment.

# NET Z — Academy privacy, absence and break policy research

Reviewed: 16 September 2026. Status: external evidence and proposed development requirements; not adopted legal terms or executed software tests.

## 1. Findings and evidence limits

There is no uniform policy across the academies reviewed. Missing one class, requesting a replacement lesson, pausing an enrolment, withdrawing permanently and an academy cancelling training are different events. NET Z must represent them separately.

Sources below are academy-published pages or documents. Some were accessible through indexed page text when direct retrieval timed out. This review establishes what is published, not how staff handle every exception or how their software works. Overseas policies are comparison material, not Indian legal templates. Applicable requirements for NET Z's final customer terms still need validation before launch.

## 2. Published absence and break examples

| Academy | Published treatment | Boundary for NET Z |
|---|---|---|
| Dipankar's Badminton Academy, India | Notify the coach before an absence; missed classes receive neither fee adjustment nor make-up sessions. Paid fees are described as non-refundable. | This FAQ does not establish a long-break freeze entitlement. Do not interpret silence as proof that no exceptions exist. [Official FAQ](https://dipankarbadmintonacademy.com/faqs/) |
| Australian Badminton Academy | Up to two make-up lessons per term; request through the student portal at least 24 hours ahead. Credits expire at term end, cannot move between students, and late cancellations require a medical certificate to avoid forfeiture. | These are make-up rules, not a published multi-week fee freeze. [Official terms](https://www.aba08.com.au/terms) |
| Divine Badminton Academy, Singapore | Make-ups may be arranged with one week's advance notice, a medical certificate or a valid reason. Otherwise fees remain chargeable. Withdrawal requires notice in the preceding month. | Keep absence eligibility separate from permanent withdrawal. [Official FAQ](https://www.divinebadmintonacademy.com/faq) |
| Star Badminton Academy / Star Sport Academies, UAE | The make-up request page permits two freeze requests per academic year, advance approval, and same-day/next-day documented medical requests. Make-ups depend on capacity and must occur in the same term. | Its general terms describe the two freezes specifically for travel and set a different make-up deadline: the current invoice due date. Do not merge these pages into one definitive rule without clarification. Neither page fully explains the freeze balance calculation. [Request policy](https://staracademybadminton.com/request-makeup-class/), [general terms](https://staracademybadminton.com/terms-and-conditions/) |
| Sonic Badminton Academy, USA | Pausing or cancelling requires at least ten days' notice before the next month; later notice leaves the upcoming month's billing in place. Medical make-ups may be available, but missed sessions receive no monetary adjustment. | A pause notice is documented; maximum pause length, package expiry and retained seats are not established by this FAQ. [Official website FAQ](https://sonicbadmintonacademy.com/) |
| Jones Badminton Academy, UK | Its June 2026 policy normally provides no compensation for student absences. Withdrawal requires 30 days' written notice with fees payable during that period. Academy cancellations may receive a replacement, credit or alternative coaching at its discretion. | This explicitly distinguishes student absence from provider cancellation. It is not evidence of a student fee-freeze policy. [Membership, Payments and Refund Policy](https://www.jonesbadmintonacademy.co.uk/_files/ugd/190630_482009cdab0844988ce9505832fe7c9d.pdf) |

Star also publishes an older parent-information PDF headed 2022 describing a four-week freeze. Because of its age and the differing current pages, this review does not treat four weeks as a verified current limit. [Older parent information](https://staracademybadminton.com/STAR_BADMINTON_ACADEMY_Profile.pdf)

## 3. Published privacy examples

| Academy | Useful published provisions | Limits / NET Z implication |
|---|---|---|
| Australian Badminton Academy | Parent/guardian involvement in collecting children's information; authorised, need-based staff/provider access; marketing unsubscribe while essential enrolment messages may continue; access/correction requests; deletion or de-identification when information is no longer required. | Its promotional-image approach accommodates written opt-out requests where practical. NET Z should instead implement separate affirmative promotional-media consent. [Privacy policy](https://www.aba08.com.au/privacy) |
| Evolve Badminton Academy, Malta | Describes purposes and recipients, limits access to people with a business need, sets purpose-based retention, and offers requests for access, correction, erasure and withdrawal of consent. | These are published provisions in its jurisdiction; NET Z needs its own applicable policy and actual request-handling workflow. [Privacy policy](https://evolvebadmintonacademy.com/privacy-policy/) |
| Michael's Badminton Academy, Malaysia | Describes confidential handling with specified affiliate/service-provider disclosures, retention while justified, destruction when no longer needed, and potential international transfers. | A broad affiliate clause must not become automatic access for every NET Z partner academy. Restrict each organisation to authorised records and purposes. [Privacy policy](https://www.mba101badminton.com/privacy-policy/) |

No public policy is proof that a site's technical security has been audited. This research did not test these academies' systems. A general privacy statement also does not settle private chat, live-score publication, QR verification or cross-branch access for NET Z.

## 4. Confirmed NET Z decisions — unchanged

- Approved breaks at owned academies freeze eligible unused training and release the batch seat. Returning students need an available seat; there is no automatic cash refund.
- Monthly plans and session packages are both supported. Exact calculations belong to the accepted plan version; no universal competitor formula has been verified.
- Approved leave and cancelled classes do not count towards the three-consecutive-absence follow-up or the 30-day/three-expected-class inactivity review. Staff confirm enrolment status changes.
- Birthday reminders are staff-only, require adult/guardian consent and expose neither age nor year of birth.
- Public player views and community chat do not expose account phone numbers, email addresses or DOB. Coach feedback is private.
- Independent partners may publish their own permitted academy plan terms, subject to platform controls and agreements.

## 5. Proposed break handling for development

These details are recommendations, not newly approved policy values.

1. **Request:** student/guardian chooses dates and a reason category. The app shows the applicable notice period, limits, financial effect and seat release before submission. A coach can recommend; an authorised academy administrator approves or rejects with a recorded reason.
2. **Approval:** record the policy version, approval time, effective dates, eligible unused balance, expiry treatment and seat release date. Future-dated leave must not release today's seat early.
3. **Monthly plans:** explicitly define whether eligible unused training produces a future credit or shifted paid-through date, and how future invoices behave. These models cannot be silently mixed. Previously paid money must reconcile with invoices and entitlements.
4. **Session packages:** preserve eligible unused units; define validity extension and whether expiry stops during a break. Never restore a session already attended or otherwise consumed without an authorised correction.
5. **Return:** show available batches or a waitlist. Decide what happens to protected balance/expiry when the academy cannot offer a place. Reaching the planned return date must not create an unapproved payment charge or attendance absence.
6. **Ordinary absence:** apply the accepted no-show/make-up terms. Notification alone does not grant a multi-week freeze. Approved ordinary leave and approved financial freeze should have separate recorded effects.
7. **Academy cancellation:** proposed treatment is no absence penalty or package consumption, with a replacement or appropriate credit/refund under published terms. Do not copy a blanket no-compensation clause without deciding how undelivered training is reconciled.
8. **Exceptions:** medical emergencies, exams, partial-month leave, extensions, overlapping requests, branch transfers and withdrawal during a break need explicit outcomes and an audit trail. Ask for minimum evidence; avoid collecting full medical or travel histories by default.

Required setup values still open: minimum/maximum break, advance notice, annual count/day limit, medical exception, monthly calculation, package expiry, future invoicing, make-up cap/deadline and withdrawal treatment. The comparator numbers above are examples, not selected NET Z defaults.

## 6. Proposed privacy controls for development

- Keep required service data separate from optional marketing, promotional photos/video and birthday permissions. Private coaching recordings require their own purpose, access and retention rules.
- Record guardian authority, purpose, notice version, consent time and withdrawal. Refusing promotional use should not block ordinary training.
- Enforce access on the server for the organisation, branch, role and assigned batch. A commerce administrator or unrelated partner must not inherit academy medical/attendance access.
- Limit break evidence to designated reviewers. A coach can receive a relevant participation restriction without the full supporting document. Record an evidence-deletion schedule separately from the durable approval/audit record.
- Public QR checks should reveal only the necessary credential validity/status. Public competition eligibility can show a category without revealing DOB or age evidence.
- Define retention separately for invoices, attendance, coaching media, chat, reports, consent and uploaded evidence. Graduation/inactivity is neither immediate deletion of every record nor permission to retain everything forever.
- Provide access/correction/deletion request handling, identity checks and documented exceptions. Define how retained verified sporting results relate to a deleted or anonymised public profile.
- Ensure birthdays disappear from future reminders after consent withdrawal; include exports, notifications and calendar feeds in access checks.
- Explain any authorised moderation access to chat. Prevent automatic contact disclosure; separately settle handling of contact details voluntarily typed into a message.

## 7. Acceptance scenarios to add — not yet executed

| Scenario | Required outcome / remaining decision |
|---|---|
| Approved break overlaps already marked absence | Recalculate eligible follow-up triggers and entitlements once, preserving correction history. |
| Duplicate or overlapping approvals | No duplicate credit, expiry extension or seat release. |
| Future break begins next week | Current classes remain valid until its effective date. |
| Monthly invoice falls inside the break | Apply the accepted future-invoice rule; reconcile credit and balance without charging twice. |
| Package expires during the break | Apply the agreed extension rule; never silently discard protected units. |
| Return date arrives but all batches are full | No promised seat; waitlist and entitlement treatment must follow the published policy. |
| Academy cancels a make-up lesson | Do not mark student absent; preserve/restore the appropriate entitlement according to policy. |
| Staff loses branch access | Private records, old media links and exports remain protected after role removal. |
| Guardian withdraws promotional consent | Stop future authorised promotion and process existing controlled media under the agreed withdrawal procedure. |
| Unrelated partner opens student/QR/chat link | No private contacts, DOB, fee ledger or medical evidence exposed. |

## 8. Planning references

This research informs D04 (breaks), D07 (make-ups/cancellations), D15 (chat) and D16 (privacy/media) in `NET_Z_Open_Discussions_and_Gap_Audit.md`. It does not close those decisions, amend existing financial promises, implement production behaviour or establish a passed test result.

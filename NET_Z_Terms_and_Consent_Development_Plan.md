# NET Z — Terms acceptance and consent development plan

16 September 2026. Proposed development specification; not final customer-facing legal text. No new fee, refund, freeze limit or automatic-debit authority is approved by this document.

## 1. Acceptance points

| Action | What the user sees and accepts |
|---|---|
| Create account | Platform Terms of Use: account responsibilities, permitted use, community conduct, service roles, complaints and account closure. Provide a clear Privacy Notice explaining data use; acknowledging a notice is not blanket permission for every optional use. |
| Book a court | Applicable venue/booking terms, supplier identity, date/time, total price, cancellation/reschedule deadlines, deductions, no-show rules and closure remedies before payment. |
| Enrol at an academy or change plan | Academy/branch and plan-specific fees, entitlement, attendance, leave, break/freeze, released seat, return capacity, make-ups, expiry, withdrawal and refunds. Guardian acts for a minor through verified authority. |
| Request a break or reschedule | Show the concrete dates, fees/credit/expiry and capacity consequences under the accepted policy before confirmation. This is not a back door for changing existing terms. |
| Host/join a community game | Conduct, hosting responsibilities, cancellation/participant rules, chat visibility, reporting and authorised moderation. Paid participation needs its later financial terms. |
| Enter a tournament | Category/eligibility and evidence, scoring/ranking rules, entry fee, withdrawal, disputes and public result fields. Guardian flow for juniors; unrelated promotional media stays optional. |
| Purchase/rent equipment | Seller/branch, price and fulfilment, delivery/collection, returns/warranty; rental period, availability, deposit if applicable, inspection, damage/loss and late return conditions. |
| Become partner/admin/coach/official | Role-specific access/confidentiality and business agreements, including permitted data use and appointment scope. These are separate from ordinary consumer registration. |

Display only applicable additional terms, at the time they matter. Existing policies remain accessible under Profile → Policies & Consents and on the relevant booking/enrolment/order. Browsing public listings should not require checking unrelated purchase or academy terms.

## 2. Contract agreement versus optional consent

- Use an explicit unchecked agreement control for required terms, with readable links and important commercial terms visible before payment. Google/Apple sign-in is not evidence of acceptance of NET Z terms.
- Present privacy information at the relevant collection point. Record specific consent where the chosen processing requires it; do not turn a Privacy Notice acknowledgement into universal marketing/media permission.
- Keep promotional communication, promotional photo/video use and staff-only birthday reminders separate, optional and off by default. Birthday year/age remains hidden. Refusal does not block ordinary training or booking.
- Define private coaching media separately from public promotion. Record purpose, audience and retention. Guardian authority and consent need a real verification workflow, not an unverified checkbox alone.
- Withdrawal of optional consent stops future processing for that purpose and triggers the applicable removal workflow. Account closure, contractual obligations, retained financial records and sporting-result handling are separate decisions.
- Monthly invoice recurrence does not create a payment mandate. Any future automatic debit requires a distinct authorised provider flow and clear amount/frequency/cancellation information.

## 3. Policy management and records

Proposed authority: Super Admin publishes platform policy versions; authorised academy/venue management publishes scoped commercial policies within platform constraints. Retail administrators operate within published commerce policies. Exact policy-publishing delegation and final legal approver belong in the action-level permission matrix.

Each policy version stores type, owner/scope, version ID, language, effective date, immutable text/snapshot and status (draft/published/retired). Published versions cannot be overwritten or silently backdated. Retire old versions without destroying evidence needed for existing agreements.

Acceptance stores the authenticated accepting account, represented student/guardian relationship where applicable, policy version IDs, transaction/enrolment reference, timestamp and the action used to agree. Record only necessary supporting metadata; do not collect device fingerprints by default. Optional consent additionally stores purpose, grant/withdrawal time and notice version.

Server checks enforce required acceptance. A client-side tick alone cannot authorise checkout. Bind the accepted policy version to the quoted transaction; if relevant terms change before completion, show the new terms and obtain confirmation rather than charging under unseen terms. Policy failure must prevent the affected new commitment and preserve access to existing receipts/support.

Material changes require clear notification and renewed acceptance where appropriate before new affected commitments. Historical bookings/enrolments retain their agreed snapshot. Do not automatically rewrite their refund entitlement. Decide treatment for users declining new terms without confiscating existing balances or silently deleting their accounts.

## 4. Acceptance tests to implement

1. Checkout without required server-recorded acceptance fails before payment initiation.
2. Duplicate taps/retries create one transaction and consistent acceptance evidence.
3. New policy published during checkout triggers version review without an unexpected charge.
4. A guardian accepts for the correct linked child; unrelated adults cannot do so.
5. Declining optional marketing/photos/birthdays still allows ordinary permitted services.
6. Withdrawing birthday consent removes future staff reminders and applicable calendar outputs.
7. A refund dispute can retrieve the exact accepted venue/plan version and price.
8. A branch admin cannot edit platform terms or another partner's policies/acceptance records.
9. Published policy edits create a new version; historical snapshots remain intact.
10. Monthly-plan acceptance does not activate automatic debit.

These are planned tests, not executed results.

## 5. Evidence and outstanding publication inputs

Playo publishes platform [Terms of Use](https://playo.co/terms) and a separate [Cancellation and Refund Policy](https://playo.co/cancellation-refund) directing users to the relevant merchant policy before purchase. This supports layered policy presentation; it does not establish NET Z's exact legal wording or prove Playo's current app implementation.

Before final customer publication, settle NET Z's legal/business identity, service supplier and payment recipient, support/grievance contacts, operating jurisdiction, actual commercial values, applicable privacy/consumer requirements and effective dates with qualified local review. The development work can proceed using versioned draft policies clearly excluded from live customer commitments. Do not copy competitor liability waivers or treat all policy acknowledgement as consent.

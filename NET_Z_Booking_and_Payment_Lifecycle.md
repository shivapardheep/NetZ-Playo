# NET Z — Booking and payment lifecycle

**3 October 2026 implementation addendum:** the local connected adapter now provides single-hour quotes with price/terms snapshots, temporary holds, owner-only resume/release, server-controlled expiry, exact-version acceptance and atomic demo confirmation. Accepted terms are retrievable from account bookings; staff see scoped holds. See `platform/BOOKING_CHECKOUT.md` and `NET_Z_Connected_Build_Status.md`. This supplies partial local evidence for BP01/BP11/BP15; the financial/provider and full production lifecycle below remain unimplemented. Fixture time limits are not adopted commercial policies.

16 September 2026. Development specification, not implemented behaviour or executed tests. Preserves existing venue-specific booking decisions; new operational defaults below are proposals. Read alongside the permissions matrix and execution plan §11/§16.

## 1. Non-negotiable outcomes

- A physical court cannot have overlapping active holds/confirmed allocations, including academy, tournament, maintenance and reception allocations. A published calendar is not the authority for sale.
- Booking, payment, refund and settlement have separate states. Money received does not automatically mean a court is confirmed. A cancelled booking can have a refund still processing.
- Prices, currency, supplier, selected intervals, policy versions and acceptance are recorded before payment. Existing commitments do not change when an administrator changes tomorrow's prices/policies.
- Repeated requests, callbacks and jobs have one business effect. A failed notification must not cancel a valid booking or cause another charge.
- Private account fields are excluded from public/game views. Support gets scoped case access; venue staff see only necessary operational information.

## 2. Customer journey and confirmation

| Stage | Customer experience | Required system action |
|---|---|---|
| Discover | Search venue, date, court and available times | Availability is indicative until the server secures the request. |
| Quote | Itemised court charges, any fees/taxes, total, venue policy and cancellation/reschedule terms | Calculate on server; version quote and terms. One-venue checkout remains a proposed initial simplification. |
| Temporary hold | Selected intervals protected with a visible expiry countdown | Secure the entire requested set or explain failure; do not silently drop a slot. Court timezone shown; server time controls deadlines. |
| Accept and pay | User confirms applicable terms and pays through the chosen provider | Create a unique payment attempt linked to the held order. No privileged secrets/raw card data in the client. |
| Verify | Show payment processing if final evidence has not arrived | Validate provider identity/signature where applicable, reference, amount, currency and authoritative status. Browser return/screenshot is not proof. |
| Confirm | Booking reference, venue/court, exact start/end, receipt and applicable policy | In one protected transition, consume the valid hold and confirm allocations; save delivery jobs with the change. |
| Attend | Show booking details/check-in credential | Staff validates current booking and assigned branch; reusable screenshots do not bypass cancelled/used status. |
| Complete | Past booking and appropriate review option | Completion is distinct from cancellation/no-show; retain financial/policy history. |

Temporary holds are proposed to begin before payment, for a configured duration. Refreshing the page must not extend them indefinitely. Limit hold abuse per account/session/resource using reviewed limits; final values remain D10.

## 3. Separate state models

| Record | States / meanings |
|---|---|
| Court allocation | Held → confirmed → released; also held → expired. Expiry is tied to the exact hold/version, never a later allocation. Completed bookings retain historical allocation records. |
| Booking line | Pending confirmation → confirmed → checked in → completed; confirmed → cancelled or no-show under rules. Expired/failed unconfirmed lines are not completed sales. Multi-line order status is derived from its lines. |
| Payment attempt | Created → pending/authorised → captured, or verified failed/voided. Unknown is a reconciliation condition, not proof of failure. Exact provider mapping is validated during integration. |
| Refund operation | Requested → approved/rejected → submitted → processing → succeeded or failed/requires review. Timeout creates unknown/pending investigation, not permission to send another refund blindly. |
| Reschedule operation | Requested → replacement held → difference pending, if any → committed; otherwise failed/expired. Only a successful commit changes the actual booking. |
| Settlement | Not eligible → eligible/payable → submitted → paid, with failed/held/reversed/adjustment handling. Actual provider arrangement and payment recipient remain D12. |

The same resource cannot be cancelled, moved and checked in concurrently without conflict checks. Every mutation verifies the current version and permitted state. A stale request must return the current outcome rather than apply a second change.

## 4. Failure and recovery rules

| Situation | Customer sees | Recovery/owner |
|---|---|---|
| Another person takes the slot before the hold | Slot unavailable; selection retained for alternatives | No payment initiated for the failed selection. |
| Customer closes the app after paying | On return, existing booking/payment status | Retrieve/reconcile the existing attempt; never immediately ask to pay again. |
| Payment status unknown | Payment being checked; clear support reference | Payments worker queries/reconciles provider status. Finance/support owns overdue cases. |
| Verified payment failure, hold still valid | Payment failed; retry may be offered | New attempt allowed only after prior outcome is resolved under provider capabilities; no duplicate allocation. |
| Hold expires while payment is pending | Booking not confirmed; payment may still be processing | Release only that hold. Record a durable recovery case and reconcile any later success. |
| Captured payment arrives after lost hold | Payment received but booking unconfirmed; recovery/refund status | Proposed safe default: refund/void as appropriate; no automatic reacquisition or different slot. Alternative requires customer acceptance. Never take another customer's court. |
| Two attempts unexpectedly capture | One booking, extra payment being refunded | Keep both provider references; one allocation, explicit excess-payment refund/reconciliation. |
| Callback duplicated or arrives out of order | No duplicate ticket or balance change | Durable event/payment identifiers and legal state transitions; a stale pending event cannot overwrite captured evidence. |
| Confirmation notification fails | Booking remains confirmed in app | Retry notification independently; staff can retrieve the booking. |
| Provider succeeds but database update fails | Processing until recovered | Reconcile provider transactions against durable attempt references. Do not lose the payment or assume zero funds because local confirmation failed. |
| Refund submission times out | Refund status being checked | Check provider operation before retry; stable operation reference prevents double repayment. |
| Payment is later disputed/reversed | Case-specific status and support contact | Preserve booking/service evidence; handle finance dispute without silently deleting attendance/history or cancelling completed service. |

Network timeouts are ambiguous outcomes. Jobs and operator dashboards need retry counts, last evidence, due time and an owner. A monetary case is not closed until provider and NET Z records reconcile.

## 5. Cancellation and refunds

1. Fetch the accepted policy, eligible lines, service time and server time. Present refundable court amount, deductions, any retained disclosed convenience fee and resulting total. No fee amount is invented here.
2. User confirms the exact cancellation. Commit cancellation and release eligible allocations with a durable refund obligation/job. Booking cancellation must not depend on an external refund call completing inside a database transaction.
3. Refund worker submits the approved amount against the original payment source/provider transaction, recording status and reference. Do not label money as returned before provider confirmation.
4. Retrying cannot cancel again or refund twice. Total successful plus pending/reserved refunds cannot exceed the eligible captured balance after adjustments. Concurrent refund requests must reserve the remaining refundable amount safely.
5. If refund fails, the booking stays cancelled and the money obligation remains open. Finance/support resolves it; customers can view status and contact support.

Ordinary customer cancellations retain any disclosed convenience fee under the previously selected model; its amount is unset. Venue-caused cancellation, interrupted service and exceptional refunds need separate D11 rules and must not inherit this retention automatically. Original-source failure requires a reviewed recovery procedure; support cannot redirect funds based only on an unverified message. Refund timing must come from NET Z's actual provider arrangement, not a competitor's published estimate.

Multi-slot cancellation applies to eligible selected lines only; unaffected lines remain confirmed. Allocation of discounts, fees and taxes across partial refunds must be configured before that feature accepts paid orders. No-show does not automatically release a live interval for resale: grace period and operational reassignment require an explicit rule.

## 6. Rescheduling without losing the original booking

Existing decisions: same venue, sport and total duration; exact cutoff/count permitted by the accepted policy. Successful customer rescheduling removes ordinary self-service cancellation. Failed attempts do not consume that right or the success allowance.

1. Validate eligibility and show replacement intervals, price difference, fee/refund treatment and resulting terms.
2. Hold the replacement while keeping the original confirmed. Handle overlapping old/new intervals using one controlled replacement operation; do not bypass conflicts with other customers.
3. Collect any required additional amount. Pending/failed difference payment leaves the original intact. If the replacement hold is lost, reconcile/refund a late difference payment without moving the booking silently.
4. Commit the booking version change, replacement allocations, release of old allocations and any refund obligation together. Record the successful-reschedule rule and preserve old snapshots/history.
5. A lower-price move can be confirmed while its refund is processing. Notify customer and venue; update calendar/hosted-game links. A game's participants must receive the new time, not retain stale calendar details.

Provider-caused relocation and support exceptions are different operations from ordinary customer reschedule; retain reason, customer agreement where required and separate authority. They must not accidentally remove customer rights by reusing the wrong operation type.

## 7. Reception, closures and later rentals

- Reception uses the same allocation engine. A manual cash receipt requires authorised staff and a unique reconciled receipt; it is never a fabricated online-provider success. Whether pay-at-venue bookings are offered remains a product decision; do not enable unpaid long-term holds implicitly.
- A closure identifies affected bookings, training and tournaments; an authorised operator handles each service's replacement/credit/refund under its accepted terms. Do not just delete inventory rows. Closed intervals reject new sales.
- In the later rental release, recommend only available items at the selected venue and interval, including quantity/size/condition and turnaround buffers. Revalidate and hold rental availability at checkout; recommendations are not stock guarantees.
- Rental unavailability must produce a clear choice to remove/replace the accessory or abandon the proposed purchase, with a fresh accepted total. Do not silently charge a dropped item. A reschedule rechecks rental availability and charges/refunds separately. Deposits are separately tracked from revenue; rules remain L07.
- Retail fulfilment and paid participant games remain separate later-module workflows. Booking P1 does not activate ecommerce or host payouts simply because finance primitives exist.

## 8. Operator dashboard and evidence

Proposed queues: paid-but-unconfirmed, payment unknown, excess capture, refund failed/overdue, closure resolution, reschedule exception, unmatched settlement and suspected duplicate/reversal. Each case stores branch/supplier, linked transaction, amount, evidence, owner, next action and audit history. Permissions restrict viewing and financial action separately; high-risk manual adjustments require approved authority.

Reconcile captured payments to fulfilled bookings, refund obligations, actual refunds, fees and provider/partner settlements. Provider deductions and platform revenue are different entries. A partner already paid does not erase a valid customer refund obligation; recovery/reversal policy remains D12. Never edit balances directly to conceal a mismatch.

## 9. Acceptance scenarios — planned, not executed

| ID | Required result |
|---|---|
| BP01 | Two apps plus reception compete for one interval: at most one confirmed allocation. |
| BP02 | Multi-slot hold fails on one line: no silent partial purchase or payment. |
| BP03 | App closes after capture: reopen shows the same confirmed/reconciling transaction. |
| BP04 | Capture arrives after expired hold and resale: later customer keeps court; first payment enters recovery/refund. |
| BP05 | Duplicate/out-of-order callbacks: one ledger effect and no state regression. |
| BP06 | Cancellation races reschedule/check-in: one legal outcome, no stranded money or duplicate allocation. |
| BP07 | Two refunds race for the remaining balance: total refund obligations stay within refundable funds. |
| BP08 | Refund call times out: reconcile existing operation rather than submit duplicate repayment. |
| BP09 | Reschedule extra payment fails/arrives late: original booking survives; excess funds reconciled. |
| BP10 | Lower-priced reschedule succeeds: new slot confirmed, difference refund independently tracked. |
| BP11 | Venue edits policy after purchase: prior accepted terms still determine that transaction. |
| BP12 | Database/worker/notification failure: replay/reconciliation recovers one outcome with audit. |
| BP13 | Cross-branch request/payment reference tampering: denied; amount/currency/reference mismatches quarantined. |
| BP14 | Partial cancellation: correct original line/discount/fee allocation; unaffected bookings preserved. |
| BP15 | Old expiry job runs after a newer allocation: newer hold/booking unaffected. |
| BP16 | Later rental last unit/time buffer contested: no overbooking; reschedule revalidates stock. |

Record implementation/test evidence against execution §16 before live payment activation. D10–D12 still require actual hold duration, slot/advance-booking settings, cancellation/reschedule limits, fee/refund formulas, payment recipient/provider readiness, settlement rules and provider-supported processing estimates. No new numerical customer terms are adopted by this document.

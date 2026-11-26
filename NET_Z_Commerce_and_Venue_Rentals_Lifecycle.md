# NET Z — Retail commerce and venue rentals

16 September 2026. Phase P3 development specification; not implemented or tested functionality. Preserves user-confirmed ownership and fulfilment choices. New operating defaults are proposals. L06/L07 business values remain open.

## 1. Ownership and stock boundaries

| Area | Authority | Boundary |
|---|---|---|
| Retail administrator appointment | Platform Super Admin only | E-commerce Admin cannot appoint another E-commerce Admin. |
| Retail products, descriptions, variants, prices and offers | Explicit E-commerce Admin | Venue staff cannot edit retail catalogue; Super Admin also needs this operational role to edit it. |
| Retail stock/orders | E-commerce Admin within scope; delegated fulfilment tasks | Packing/handover access does not grant price editing or unrestricted customer exports. |
| Rental listings, rates, sizes, stock and availability | Venue Admin for assigned venue | No other venue's rental edits and no retail catalogue permission. E-commerce Admin needs a separate venue role to edit rentals. |
| Customer order/booking | Customer or authorised guardian/payer relationship | Own transactions only; junior purchase authority must be defined before enabling junior checkout. |

Retail stock is quantity at a fulfilment location; rentals are serviceable assets/pools committed for time intervals. They cannot spend the same physical unit twice. Record any authorised conversion between sale/rental stock as a traceable transfer, after checking future promises. Rental-only listings need not create a retail product. Same model name does not imply shared price or inventory.

Consumables such as new socks or shuttlecocks are proposed sale items; reusable rackets/shoes may be rented where the venue offers them and manages condition/hygiene. The user-requested accessory recommendations should show the appropriate Buy or Rent action, not imply every product is reusable. Actual catalogue and permitted rental types remain L07.

## 2. Retail lifecycle — collection and home delivery at launch

Browse → choose variant/quantity → choose collection branch or delivery address → validate fulfilment/stock → accept itemised price and terms → stock hold/payment → confirmed order → pack → collect/dispatch → handover/deliver → eligible return/refund.

| Stage | Required behaviour |
|---|---|
| Catalogue | Accurate images/description, size/variant, price, availability and fulfilment options. Unsupported combinations cannot be purchased. |
| Stock | Available-to-sell derives from recorded sellable units less active holds/confirmed commitments; damaged, quarantined or in-transit stock is not immediately available. |
| Fulfilment choice | Collection and home delivery both launch. Validate location/branch and serviceable delivery area; no assumed nationwide delivery. Show shipping charge/estimate before payment. |
| Quote | Seller identity, item lines, discounts, tax/fees where applicable, delivery and total; accepted return/cancellation terms and policy version. No hidden add-ons. |
| Hold/payment | Secure requested stock before charging; verified provider evidence and one order effect on retries. Lost/expired stock with a late payment enters recovery/refund, not a false order confirmation. |
| Order confirmation | Persistent reference, purchased variants, fulfilment method, accepted policy and financial status. Notification failure does not erase the order. |
| Collection | Staff marks ready after physical picking. Verify authorised recipient using suitable handover evidence; record who/when/which lines were handed over. |
| Delivery | Pack, create shipment/tracking reference, hand to carrier, display actual status. Printing a label is not proof of dispatch. |
| Completion | Record collection or delivery evidence. Delivery dispute remains reviewable; a courier status alone must not silently resolve a customer's complaint. |

One seller and fulfilment branch per order is a proposed launch simplification, not confirmed. Finalise before implementing multi-seller payments or promising split deliveries. Keep seller/location explicit regardless. Prepaid is proposed initially; cash-on-delivery, carrier, shipping rates/zones and commercial arrangements remain open. A delivery address change after payment requires serviceability/cost review and customer agreement; no silent extra charge.

## 3. Keep states separate

| Record | Representative states |
|---|---|
| Retail order/line | Awaiting payment, confirmed, cancelled, completed; derive partial outcomes from individual lines. |
| Fulfilment | Unallocated, picking, ready for collection, collected; or packed, handed to carrier, in transit, delivered, delivery exception, return-to-origin. |
| Retail stock | Sellable, held/committed, dispatched/handed over, returned pending inspection, quarantined/damaged; no double subtraction for a hold becoming committed. |
| Payment/refund | Reuse verified payment and independently tracked refund states from the booking lifecycle; not a single order-paid flag. |
| Return case | Requested, eligibility review, approved/rejected, item in transit/received, inspected, resolved. Refund completion is separate. |
| Rental reservation | Held, confirmed, handed out, overdue, returned awaiting inspection, completed or cancelled; late return is not automatic availability. |
| Rental asset | Serviceable, checked out, cleaning, inspection/quarantine, repair, lost/retired; historical assignments remain. |
| Deposit | Required/collected or authorised if supported, eligible for release, adjustment under review, partly/fully refunded or failed release. Actual provider mechanism remains unselected. |

External callbacks and stock jobs must have stable references and one effect. Protect transitions against simultaneous packing/cancellation, duplicate collection scans, reordered carrier updates and refund retries.

## 4. Cancellation, delivery problems and returns

- Before handover/dispatch, permitted cancellation atomically prevents further fulfilment and creates the eligible refund obligation. If dispatch wins the race, apply the published after-dispatch process, not a false cancellation success.
- Failed delivery, rejected delivery and uncollected orders need timers, notices, owner and published redelivery/storage/return/refund terms. Do not automatically confiscate funds or resell goods still committed to an unresolved order.
- Return eligibility is evaluated by line and accepted policy, with separate handling for wrong, damaged, defective and change-of-mind cases. Evidence collection is proportionate and private. Return window, shipping costs, warranty and hygiene exclusions remain L06; do not invent blanket non-returnability.
- Returned items first enter inspection/quarantine. Restock only after verified condition; a refund does not prove an item is sellable. Exchange requires stock reservation and a linked replacement/adjustment, not editing original order history.
- Allocate discounts/charges fairly according to the published calculation before partial refunds. Prevent successful plus pending refunds exceeding eligible captured funds. Refund original source where applicable; unknown provider outcomes require reconciliation before retry.
- Keep seller/customer settlement obligations separate. Partner settlement does not erase an accepted refund obligation; commissions, reversals and recovery need approved terms.

## 5. Rental recommendation and reservation

During court booking, consider selected venue, applicable court, start/end, requested quantity/size and preparation/return buffers. Recommend an item only when sufficient serviceable capacity is free throughout the entire buffered interval, after active holds and existing reservations. Another branch's stock cannot satisfy this check.

Recompute when the selection changes. Hide unavailable items from recommendations; if none qualify, omit the rental section. Venue staff still see unavailable stock for repair/maintenance. Recommendations are optional and do not reserve inventory until checkout.

Example only: a venue has three serviceable rackets, two already committed during the requested interval. At most one additional racket can be offered for that interval, subject to holds and buffers. A separate racket under repair does not increase available capacity. These quantities are examples, not pilot inventory.

Reserve court and selected local rentals as one customer-reviewed package. If any accessory becomes unavailable, show the conflict and offer remove/change/cancel before confirming an altered total. Do not silently substitute size/model or turn a rental into a sale. Coordinate holds and durable payment allocations so failure cannot leave an unnoticed paid accessory with no court booking.

Itemise court, rental charge, any refundable deposit, purchases, shipping and fees. Retail delivery should be a linked commerce order with its own fulfilment lifecycle, so a delayed parcel cannot silently cancel a court booking. If a future checkout pays several linked orders together, explicitly define payment allocation and partial-failure recovery before enabling it.

## 6. Handover, return, condition and deposits

1. Verify current booking/rental and recipient. Assign physical asset identifiers where used, or decrement the appropriate serviceable pool through a controlled handover.
2. Record initial condition, quantity, agreed return time and disclosed charges. Keep condition photos free of unnecessary people/identity details and access-restricted.
3. On return, record actual time and condition; move stock into inspection/cleaning. Only serviceable inspected stock returns to availability.
4. Deposit, if adopted, is recorded separately from rental revenue. A deposit payment/authorisation is not permission for arbitrary future charges; select a provider-supported collection/release method and disclose it.
5. Damage/loss claims require evidence, disclosed terms, customer notification, authorised review and a dispute path. Any deduction or additional payment requires the permitted process; do not silently charge a stored card.
6. Refund/release the eligible deposit with visible status. Track partial deductions, pending disputes and release failure separately from the completed court booking.

Late return/damage must immediately stop new promises from unavailable assets and identify future affected reservations. A confirmed reservation does not justify hiding physical damage. Staff offers a suitable accepted replacement or applies refund/remedy terms; never quietly cancel the next customer's court. Exact buffers, deposits, fees and approval limits remain L07/D13.

## 7. Court changes and staff operations

| Trigger | Required handling |
|---|---|
| Customer reschedules court | Recheck rental interval/size/quantity; keep original commitments until agreed replacement commits. Reconcile price/deposit differences explicitly. |
| Customer cancels court | Show effects on linked rentals and each purchase. A dispatched retail parcel is not automatically cancelled. Rental cancellation terms are not assumed identical to court terms. |
| Venue closes | Identify impacted court/rental/pickup commitments and fulfilment staff availability; apply the relevant policy separately for each line. |
| Rental stock damaged or lost | Record truth immediately, remove availability and create future-shortage cases; preserve promised reservation history. |
| Branch stock transfer | Authorised dispatch/receipt with in-transit state; stock not simultaneously offered at both locations. Check outstanding sales/rentals first. |
| Routine quantity correction | Reconcile physical count, audit reason and preview impacted commitments; no arbitrary balance edits. |

Proposed staff queues: paid without allocated stock, picking shortage, uncollected order, delivery exception, return inspection, refund failure, overdue rental, asset repair, future rental shortage and deposit dispute. Each has owner, next action and history. Financial approvals and catalogue permissions remain distinct from physical handover tasks.

## 8. Privacy and quality controls

Delivery details are visible only to authorised order fulfilment staff and the necessary carrier, not other players, unrelated venue staff or public profiles. Explain fulfilment data use in the privacy notice; hiding a phone number from other players is not a promise that a delivery provider never needs contact information. Minimise fields, secure exports and retain records under the agreed schedule.

Prevent public media or order URLs from exposing addresses or phone numbers. Verify support requests before changing recipients, addresses or payment instructions. Staff role removal revokes order/rental access. Supplier credentials and callback validation belong in the same security/recovery programme as booking payments.

Planned tests, not executed:

| ID | Required outcome |
|---|---|
| EC01 | Only explicitly assigned E-commerce Admin edits retail catalogue/prices; venue role edits its local rentals only. |
| EC02 | Two buyers compete for final variant: at most one stock commitment. |
| EC03 | Duplicate payment/expired hold with late capture produces one valid order or reconciled recovery. |
| EC04 | Unserviceable address or changed shipping price is resolved before charging unseen costs. |
| EC05 | Packing/dispatch races cancellation: one legal state and correct financial outcome. |
| EC06 | Duplicate collection scan/carrier callback cannot hand over twice or regress a terminal state. |
| EC07 | Failed delivery/uncollected order reaches an owned resolution under published terms. |
| EC08 | Partial return/refund allocates discounts and cannot over-refund; damaged stock not automatically restocked. |
| EC09 | Rental availability checks full interval, holds, buffers, sizes and branch; stockouts omitted. |
| EC10 | Last rental unit lost during checkout requires new customer choice before altered payment/confirmation. |
| EC11 | Late return or damage blocks new offers and flags future reservations for staff resolution. |
| EC12 | Court reschedule preserves original until replacement court/rental commitments succeed. |
| EC13 | Court cancellation after retail dispatch does not cancel the parcel silently. |
| EC14 | Deposit dispute/release timeout reconciles without duplicate refund or unauthorised charge. |
| EC15 | Retail/rental transfer cannot sell and rent the same unit or count stock in two branches. |
| EC16 | Delivery addresses, condition photos and orders remain inaccessible to unrelated accounts/staff. |

Before commerce launch, resolve L06/L07 seller model, fulfilment structure, carrier/zones/rates, return/warranty terms, permitted rental catalogue, sizes/buffers, deposits, overdue/damage treatment and exception powers. Both collection and delivery and the confirmed admin boundaries remain unchanged. P3 planning does not activate these features in P1.

# NET Z — Foundation data and operation contracts

**Local implementation note, 3 October 2026:** `platform/` implements a separate `/api` development adapter with SQLite, one-hour quote/hold checkout, saved demo policy acceptance, restart recovery and no payments. See `platform/BOOKING_CHECKOUT.md`. This is partial local evidence, not fulfilment of the production quote/hold/provider `/v1` contracts below. Do not mark M1 complete from its local tests; see `NET_Z_Connected_Build_Status.md`.

16 September 2026. Proposed engineering contract for the first complete booking milestone, covering FND, SCH, FIN, QA-01 and BKG-01. No database, API, seed data, provider integration or executed tests are created by this document. Existing lifecycle specifications own business policy; production values and provider/account decisions remain open.

## 1. First implementation boundary

Use the authorised fictional branch fixtures. Protect an academy interval; allow a different public interval to be held; accept a server-priced quote and policies; verify sandbox payment; issue one booking visible to customer and assigned venue staff. Demonstrate denial of overlapping reservations, duplicate financial effects and unrelated-organisation access. Later modules reuse these foundations but are not implemented by this milestone.

Stable player/account identity is distinct from organisation membership. Branches belong to organisations. Independent affiliations grant explicit scopes without merging ownership. An academy and venue using the same physical court share one court identity and allocation system. Onboarding needs duplicate-resource review; merely assigning different IDs cannot justify double-selling one physical court.

## 2. Logical records and relationships

| Record | Required fields/references | Invariant |
|---|---|---|
| Account / private identity / public profile | Stable id, authentication-subject reference, status/version; separate contact/DOB and approved display fields | Public responses use an allowlist; no raw private record sent to a client merely hidden in the interface. |
| GuardianLink | Guardian, student, verification, permitted purposes, effective/revocation dates | Pending/disputed links do not imply access. D14 owns verification policy. |
| Organisation / Branch / Court | Owner references, timezone, status, authorised operators, physical resource identity | Tenant/branch relationships are validated; no independent academy inventory for the same court. |
| RoleGrant / AffiliationGrant | Subject/parties, action set, resource scope, grantor, effective/expiry/revocation and version | Permission to act is separate from permission to delegate; default deny. |
| PolicyVersion / PriceRuleVersion | Type/scope, immutable version, effective dates, publication status and content/parameters | Published history is not overwritten; live publication requires complete policies. |
| Quote / QuoteLine | Owner, supplier, selected court intervals, versioned pricing/policies, amount/currency, expiry | Server-derived itemised amounts; a quote does not reserve a court. |
| BookingOrder / BookingLine | Owner, accepted quote snapshot, supplier, each court/interval, status and version | Lines stay traceable for partial outcomes; no silent dropped selection. |
| Hold / Allocation | Hold/order or occurrence source, court, buffered interval, held/confirmed/released state, expiry and version | Active conflicting allocations prohibited across every source. |
| CalendarSeries / Occurrence | Recurrence/timezone; actual date/start/end, coach/court/batch, status/version | Dated occurrences own reservations and later attendance; a template is not proof a class occurred. |
| PolicyAcceptance / Consent | Actor, represented subject/guardian authority, order/purpose, version, server timestamp, grant/withdrawal | Contract acceptance is separate from optional birthday/media/marketing consent. |
| PaymentAttempt | Order/payer, provider account/environment, amount/currency, provider references, status, operation key | Verify reference/amount/currency; separate live/sandbox; browser return is not payment proof. |
| MoneyEntry / PaymentAllocation | Source attempt/refund, affected lines, amount/currency, operation reference | One effect per source, reconciled allocations, no unexplained direct balance edit. |
| BookingTicket | Booking reference, current status, check-in token reference | Source booking controls validity; check-in token differs from public credential token. |
| RefundObligation / RefundAttempt | Captured source, eligible lines/policy, approved amount, provider operation, status/version | Pending plus successful refunds cannot exceed eligible funds. |
| IdempotentOperation | Actor/scope/command/key, canonical input hash, state, safe result reference | Same key/input reuses outcome; changed input conflicts; replay still requires current access. |
| ProviderEventInbox | Provider/account/environment, event id/digest, verification and processing status, receipt time | Duplicate events have one business effect; sensitive payloads restricted and retained only under policy. |
| AuditEvent / DeliveryJob / RecoveryCase | Actor/service, scoped source/version, action/reason, permitted audience, owner/status | Business change and durable follow-up intent commit together; avoid secrets/private payloads in logs. |

These are logical records, not final database migrations. Opaque IDs never replace authorisation. Money uses integer minor units and explicit currency; rounding/discount allocation must be deterministic. Foreign references must be checked against actual ownership and authorised sharing.

## 3. Common operation contract

- Proposed route version is `/v1`. Actor identity comes from a verified session, never caller-supplied `actor_id`. Selected workspace is context, not proof of authority.
- Each private command verifies active action grant, resource ownership/relationship and allowed workflow state. Read/list/search/export/media/live access uses the same boundaries with field-level filtering.
- Writes carry an operation key; edits include expected resource version. Scope deduplication to actor, command and relevant resource/tenant. Another user's matching key cannot expose a response.
- Same key and same canonical input returns the existing outcome. Same key with changed input produces `IDEMPOTENCY_CONFLICT`. Pending work returns its operation reference, not a second provider call. Replays recheck authorisation before revealing private results.
- Inputs carry selections and accepted version references, not trusted prices, roles or payment-success claims. Responses include resource version, server time, operation reference and safe status.
- Proposed error vocabulary: `UNAUTHENTICATED`, `FORBIDDEN`, `RESOURCE_UNAVAILABLE`, `SLOT_UNAVAILABLE`, `QUOTE_EXPIRED`, `HOLD_EXPIRED`, `POLICY_REVIEW_REQUIRED`, `VERSION_CONFLICT`, `PAYMENT_PENDING`, `PAYMENT_REQUIRES_REVIEW`, `IDEMPOTENCY_CONFLICT`. Do not disclose unrelated private resource existence or represent unknown payment as verified failure.
- Bound request sizes, retries and creation of holds/attempts. Define idempotency-record retention; durable financial uniqueness must not depend solely on an expiring cache.

## 4. Proposed first-slice commands

| Operation / indicative route | Request and authority | Output / critical behaviour |
|---|---|---|
| `GET /v1/me/workspaces` | Authenticated account | Current allowed workspaces/actions only. |
| `POST /v1/organisations/{id}/role-grants` | Authorised grantor, recipient, delegable template/scope/effective dates | Audited grant/invitation; reject escalation or overbroad delegation. |
| `POST /v1/branches/{id}/courts` | Authorised resource administrator; physical identity/location | Court after scope/duplicate review; not permission to claim unrelated real property. |
| `POST /v1/branches/{id}/occurrences` | Authorised scheduler; time, batch, coach/courts | Occurrence and required allocations together, or conflict with no partially confirmed session. |
| `GET /v1/branches/{branchId}/availability` | Published venue branch/date/filter | Indicative intervals/timezone/freshness; no private reasons or participants behind occupied slots. |
| `POST /v1/booking-quotes` | Selected courts/intervals, permitted offer reference | Server price, supplier, policy versions and expiry. No payment or reservation yet. |
| `POST /v1/booking-holds` | Authenticated purchaser, quote/version, operation key | Pending order/hold and server expiry; secure entire requested selection or clearly fail. |
| `POST /v1/booking-orders/{id}/acceptances` | Owner/verified authority; exact policy versions | Acceptance bound to quote/order; optional consent recorded separately. |
| `POST /v1/booking-orders/{id}/payment-attempts` | Owner, valid held order, required acceptance and operation key | Provider-approved client checkout data and attempt id; prior unknown attempts require reconciliation. |
| `POST /v1/payment-events/{provider}` | Provider-verifiable event/account/environment | Durable verified event, then one business application. Verification failure cannot mark money paid. |
| `GET /v1/booking-orders/{id}` | Owner/verified representative or scoped staff | Canonical order/payment/refund outcome with role-specific fields; used after app reopen. |
| Internal `ReconcilePaymentAttempt` | Restricted worker or scoped finance case | Query correct provider reference and use the same state-transition handler; no public mark-success override. |
| `GET /v1/branches/{id}/booking-operations` | Scoped venue staff | Operational ticket/court/time and necessary customer fields, no unrelated academy/medical details. |
| `POST /v1/bookings/{id}/check-ins` | Authorised staff, correct branch/time, valid token, operation key | One recorded check-in; cancelled/expired/wrong-branch tokens rejected. |

Final API schemas must define validation, transport status, pagination and response fields explicitly. Cancellation/reschedule/refund extend these primitives in BKG-02; never expose a generic unrestricted `PATCH status=...` for financial or booking states.

## 5. Atomicity, expiry and recovery

**Acquire hold:** validate quote/version/expiry and venue eligibility; coordinate requested resources in stable order; expire eligible stale holds safely; create order/allocations/audit together. Define half-open intervals and explicit changeover buffers. Server time controls expiry. The database strategy must enforce overlaps even under concurrency; do not rely on cache checks or a time-sensitive index predicate alone to make stale holds disappear.

**Start provider payment:** persist intent and a stable provider-operation reference before external creation. A database transaction cannot make the remote payment network atomic. On creation timeout, reconcile/reuse the reference before retry. Actual provider idempotency/query support is a FIN-01 requirement to verify, not an assumed capability.

**Capture and confirm:** preserve verified capture once. In a protected booking/hold transition, confirm only if that same unexpired hold still owns inventory and order is eligible; save delivery intent alongside confirmation. Otherwise retain the payment and create an explicit recovery/refund obligation. A capture timestamp never authorises taking someone else's court. Proposed default after lost hold is refund/void recovery without automatic reacquisition.

**Expire hold:** check exact hold/version and current state. If confirmation already won, expiry does nothing. Release only the still-held allocations from that hold, never a newer booking. Repeated jobs have no extra effect.

**Notify:** consume committed delivery intent, rechecking source state and recipient access. Failed delivery cannot undo booking or payment. External delivery may duplicate despite one logical message; do not promise exactly-once push/SMS.

**Reconcile:** detect captured funds without completed local outcomes and pending attempts/refunds without final evidence. Use the same controlled transition handlers; preserve history and assign unresolved cases. Never repair a mismatch by hiding it in a balance edit.

Valid quotes/accepted orders retain their snapshots. If expiry or an authorised blocking change invalidates checkout before commitment, stop payment initiation, show revised quote/terms and obtain acceptance. Do not silently reprice an order or rewrite committed obligations during processing.

## 6. Synthetic milestone fixture

Use DEMO-B01 Rajajinagar and three courts, with the other fictional branches as recorded in the tracker. A separate synthetic partner supplies isolation-test identities, not a fifth confirmed pilot branch. No real contacts, DOB, credentials or locations are asserted.

For an explicitly selected future test date in Asia/Kolkata, protect DEMO-B01-C01 from 18:00–19:00 for an academy occurrence. Configure zero changeover buffer for the simple adjacency case; quote 19:00–20:00 to a synthetic adult. A sandbox-only amount supplied by the fixture is not a production price.

Expected journey: protected class rejects overlapping public hold; adjacent interval can be held; a competing overlap loses; accepted policy plus verified sandbox capture gives one ticket visible to customer and scoped staff. Repeat with nonzero buffer to verify adjacent-slot restriction and unrelated partner staff to verify denial. A simulator run is labelled simulation; it is not provider integration evidence.

## 7. Contract acceptance and engineering handoff

| Check | Required M1 evidence |
|---|---|
| Access/fields | Customer/staff/partner denial and public response-field assertions. |
| Allocation | Concurrent hold and expiry/capture race tests on the actual database enforcement. |
| Price/policy | Server totals, deterministic allocation, expired-quote rejection and snapshot retrieval. |
| Retry | Same-key replay, changed-input conflict, revoked permission on replay and provider-timeout recovery. |
| Payment | Verified account/environment mapping, duplicate/out-of-order events, late capture and reconciliation. |
| Shared journey | Android/iOS/web and staff retrieve the same source booking after restart and notification failure. |

Technical lead converts these contracts into schema migrations and a machine-readable API specification; QA maps tests to EV-01/02/03 and existing BP cases. Pin technology/provider choices after compatibility review. Named owners, D10/D12/D14 values, provider readiness and team capacity still affect implementation estimates. No delivery date, actual API availability or passing test is established here.

Subsequent artifact status: `specs/m1/` now contains draft SQL, an OpenAPI 3.1.1 subset and the first work package. Its separate `validation-report.json` records structural/parser checks only. The narrower M1 endpoints cover adult one-slot booking; provider bootstrap/webhook and guardian APIs remain unfinished. The logical contracts above remain the wider target, not a claim that every listed endpoint exists in the subset. No application/database execution is established by those checks.

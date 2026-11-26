# Local court checkout

3 October 2026. This implements the quote/hold portion of the booking specification in the existing local SQLite adapter. It does not implement the full `/v1` contract, real payments or production policy publication.

## Customer flow

Select a court and time → Review reservation → Hold this court → accept the displayed terms → Confirm demo reservation. Active holds appear in the account's Bookings and Calendar views and can be resumed after closing the app. The server remains authoritative for expiry and confirmation. Venue staff see active holds only within their assigned branches. Accepted terms remain available on the saved booking.

The version `local-court-demo-v1` is a synthetic fixture: three-minute quote, five-minute hold, one hour per reservation, INR, no money collected and no real venue admission. Hold expiry is capped at the court start time. At most three active checkouts per account are allowed in this development adapter. These values are **not approved commercial terms**. Real venue policies, multi-slot checkout, fees, supplier identity, payment/provider recovery, rescheduling and refunds remain unfinished.

## API

All routes require a valid personal session. POST quote, hold and confirmation require an `Idempotency-Key`; a replay with different input conflicts. The release operation is inherently idempotent. Private reads and replays check the actor's ownership.

| Route | Input / result |
|---|---|
| `POST /api/booking-quotes` | `venue_id`, `court`, `date`, `hour`; returns server price, currency, exact policy snapshot, expiry and server time. Does not allocate inventory. |
| `POST /api/booking-holds` | `quote_id`; atomically allocates the court or rejects a conflict. Returns hold id/status/deadline and original quote. A quote can have only one hold. |
| `GET /api/booking-holds/:id` | Owner-only canonical status, original quote and current server time. |
| `POST /api/booking-holds/:id/release` | Empty object; releases only that hold's allocation. A confirmed hold cannot be released through this route. |
| `POST /api/bookings` | `hold_id`, `accepted: true`, exact `policy_version`; turns that still-valid allocation into one `demo_reserved` booking. The earlier direct venue/time request is no longer accepted. |
| `GET /api/account` | Own active `holds`; saved bookings include original `terms` where a quote was accepted. Older demo bookings have `terms: null`; no retrospective acceptance is fabricated. |
| `GET /api/admin/overview` | `holds` limited to venue/super-admin branch authority. No customer email/photo is added to this list. |

Quote amount/policy text are immutable snapshots; later venue price changes do not rewrite a quote or booking. Confirmation and policy acceptance commit together. The shared `allocations` uniqueness constraint protects court/hour inventory against booking, academy and maintenance conflicts. A confirmed hold cannot create another booking even with a new retry key.

Expired allocations are reclaimed before API operations and on server startup. There is no background expiry worker yet. Reclamation removes only `kind='hold'` rows still owned by the expired hold id, so an old retry cannot remove a replacement booking. A late request cannot confirm an expired/released hold. Browser countdowns are informational and cannot extend server ownership.

## Persistence and evidence

`db.mjs` adds `booking_quotes`, `booking_holds`, `booking_acceptances` and an expiry index through repeatable additive schema creation. Existing accounts/bookings are preserved. This is a local upgrade, not a versioned production/PostgreSQL migration framework.

Eight new HTTP/SQLite integration tests cover snapshots and server pricing, court competition and ownership, retry/acceptance, expiry and old-allocation safety, quote-versus-hold deadlines, release/confirm races, scoped staff visibility/maintenance and database restart recovery. They complement the existing thirteen platform tests. Flutter tests cover responsive quote/hold layouts, accepted terms, stable retry keys, release/expiry, logout privacy, resume from activity and the checkout review image. Full results are recorded in `../NET_Z_Connected_Build_Status.md`.

These checks provide local evidence for parts of BP01/BP11/BP15. They do not establish paid capture/refund recovery, a distributed inventory lock or a production M1 release.

# NET Z — Playo reference feature plan

15 September 2026 · Scope expansion requested by the user · Planning, not implementation

16 September academy-plan evidence update: [Playo's trainer portal](https://playo.co/trainer/portal-enquiry?openExternal=true) documents customisable monthly/quarterly/half-yearly plans. Its [coaching payment FAQ](https://playo.freshdesk.com/support/solutions/articles/1070000107723-where-do-i-find-payment-options-to-pay-for-coaching-), modified 6 February 2025, describes enquiries with trainer-handled payments. No universal monthly billing anchor or missed-coaching-session deduction was verified. NET Z retains integrated academy billing and implements configurable per-plan policies as recorded in development execution plan §13; this is an adaptation, not a claim about private Playo billing internals.

## 1. Decision and evidence boundary

The user requested Playo-style booking, venues and the wider Playo feature set. NET Z therefore includes the publicly identified feature families below in its product scope. This expands the earlier booking-only comparison. It does not replace NET Z's academy, privacy, tournament, commerce or role requirements.

Evidence is from official public product, customer-support and partner-support pages reviewed on 15 September 2026. “Documented” means a public source describes the capability; it does not establish that every country, venue, account or app version has it. No authenticated customer journey, partner console, payment or private backend was inspected. This inventory is a traceable public-reference baseline, not a claim of exhaustive feature parity.

NET Z uses its own name, original supplied logo, interface and implementation. Feature behaviour is the reference; product names such as Playpals, Karma and GameTime are not NET Z branding decisions.

The earlier host-pays-first-release decision remains the initial launch boundary. Paid participation is now a required later capability, replacing its earlier merely optional status. A new P1E community extension is proposed after the core booking pilot; it does not silently replace the academy-first priority or commit a delivery date. Retail and rentals remain P3 unless the user explicitly changes that priority.

## 2. Feature coverage and delivery assignment

P1B = booking/calendar; P1C = academy/community; P1E = expanded community after the core pilot; P2 = competition; P3 = commerce/rentals; P4 = services/growth; P5 = advanced integrations. These are work packages, not promised dates. The NET Z requirement column defines our proposed implementation and is not a claim about Playo internals.

| ID | Publicly described reference capability | NET Z requirement | Package |
|---|---|---|---|
| PR-01 | Location and sport discovery [S1] | Manual city selection as well as optional device location; configurable sport catalogue, badminton first | P1B; other sports staged |
| PR-02 | Venue filters and profiles [S1] | Search/filter by applicable facility properties, price and availability; photos, amenities, directions and rules | P1B |
| PR-03 | Available court/time booking [S1] | Shared resource availability, checkout hold, itemised price, confirmed ticket and recovery after app closure | P1B |
| PR-04 | Multiple-day booking cart [S2] | Several dated slots at one venue in one checkout; individual reservation and cancellation records | P1B |
| PR-05 | Cancellation, refunds and rescheduling [S3] | Apply operating review §10, including policy snapshots and refund preview | P1B |
| PR-06 | Venue review/feedback feature [S4] | Eligible customer review, moderation/reporting and traceable venue response; no personal contacts in public text | P1C |
| PR-07 | Partner listing and onboarding [S5] | Application, ownership review, scoped staff invitation, policy setup, payment readiness and publication approval | P1B |
| PR-08 | Slot blocks and special-hour prices [S6] | Assigned venue calendar, price schedules, maintenance conflicts and change history | P1B |
| PR-09 | Online/offline booking logs [S6] | One inventory for web, mobile and reception; separate source and payment verification | P1B |
| PR-10 | Earnings, payouts and reports [S6] | Collection/refund/commission/settlement views, scoped exports and reconciliation queue | P1B–P1C |
| PR-11 | Controlled staff roles [S6] | Venue group/branch scopes; receptionist and finance permissions; revoke access across devices | P1A–P1B |
| PR-12 | Member-only facilities [S7] | Membership eligibility checked at checkout; private inventory cannot leak through public availability | P1B–P1C |
| PR-13 | Memberships and prepaid packages [S5] | Basic memberships first; later separate credit balances, expiry, redemption, reversal and branch acceptance rules | P1C / P4 |
| PR-14 | Offers, loyalty and vouchers [S5] | Scoped offers plus later NET Z reward ledger; promotions do not rewrite paid booking prices | P1C / P4 |
| PR-15 | Rentals and service add-ons [S5] | Branch accessory stock and time-based availability; later official/marker service availability | P3 / P4 |
| PR-16 | Billing and receipt printing [S5] | Downloadable receipts/invoices; printer-compatible layouts, supplier identity and retained corrections | P1B–P1C |
| PR-17 | Alerts and event registration [S5] | In-app notifications with permitted delivery channels; online/staff registration and payment-state tracking | P1C / P2 |
| PR-18 | Public/private hosting and co-hosts [S8] | Visibility choice, capacity, join requests, co-host appointment/revocation and scoped game management | P1C |
| PR-19 | Create activity before booking a venue [S8] | Draft/unbooked game state; proposed venue visibly unconfirmed; eligible host/co-host may later book | P1C |
| PR-20 | Join request and participant conversations [S9] | Host acceptance for ordinary games; accepted-member chat, exit, removal, reporting and access revocation | P1C |
| PR-21 | Pay & Join confirmation after payment [S9] | Paid seat inventory, member checkout, payment recovery and host financial account | P1E |
| PR-22 | Paid-participation cancellation rules [S10] | Separate participant refunds from the court booking and host settlement | P1E |
| PR-23 | Platform-organised games [S1, S11] | NET Z-operated sessions with an assigned host, paid capacity, clear equipment inclusions and incident support | P1E |
| PR-24 | Player discovery and connections [S4] | Opt-in adult discovery by approximate area/level, connection requests and block/report; private children excluded | P1E |
| PR-25 | Groups/squads [S4] | Public/private group membership, roles, conversation moderation and linked games | P1E |
| PR-26 | Player ratings [S12] | Community skill ratings and their evidence kept separate from certified match statistics and academy assessments | P1E |
| PR-27 | Activity history [S4] | Upcoming/past games and participation history with corrections and privacy controls | P1C |
| PR-28 | Goals, streaks and activity leaderboards [S1] | Separate participation measures; publish clear counting and anti-abuse rules before launch | P4 |
| PR-29 | Trainer discovery [S13] | Coach/service profile, enquiry and qualification review; academy enrolment retains NET Z's fuller workflow | P1C / P4 |
| PR-30 | Trainer/academy enquiries [S14] | In-app enquiry and explicit service status; NET Z academy fees remain integrated as already requested | P1C |
| PR-31 | Events, tournament participation [S15] | Event listing/registration plus NET Z's separate umpiring, live scoring and verified annual rankings | P2 |
| PR-32 | Corporate sports and vouchers [S15] | Corporate enquiries first; later invoiced programmes, participant limits and redemption controls | P1C / P4 |
| PR-33 | Health/activity integrations described in product guide [S1] | Discovery item: verify current supported integrations, data permissions and purpose before implementation | P5 |
| PR-34 | Partner settlement statements [S16] | Contract-configured payout cycle, deduction breakdown and exceptions; provider validation before promising dates | P1B–P1C |

PR-33 is marketing-described and needs deeper current validation. Recurring-booking language also appears in the product guide; the multi-day cart is specifically supported by S2. NET Z will implement explicit dated selections first, not silently create an automatically renewing charge. Advanced recurrence requires its own limits, payment consent and conflict policy.

## 3. Changes to the previously mapped journeys

### Multi-slot booking

Select venue → add dated court slots → review all lines → hold every requested slot → pay → confirm each reservation → one order summary with separate tickets.

Proposed initial constraint: one venue and currency per cart. If a selected slot is lost before payment, identify it and let the customer revise the cart. Never charge the original full amount while silently dropping a line. Each slot owns its accepted policy and allocated discount/fee amounts. Cancellation of one eligible slot leaves the others intact and calculates only that line's permitted refund. Repeated order submissions cannot duplicate any line.

### Hosting before a court is reserved

Create game → choose public/invite-only and intended time/place → accept interest → host or authorised co-host books → attach confirmed reservation → notify participants.

An intended venue pin does not reserve a court. Show “Court not booked” prominently until a real reservation is attached. For NET Z's initial paid-game design, do not collect participant money until the court is confirmed. A co-host may manage attendance without automatically gaining access to the original payer's receipts, refunds or account. Only the actual payer or explicitly authorised booking operator can change the booking.

### Paid participation

Game with confirmed court → participant selects seat → short seat hold → payment verification → confirmed participation → accepted-member chat → attendance → financial completion.

A game seat and a court reservation are different inventory records. Host payment for the court does not mean participant fees were collected, and cancelling the game does not automatically refund a non-cancellable court. Track participant collections, refunds, platform charges and any host amount separately. Unfilled seats must not generate invented payments or an implied reimbursement guarantee.

Adopt the directly documented Playo-style exception: when a paid-game host cancels the game or removes a paid participant, refund that participant's collected gross amount including convenience fee [S10]. Ordinary participant withdrawal needs a published policy; S10 does not settle every withdrawal case. Host earnings destination, availability date, limits, payout verification and disputes remain implementation/business decisions; the reviewed public sources do not verify a complete host-settlement formula. Do not label a host balance withdrawable until that model is supported.

### NET Z-organised sessions

Organiser secures court → assigns host and capacity → states included equipment and skill level → publishes seats → collects participation → runs session → handles incidents/refunds.

Use NET Z branding for this service. The Playo reference distinguishes customer withdrawal from organiser cancellation: its GameTime article allows withdrawal two hours before the activity with slot-price refund but retained convenience fee; platform cancellation refunds both [S10]. Use this as the selected reference behaviour for NET Z-organised sessions, with the exact cutoff boundary and late/no-show handling made explicit in published terms before activation. It is not the universal court-booking cancellation deadline.

An organised-game feature requires people to run it. Document host no-show, too few players, equipment problems, venue closure and substitute-host responsibilities before using “guaranteed” language. Courts cannot be taken from protected academy sessions to fulfil that promise.

### Three distinct player measures

1. Community skill rating: peer/self-reported, used to help match suitable games.
2. Activity record: attended games, streaks and participation goals.
3. Tournament record: verified scores, results and finishing-position points under the user's confirmed calendar-year rules.

Peer ratings never award tournament points or approve an academy promotion. Playo describes a 90/10 recent/older rating weighting, with repeated-rater handling [S12]; this is reference material, not sufficient to specify every rating edge case. NET Z needs an explicit versioned calculation, duplicate-rater policy, abuse checks and appeal process before exposing a numeric rating. Private coaching feedback stays separate from all public ratings.

## 4. NET Z requirements retained

- One account and scoped workspaces across mobile and web. Playo publicly describes a separate Partner App; NET Z can provide comparable operator workflows through its requested role switch and responsive staff workspace.
- Super Admin appointments, academy group/branch affiliations and strict E-commerce Admin control remain as agreed. A venue permission never grants retail editing rights.
- Staff-only consented birthdays, dated batches, attendance follow-up, inactive-enrolment review, frozen training with released seats, progression approval, credentials and QR verification remain part of the academy design.
- Public users cannot obtain account phone, email or DOB. Adult discovery is opt-in; children remain guardian-managed. In-app chat still requires membership checks and moderation rules.
- Tournament finishing-position points, equal event weights, all eligible results in the calendar year and individual doubles rankings remain confirmed. Numerical points and tie policies remain open.
- Branch rental stockout hiding, complete time-interval stock checks, pickup/return and separate retail home delivery remain required.
- Customer booking, academy allocation, walk-in, maintenance and tournament reservations use one court inventory. Public references to Playo do not establish our implementation correctness.

## 5. Implementation gates and new acceptance scenarios

The 68-screen first-release map remains a baseline. New cart, co-host and unbooked-game states must be added to its existing contracts. P1E introduces additional screen families and must be counted before estimation; no complete revised screen count is claimed here.

| Scenario | Required NET Z outcome |
|---|---|
| One slot in a multi-day cart becomes unavailable | Show the affected line; no silent partial fulfilment at the original price |
| One slot is cancelled from a confirmed multi-slot order | Retain other tickets; allocate fees/discounts and refund without duplication |
| Host proposes a venue without a reservation | No court inventory consumed; game clearly unconfirmed |
| Co-host removed while managing a game | New actions denied; original payment ownership unaffected |
| Two people buy the last game seat | At most one confirmed seat; any excess collection reconciled/refunded |
| Paid host removes a participant | Full participant refund under the selected exception; seat/chat changes audited |
| Host cancels a game with a non-refundable court | Participant refunds and host court liability remain separate |
| Organised session loses its assigned host | Operations case, substitute or cancellation; no false attendance confirmation |
| Unrelated user submits a venue/peer rating | Reject if not eligible under the final participation/review policy |
| User tries to rate repeatedly through duplicate identities | Flag or reject under identity and rating integrity rules |
| Membership expires between discovery and checkout | Recheck entitlement; explain unavailable member price/access before charge |
| Credit redemption and refund messages repeat | One effective ledger movement; original tender allocation preserved |
| Staff exports another branch's report | Access denied even if a hidden URL or saved link is used |
| Public search attempts to locate a child | No searchable child profile or private calendar returned |
| A health integration is unavailable or permission is denied | Core booking and academy functions continue without that integration |

Before P1E activation, finish participant payment/refund/host-settlement specifications and run provider sandbox plus operations rehearsals. Before P3/P4 financial products, finish rental and prepaid-credit ledgers. No claimed error-free guarantee follows from this plan; release evidence must come from executed tests and an observed pilot.

## 6. Official source register

- S1 — [Playo product guide](https://blog.playo.co/playo-a-complete-guide-into-how-to-use-it-2020/). Broad product description; some integration/recurrence claims need direct current validation.
- S2 — [Multi-day bookings](https://playo.freshdesk.com/support/solutions/articles/1070000107624-can-i-make-bookings-for-multiple-days-in-one-transaction-).
- S3 — [Cancellation/refund policy](https://playo.co/cancellation-refund), with specific support sources in operating review §10.
- S4 — [Customer knowledge base](https://playo.freshdesk.com/support/solutions). Confirms feature families; individual edge behaviour is not inferred solely from article titles.
- S5 — [List your business](https://playo.co/list-business). Public merchant capability overview.
- S6 — [Partner console](https://playo-partner.freshdesk.com/support/solutions/articles/1070000137391-what-is-the-playo-partner-console-). Public operations overview, not a private-console inspection.
- S7 — [Member-only facilities](https://playo-partner.freshdesk.com/support/solutions/articles/1070000137969-does-playo-also-work-with-member-s-only-facilities-).
- S8 — [Hosting a match](https://playo.freshdesk.com/support/solutions/articles/1070000107582-how-does-hosting-a-match-work-).
- S9 — [Joining an activity](https://playo.freshdesk.com/support/solutions/articles/1070000107590-how-to-join-an-activity-).
- S10 — [Pay & Join and GameTime cancellation](https://playo.freshdesk.com/support/solutions/articles/1070000140932-cancellation-policies-for-pay-join-gametime-activity-), modified 7 September per the current page.
- S11 — [GameTime support](https://playo.freshdesk.com/support/solutions/folders/1070000463958).
- S12 — [Overall player rating](https://playo.freshdesk.com/support/solutions/articles/1070000107657-how-is-the-overall-rating-calculated-).
- S13 — [Trainer support](https://playo.freshdesk.com/support/solutions/folders/1070000464023).
- S14 — [Coaching payment guidance](https://playo.freshdesk.com/support/solutions/articles/1070000107723-where-do-i-find-payment-options-to-pay-for-coaching-). The reviewed article says trainers handle payments directly; it does not establish a complete academy fee-management system.
- S15 — [Playo about](https://playo.co/about) and [What is Playo](https://playo.freshdesk.com/support/solutions/articles/1070000107561-what-is-playo-). Corporate, trainer and event discovery descriptions do not prove full live-umpiring or academy administration features.
- S16 — [Partner settlements](https://playo-partner.freshdesk.com/support/solutions/articles/1070000136933-how-will-i-get-my-settlements-at-what-frequency-does-a-partner-get-payments-through-playo-). Published partner-cycle example; NET Z's contract/provider arrangement determines its actual schedule and charges.

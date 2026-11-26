# NET Z — operating rules and scenario review

11 September 2026 · Companion to master plan revision 3

## 1. Status and authority

This document formalises the user's clarified rules for centrally managed e-commerce, venue rentals, student lifecycle, and tournament age categories. It is an example-based specification review. The scenarios below were walked through against the proposed rules; they have **not** been executed against an application. No production data or historical operational dataset was available for statistical back-testing. Software verification remains required before release.

The [master platform plan](<C:/Users/admin/OneDrive/Documents/ChatGPT/Net Z 1/NET_Z_Master_Platform_Plan.md>) remains the full scope and release baseline. This companion adds operating detail rather than replacing booking, calendar, privacy, tournament, fulfilment, and financial requirements already recorded there.

Confirmed decisions:

1. Only Super Admin appoints or removes E-commerce Admins.
2. Only the E-commerce Admin role creates/edits retail products, descriptions, variants, sale prices, and offers within its assigned scope.
3. Venue admins manage rental accessories, rental rates, sizes, quantities, and condition only for their assigned venues. Venue authority does not grant retail editing.
4. Rental recommendations exclude items unavailable at the selected venue/time for the requested duration and quantity.
5. Three consecutive missed classes create a staff follow-up task. Approved leave and cancelled sessions are excluded.
6. Coach recommends a student's next training level; academy admin approves.
7. Earlier choices remain: guardian-managed children; staff-only consented birthdays; pickup and home delivery at commerce launch; new verified player results with historical import later.
8. For the user's own academy branches, an approved break freezes eligible unused training entitlement and releases the batch seat. Return depends on available capacity. Independent partners may publish their own policy.
9. Flag an active enrolment after 30 days without attendance and at least three expected classes in that period, excluding approved leave, pauses, closures, and periods without scheduled classes. Staff must confirm any enrolment-status change.
10. The first NET Z competitive ranking uses points for tournament finishing position from all eligible approved results in the current calendar year. All approved tournaments use the same points table at launch, without event-tier weighting. Academy progression and skill ratings remain separate. Exact point values, tie-breaking, and eligibility parameters remain to be agreed.
11. Doubles rankings rank each player individually while preserving pair match history. A partner change retains the player's individual doubles history. No fixed-pair annual ranking is included in this initial choice.

The 30-day inactivity-review threshold and expected-class condition are confirmed. They create a review flag, not automatic deactivation.

## 2. Retail and rental responsibilities

| Action | Super Admin | E-commerce Admin | Venue Admin | Fulfilment staff |
|---|---|---|---|---|
| Appoint/remove E-commerce Admin | Yes | No | No | No |
| Govern store policy, access and oversight | Yes | Within granted operational scope | No | No |
| Add/edit retail products or sale prices | Only with an explicit E-commerce Admin role | Yes, within assigned scope | Only with a separately assigned E-commerce Admin role | No |
| Adjust retail stock / manage orders | Oversight; operational role required for edits | Within scope | No implied permission | Narrow stock/fulfilment actions only if assigned |
| Add/edit local rental listings and rates | Oversight; venue role required for routine edits | Only with a separately assigned venue role | Assigned venues only | No price/listing edits |
| Record rental handover/return | Oversight | No implied permission | Assigned venues | If assigned rental fulfilment permission |
| Edit another venue's rental inventory | No implicit operational bypass | No | Only if explicitly assigned that venue | No |

One person may hold several roles, but the workspace and authorising role must be visible and recorded. Imports, bulk changes, API calls, and background jobs follow the same restrictions. E-commerce Admin cannot appoint another E-commerce Admin. Role removal takes effect in subsequent requests and jobs, not just after the next login.

Keep the records distinct:

- **Retail product:** model, description, variants, sale price, sellable stock, fulfilment rules.
- **Venue rental listing:** local equipment/model, rental rate, deposit terms if applicable, sizes, time availability, asset condition and local stock.
- A local rental can optionally reference a retail model, but changing a sale price cannot change a rental rate. Recording rental damage cannot silently reduce retail sellable stock. A rental-only accessory need not become a store product.
- Separate retail revenue, rental revenue, refundable deposits, court revenue, and their approved fees/commissions in reporting and reconciliation.

## 3. Rental recommendations and booking integrity

### Customer flow

Select venue/court → select date/time/duration → show available optional rentals → choose size/quantity → review itemised amount → hold court and rental capacity → payment → verified confirmation → branch handover → return/inspection.

Availability means sufficient free, serviceable capacity across the **entire requested interval**, including any preparation and return buffer, after overlapping confirmed commitments and active holds. Avoid double-counting a checked-out unit already represented by its reservation. Asset-based and pooled stock need consistent calculations.

The venue is the inventory owner. Courts can share a venue pool, with optional court applicability restrictions. Another venue's stock cannot be recommended as available locally. A selected quantity of two needs two available units of the selected variant for the full period.

Recommendations omit unavailable items and sizes. If nothing is eligible, omit the rental suggestions section. Admin inventory views still show stockouts and maintenance items. If an item was already selected before availability changed, identify that unavailable line explicitly and obtain a revised selection; silently hiding it in the basket would conceal a change to the purchase.

Recalculate after changing time, duration, venue, relevant court, size, or quantity. Revalidate when creating a hold and when handling payment confirmation. A recommendation is a current view, not a stock guarantee until its reservation is secured.

### Worked stock example

Synthetic venue A has two rackets, R1 and R2. R2 is under repair. R1 is reserved from 18:00–19:00 with a 15-minute preparation/return buffer after that booking.

- A new 18:30–19:30 booking has no available racket: do not recommend it.
- A new 19:00–20:00 booking also overlaps the buffer: do not recommend it.
- A 19:15–20:15 request may show one racket if all other conditions and commitments permit it; a request for two cannot be fulfilled.
- Shoes size UK8 with one free unit can be offered for quantity one. Size UK9 with zero free units must not appear as available.
- If two customers attempt to reserve the last eligible UK8 unit, exactly one hold succeeds. The other receives an updated choice before payment confirmation.

Those times and stock counts are review fixtures, not a global policy about rental buffers or inventory.

If an item is damaged or returned late after a future reservation was confirmed, staff record the truth immediately. Stop new offers and flag impacted bookings for replacement/customer resolution/refund under the approved terms. Do not prohibit a truthful damage record, hide the shortage, or silently cancel a commitment.

## 4. Student lifecycle and intervention

### Separate dimensions

| Dimension | Examples | Consequence |
|---|---|---|
| User account | Enabled, locked for an account/security reason, closed | Sign-in/access; independent of academic attendance |
| Programme enrolment | Active, paused, inactive, withdrawn, completed | Participation in that programme and effective dates |
| Training level | Beginner, intermediate, advanced, elite or academy-defined | Assessment-based training assignment |
| Attendance concern | None, follow-up open, contacted, resolved | Staff action; does not itself change enrolment or fees |
| Fee account | Paid, partly paid, overdue, credit/refund pending | Financial obligation independent of attendance flags |
| Player record | Permanent player identity, approved match history, rankings | Survives branch moves and programme completion |

An alumnus of one course can actively attend another. A student's lack of app logins does not mean they are absent; parents and staff may be using the app for them.

### Repeated absence: confirmed rule

Finalised eligible sessions are evaluated in occurrence order for the relevant enrolment. Three consecutive unexcused misses open one follow-up case owned by the assigned coach, visible to the academy branch admin. Notify the guardian for a child or the adult student using allowed channels. Individual absence notices remain separate from the three-miss escalation.

An attended session, including late attendance, resets the streak. Approved leave and cancelled classes are excluded; they neither add a miss nor provide evidence of attendance. Unmarked sessions remain pending and require staff completion. They must not be silently converted to absence or skipped to assert a consecutive streak across unknown attendance. Retroactive correction recalculates the case and retains its history.

Case workflow: detected → assigned → contact attempted → reason recorded → agreed action → review date → resolved/escalated. Actions may include a return date, catch-up proposal, approved break, timetable change, or withdrawal review. Staff-only reasons and notes do not appear in player statistics.

### Approved breaks: confirmed policy

Approved breaks have a confirmed treatment for the user's own academy branches: preserve eligible unused training entitlement and release the batch seat after academy-admin approval. The return process checks capacity before confirming a new assignment; the former seat is not guaranteed. This does not automatically create a cash refund or cancel an outstanding instalment. Maximum break duration, entitlement calculation/expiry, and future-instalment treatment still need explicit terms. Independent partners may publish their own break policy.

### Inactivity: confirmed review rule

After 30 days without attendance, and only when an active enrolment had at least three expected non-excused sessions in that period, create an inactivity-review flag. Approved leave, pauses, academy closure, and an off-season programme are not inactivity. Staff must confirm any enrolment-status change.

The academy admin reviews the contact outcome, future allocations, fees, and return plan before marking an enrolment inactive. Do not automatically delete the student, suspend the global account, erase balances, cancel unrelated court bookings, or clear player history. A status change must explicitly handle future reminders, seat allocation, and charges under the programme policy.

### Promotion: confirmed approval route

Coach assessment/recommendation → academy-admin review → capacity/timetable/coach checks → disclosed fee/terms changes and payer acceptance if needed → effective transition → new schedule and confirmation.

Keep assessment criteria configurable by programme, but version the approved rubric. Proposed dimensions include technique, movement, tactical understanding, safe participation, and readiness for the next class; the academy must set the criteria rather than the software inventing a pass score. Do not promote purely because a birthday occurred, a fee was paid, or an absence threshold was reached.

If the next batch is full, preserve the existing appropriate assignment until a transition is actually agreed, or record a progression waitlist with an explicit interim arrangement. Do not create overlapping enrolments or fees accidentally. Preserve past attendance, assessments, coach notes, and certificates. Promotion does not itself increase competition ranking points.

### Completion, alumni, return, and transfer

Completing a programme ends that enrolment on an approved date, stops its future sessions/reminders, and makes the student eligible for the appropriate credential under the programme criteria. Any remaining balance stays separately recorded. Completing a beginner level followed by intermediate training is progression; leaving after completing the whole programme is completion/alumni status.

Use the same account/player ID when the student returns. Create the new enrolment without overwriting the old one. A transfer to an independent partner shares only authorised records; global verified match results do not grant the destination academy access to private source coaching notes or fee records.

Academy inactivity does not erase ranking history. A current ranking may still change through its published expiry/season rules, independently of academic status.

## 5. Tournament ages, filters, and rankings

There is no single category list or age cut-off used by every badminton tournament. Separate documented presets from organiser-defined rules.

| Product preset | Evidence / use |
|---|---|
| U11, U13, U15, U17, U19 | Documented in Delhi's 2026 competition guidelines; enable the divisions actually offered by an event |
| U9 | Documented in Maharashtra's 2026 age circular; do not imply every national event offers it |
| U18, U20 or another local band | Allow as explicitly configured organiser categories; reviewed sources do not establish them as universal BAI categories |
| Open / Senior | Delhi's 2026 example is open to all ages; do not automatically map Open to 18+ |
| Masters 35+, 40+, 45+, 50+, 55+, 60+, 65+, 70+, 75+, 80+ | Documented in the BAI-sanctioned 2025–26 Indian Masters event held in March 2026; each event enables its actual categories |

Sources: [Delhi 2026 guidelines](https://www.badmintondelhi.org/wp-content/uploads/2023/02/DCBA%20Guidelines%20for%202026.pdf), [Maharashtra 2026 cut-offs](https://www.mbasso.in/webfiles/newsdocument/29462025114645Letter_to_All_District_Secretary_for_Cut-Off_Age_2026.pdf), and [Indian Masters circular](https://kba.org.in/en/wp-content/uploads/2026/02/BAI-Circular-48th-Indian-Masters-Veteran-2026-at-Goa.pdf). These are event/state examples, not a universal national eligibility prescription.

Search filters: city/distance, dates, registration status, organiser/venue, age-category label, singles/doubles/mixed/team discipline, applicable competition division, approved skill band when the event defines one, entry fee, and format. An “eligible for me/my child” filter uses private verified details; people can browse other categories without being allowed to enter them.

Eligibility uses the event's approved birth-date bounds (inclusive/exclusive), reference period, any minimum age, required credentials, affiliation/residency/qualification rules, and entry limits. Verify both doubles partners separately. Support allowed entries into older/open categories only when that event permits it, and check scheduling conflicts across categories.

Worked boundary: Maharashtra's 2026 U17 threshold is born on or after 1 January 2010. A person born 31 December 2009 can still be 16 during part of 2026 but fails that threshold. A person born 1 January 2010 meets the age bound, subject to other entry rules. Never determine eligibility solely from age today. [Maharashtra circular](https://www.mbasso.in/webfiles/newsdocument/29462025114645Letter_to_All_District_Secretary_for_Cut-Off_Age_2026.pdf).

The Masters example also shows why season-specific data matters: its 35+ band uses birth year 1990 or earlier despite the event taking place in March 2026. Store the published bound; do not regenerate it from today's year. [Indian Masters circular](https://kba.org.in/en/wp-content/uploads/2026/02/BAI-Circular-48th-Indian-Masters-Veteran-2026-at-Goa.pdf).

Do not publish DOB or age-proof documents. Permitted organisers receive eligibility/verification status and only the additional private access needed for their verification responsibility. Public profiles display the approved category, results, and other permitted sports fields.

Ranking lists need explicit scope: NET Z/academy/region, age division, discipline, player or pair basis, season/window, eligible approved tournaments, points table, ties, and correction rules. Filter an existing ranking by those dimensions; do not imply the filters create a newly sanctioned official ranking. A younger-category result stays in its original history after the player ages into another division. Points transfer only if the published ranking scheme explicitly permits it. The exact NET Z points table remains a decision to agree before ranked events launch.

The user has confirmed finishing-position points using all eligible approved results in the current calendar year, with the same points table for all approved events at launch. Doubles rankings are individual player rankings with pair history preserved. Record the approved placing and apply the event's applicable published ranking-rule version. Numerical awards, ties, partner point allocation, event qualification, and treatment of withdrawals/walkovers still require explicit decisions. Do not substitute an opponent-strength rating, cap the counted results, add event multipliers, or award academy-promotion points under these choices.

## 6. Scenario review and acceptance register

**Review method:** synthetic examples checked against the stated permission, stock, enrolment, and eligibility rules. **Status for all rows:** expected outcome specified; executable application test pending. Independent review also checked role boundaries and lifecycle separation. This is not evidence of successful production transactions or historical back-testing.

| ID | Scenario / action | Required observable outcome |
|---|---|---|
| EC-01 | Venue admin attempts to appoint an E-commerce Admin | Denied; no role grant created; audit records the attempt |
| EC-02 | Venue admin submits a retail sale-price edit via import/API | Denied identically to the UI; retail price unchanged |
| EC-03 | Super Admin without operational commerce role edits a product | Requires explicitly assigned E-commerce Admin role; no hidden operational bypass |
| EC-04 | User holds both roles and changes a rental rate | Only the selected venue rental rate changes; retail price unchanged |
| EC-05 | E-commerce role is revoked while a bulk import is queued | Execution rechecks authority; unauthorised updates do not run |
| RN-01 | All rental units at venue A overlap selected time | No unavailable recommendations; venue B's stock is irrelevant |
| RN-02 | Requested time overlaps a rental preparation buffer | Rental not offered for the full interval |
| RN-03 | Size UK8 has one free unit; UK9 has zero | Offer UK8 for one; do not offer UK9 or quantity two |
| RN-04 | Two users attempt the last rental with a court checkout | At most one valid rental hold; loser receives a clear updated choice |
| RN-05 | User changes booking duration after selecting accessories | Reprice/recheck the whole interval; unavailable selection explained before payment |
| RN-06 | Payment success arrives after a hold expires | Reconcile/refund or controlled exception; never confirm oversold capacity |
| RN-07 | Staff records damage to a reserved rental | Record damage; stop new offers; create shortage case for affected future reservations |
| RN-08 | A confirmed court is cancelled after retail goods dispatch | Apply court/rental policy separately; dispatched order stays in its fulfilment/return workflow |
| AC-01 | Student has three finalised consecutive unexcused misses | One staff follow-up case; appropriate guardian/student notice; account remains enabled |
| AC-02 | Sequence: absent, approved leave, absent, cancelled, absent | Three counted misses across eligible sessions; leave/cancellation do not add absences |
| AC-03 | Sequence includes an unmarked intervening session | Pending attendance must be resolved; do not assert a consecutive streak across unknown data |
| AC-04 | A previously marked absence is corrected to attended | Recalculate streak; resolve/update concern as appropriate; preserve correction history |
| AC-05 | Detection job retries for the same open concern | No duplicate case or repeated escalation message |
| AC-06 | No attendance for 30 days due to approved break/closure | No inactivity flag from elapsed time alone |
| AC-07 | Admin marks one enrolment inactive while another is active | Only that enrolment changes; other programme, court bookings, fees, and player history preserved |
| AC-08 | Coach recommends promotion and target batch is full | Approval/transition does not create a confirmed seat; record waitlist/interim arrangement |
| AC-09 | Promotion changes fee and timetable | Disclose changes, obtain required payer acceptance, and confirm a non-conflicting effective assignment |
| AC-10 | Student completes programme with an unpaid balance | Completion and dues tracked independently; no silent write-off or account deletion |
| AC-11 | Alumnus returns or transfers to independent partner | Same global identity; new enrolment; private source records shared only with authority |
| TR-01 | Compare DOB 2009-12-31 with 2010-01-01 under the example U17 rule | First fails and second meets that age bound; other entry checks still apply |
| TR-02 | Event defines U18/U20 | Filter displays the configured label; entry uses explicit event rules, not a guessed universal standard |
| TR-03 | Junior applies to an Open event permitting their entry | No automatic 18+ block; all actual event conditions still checked |
| TR-04 | One doubles partner is outside the eligible range | Pair entry cannot be confirmed as eligible |
| TR-05 | Player's birthday occurs between registration and match | Use locked event reference rules; do not silently change category based on current age |
| TR-06 | Player progresses academically or completes programme | No artificial tournament points; verified history persists |
| TR-07 | Player enters a new age category next season | Preserve prior category history; no automatic point copying |
| TR-08 | A final match result is corrected after bracket advancement | Recompute authorised statistics/points; freeze affected live progression for organiser review |

Implementation must also run the master plan's broader tests for payments, refunds, privacy, chat, recurring calendars, offline scoring, fulfilment, backup restore, and real devices. This focused register does not replace them.

## 7. Delivery gates and remaining decisions

Booking/academy release includes attendance cases, enrolment states, the confirmed progression approval route, calendar/resource consistency, and privacy controls. Competition release adds the event-specific age/entry engine, official-result workflow, rankings, and live scoring. Commerce release implements the confirmed central retail/venue rental boundaries, both pickup and delivery, stock holds, and fulfilment/refund recovery.

Before implementation of the affected policy, settle:

- Inactivity case ownership, review/escalation timing, and status-change procedure; the 30-day threshold with at least three expected sessions and staff confirmation requirement are already agreed.
- Follow-up ownership/escalation timing, make-up sessions, and the duration/entitlement-expiry/future-instalment details of approved breaks. Freezing eligible unused training and releasing the seat is already confirmed for the user's own branches.
- Programme assessment rubrics, completion criteria, and financial consequences of promotion/withdrawal.
- Rental buffers, deposits, damage/late-return terms, and customer shortage remedies.
- First tournament categories, precise event eligibility source, and the NET Z ranking points/season/tie/carry-over rules.
- Delivery service areas, fulfilment provider, returns, and retail/rental commission terms where applicable.

Professional acceptance requires traceable requirements, a reviewed prototype, deterministic rule tests, concurrent stock/payment tests, scoped-access tests, real-device end-to-end tests, operational rehearsals, and monitored recovery. No unresolved critical money/privacy/inventory/data-loss defect is acceptable for release. A repeatable test record must include input, expected outcome, observed outcome, software version, and evidence. Until software exists, observed execution outcomes must remain unfilled rather than being marked passed.

## 8. Annual ranking configuration — current discussion

Confirmed: finishing-position points; all eligible approved results in the current calendar year; equal points across approved events. Rankings remain separated by age division, discipline, and defined ranking scope. Individual event standings and a cumulative annual ranking are different views. Counting all qualifying results means entering more events can increase a player's total; no best-results cap applies.

Doubles is confirmed as an individual ranking with pair match history retained. Proposed allocation: each partner receives the full applicable finishing-position award in their own doubles category; it is not divided between them. This allocation still needs agreement with the proposed points table. Mixed doubles, other doubles divisions, and singles remain separate lists. For example, if a winning award is approved as 100, a winning pair would receive 100 each in their individual lists, while their pair history records one tournament win. There is no duplicate win within either player's record.

### Proposed points table — not yet approved

| Certified finishing position/band | Proposed points |
|---|---:|
| Winner | 100 |
| Runner-up | 70 |
| 3rd–4th / losing semi-finalists | 40 |
| 5th–8th / losing quarter-finalists | 20 |
| 9th–16th | 10 |
| 17th or below, eligible played participation | 5 |
| No-show / withdrawal before playing | 0 |

This is an original NET Z proposal, not an official BAI/BWF points table. Award one final-position value per player or pair entry in an event category; do not add the values for each round reached. Round robin/group formats need a certified finishing band under the published event rules. If a category does not establish a relevant finishing band, the system cannot invent it. Minimum event-field requirements, byes/walkovers, retirements, disqualification, abandoned events, and participation eligibility must be approved before activating ranked events; the table alone does not settle these cases.

### Proposed annual accounting and ties — not yet approved

- Treat January 1–December 31 as the NET Z season for launch in India. Attribute the result to the competition category's actual completion date in its venue time zone, not the later administrative approval date. A category that ends in January belongs to the new year even if it began in December. Approval remains required before awarding points.
- Start the new annual leaderboard at zero earned points and retain prior-year results/leaderboards. Do not carry previous-year points into the new calendar-year total. A delayed correction can amend the historical year with an audit record.
- On equal total points, compare number of wins, then runner-up finishes, then the remaining finishing bands in descending order. If still identical, share the rank, using competition numbering such as 1, 1, 3. Stable display ordering must not imply a sporting tie-break.
- Keep different age/discipline lists separate. Playing U17 singles and U19 singles in the same tournament can create distinct results only if entry in both is permitted; their points do not combine into one age-category score.

### Worked arithmetic with the proposed values

| Example | Counted eligible points | Total |
|---|---|---:|
| Eight events in the selected year | 100 + 70 + 40 + 40 + 20 + 10 + 5 + 5 | 290 |
| Six events in the selected year | 70 + 70 + 40 + 40 + 40 + 20 | 280 |
| Eight eligible five-point results | 5 + 5 + 5 + 5 + 5 + 5 + 5 + 5 | 40 |
| First example, one 70-point result corrected to 20 | 100 + 20 + 40 + 40 + 20 + 10 + 5 + 5 | 240 |

These four sums were checked with an isolated arithmetic calculation. They validate the example totals only, not application ranking, date boundaries, permissions, corrections, or payment/scoring integration. The numerical points remain proposed. Replaying approval of the same result must not append another award; a corrected version replaces its effective award while retaining history.

Example tie under the proposed policy: 100 + 20 and 70 + 40 + 10 both total 120. The first player has a win and would rank ahead. If both totals and all finishing counts match, they share the rank. This tie-break still needs the user's decision.

## 9. Exceptional tournament outcomes — proposed operating policy

Status: proposed NET Z rules for discussion, not adopted federation rules and not confirmed user policy. The user's request to continue does not approve the proposed points table, partner allocation, tie-breaks, or this section. Each ranked category must publish the final applicable rules before registration.

### Outcomes and proposed effects

| Situation | Competition handling | Proposed ranking/statistics handling |
|---|---|---|
| Withdrawal before any play | Remove entry or follow the published draw-replacement procedure; notify affected participants | Zero event points for the withdrawing entry; no played match or fabricated loss |
| Player fails to report | After the published reporting/grace process, referee confirms walkover | Absent entry receives zero event points if it never played; opponent advances, but no rallies or played-match win is invented |
| Bye in the draw | Advance the entry to the assigned next round | Not a match; no points/game totals; eventual category placing determines any eligible award |
| Opponent withdraws after earlier rounds | Referee records a walkover for the affected scheduled match | Preserve previous played results; apply the final placing and participation policy rather than pretending the unplayed match had a score |
| Injury retirement after play begins | Umpire records the actual score and interruption; referee confirms retirement and progression | Retain actual points played. The started match counts in played-match results with a visible retirement outcome; no invented remaining games/points. An eligible retiring player retains the award for the certified placing under the event policy |
| Disqualification | Referee records the authorised decision, affected entry/category, and appeal status | Proposed zero category-ranking points for the disqualified entry, subject to appeal. Preserve actual match/incident history; do not automatically erase earlier unrelated events |
| Temporary venue/power/network interruption | Suspend affected matches, reserve a revised schedule safely, then resume or follow the event's interruption rule | Do not finalise the score or category merely because a timer or network connection expired |
| Category permanently abandoned before placings can be certified | Organiser/referee publishes the category outcome and cancellation/financial process | Proposed no category-ranking awards until legitimate final placings exist. Preserve completed approved match statistics; do not invent a champion or distribute hypothetical finishing points |
| Results later corrected or appeal upheld | Authorised correction with original value, reason, approver, and result version | Replace the effective award and recompute affected rankings. Freeze conflicting downstream live progression for referee/organiser resolution |

For partially played withdrawal, referee-certified placing, participation eligibility, and the published event policy govern the award. This is separate from a no-show before any play. Medical details remain private; a public score page can show retirement without revealing an injury diagnosis.

### Qualification and integrity proposals

- Platform-wide ranking events require advance platform approval; publishing a tournament is not sufficient by itself. Approval identifies which categories qualify and which ranking-rule version applies.
- Proposed minimum field for a ranked category: eight actual eligible starting entries for singles, or eight eligible starting pairs for doubles. Count genuine checked-in entrants at category commencement, not empty draw slots, duplicate identities, or names that never reported. Smaller categories can still run with event standings, certificates, and verified match history; platform-ranking eligibility is a separate decision. The threshold of eight is not yet agreed.
- Proposed participation requirement: an entry must have started at least one genuine referee-approved match in that category before receiving finishing-position points. A title obtained entirely through byes/walkovers does not automatically earn points under this draft. A genuine retirement after play began is evaluated under the retirement rule, not automatically treated as a no-show.
- Equal points across approved events remains the user's confirmed choice. Minimum-field/approval checks reduce invalid entries; they do not make all approved draws equally difficult. Do not introduce hidden event multipliers to compensate.
- Validate category eligibility, both doubles partners, unique player identity, official appointments, completed results, and category closure before posting awards. Umpires submit match outcomes; referee/event authority certifies them. The platform ranking job cannot manufacture missing approvals.
- Each player's award belongs to a specific category result and version. Repeated callbacks or an organiser pressing Publish twice must not create duplicate points.
- Preserve tournament rules as a published snapshot. Do not reduce eligibility thresholds or award extra points after seeing who won. Appeals correct facts/decisions under the published rules; they are not a way to invent a new points scheme retroactively.

The minimum-field and genuine-play proposals need review for the first actual event, particularly where withdrawals occur at the start. The approved policy must specify exactly when field size becomes fixed and how event cancellation differs from later individual withdrawal; software cannot infer that from the bracket drawing alone.

### Schedule, finance, and privacy consequences

Resuming a suspended tournament must recheck court, player, and official availability. It cannot take protected academy time or a customer's confirmed court reservation without an authorised conflict-resolution process. A player's upcoming personal booking does not give an umpire access to their private account details.

Entry refunds, platform fees, venue costs, and rental refunds follow the accepted financial policy for the relevant cancellation reason. A scoring outcome does not itself authorise a money transfer. Show the financial effect separately from a match outcome, and record any approved refund/reversal through the normal ledger.

Child identities and supporting age/incident documents remain protected. Publish only the permitted player identifier/display name, relevant category, actual score, and authorised outcome. Evidence and private reasons are restricted to staff with a specific responsibility.

### Additional scenario walkthroughs

All rows below are specification walkthroughs with expected outcomes only; application execution remains pending.

| ID | Scenario | Required outcome under this draft |
|---|---|---|
| EX-01 | Entry receives a first-round bye | No played match, win-rate increment, or invented score; draw advances |
| EX-02 | Entrant wins the category entirely through walkovers | Record the certified event outcome; apply the genuine-play eligibility rule before any points award |
| EX-03 | Player wins one match, then retires during the next | Preserve both actual match records and retirement marker; use certified placing and published points eligibility |
| EX-04 | Absent player disputes a walkover | Referee checks reporting evidence and appeal rules; no automatic reversal from a player request |
| EX-05 | Eight draw positions include only six eligible starting entries | Do not mistake draw size for qualifying field size; category fails the proposed eight-entry threshold |
| EX-06 | Doubles pair lists the same player twice | Reject invalid entry; it cannot inflate the field or receive two individual awards |
| EX-07 | Power outage suspends a live match | Retain score/state; spectator page indicates suspension; no automatic winner |
| EX-08 | Resumed fixture overlaps a confirmed public booking | Reject silent allocation; organiser resolves the conflict before publishing a confirmed revised time |
| EX-09 | Category abandoned while other tournament categories finish | Handle the abandoned category separately; do not erase or withhold unrelated approved categories |
| EX-10 | Disqualification is overturned on appeal | Restore corrected category result/points through an audited version; re-evaluate affected advancement |
| EX-11 | Same result-finalisation message is processed twice | One effective award per eligible player/category result; no duplicate rank points |
| EX-12 | Corrected result changes a prior calendar year's totals | Update the correct historical season and audit it; do not credit the current year just because correction happened now |

### Before enabling ranked events

Choose the numerical points and partner allocation, tie policy, minimum-field policy, participation/walkover/retirement/disqualification rules, reporting/grace and appeal windows, cancellation/refund terms, and event approval responsibilities. An event can be configured as unranked while these platform-ranking policies remain unresolved; it still needs its own published competition rules.

## 10. Court booking operations — design specification for discussion

Prepared and updated 15 September 2026. The user explicitly selected “as Playo works” for booking cancellation and partner policies. The verified venue-specific model below supersedes the earlier 12/24-hour multiple-choice proposals. Exact venue deadlines, deductions, reschedule counts, NET Z convenience-fee amount and hold duration remain unset. These are scenario walkthroughs, not executed application tests.

### Availability and reservation ownership

Every physical court has one permanent resource identity even when an academy and a venue operator both use it. Public checkout, staff walk-ins, protected academy occurrences, maintenance and tournament reservations use that resource. Informational events and consented staff birthday reminders consume no court time.

Viewing availability does not reserve a court. At checkout, the server checks the whole interval, operating hours, buffers and current price, then creates a time-limited hold. Display its actual expiry to the customer. Browsing or repeated payment taps must not extend it indefinitely. The hold duration will be chosen after payment-provider testing; there is no approved numeric timeout yet.

Overlapping active holds and confirmed allocations are rejected by the authoritative reservation store, including when requests arrive together. Releasing an expired hold must not release a newer booking for the same court. Adjacent reservations can meet at an endpoint unless a configured changeover buffer requires a gap.

Recurring academy allocations must cover a defined published horizon. Public sales cannot extend beyond the horizon for which protected classes have been resolved. A series edit produces a conflict preview, then commits permitted changes; it cannot leave part of an intended all-or-nothing update silently applied.

### Booking, payment and refund are separate records

| Record | Example states | Meaning |
|---|---|---|
| Court allocation | Held, confirmed, expired, released | Whether the interval is occupied |
| Booking | Awaiting payment, confirmed, cancelled, completed, no-show, expired | The customer's reservation/service outcome |
| Payment attempt | Created, pending verification, succeeded, failed | The outcome of one payment attempt; several attempts can belong to one booking |
| Refund | Requested, processing, succeeded, failed | Returning a specified amount; cancellation alone is not proof of refund |

Use a stable booking identifier and unique payment-attempt identifiers. Trust verified server-side payment evidence, not a success screen, screenshot or client callback alone. A repeated payment notification, booking tap or refund request must not duplicate the effect. Check amount, currency and booking association before confirming.

If the app closes after payment, reopening retrieves the existing outcome. While the outcome is uncertain, show “Checking payment” and a support reference, avoiding a prompt to pay again. Reconcile against the payment provider and escalate unresolved cases to assigned finance staff. The customer must not need to keep the app open.

Proposed late-payment rule: if the original hold has expired, do not automatically revive the booking or take a newly allocated slot. Explain that no court was confirmed, reconcile any collected payment, and initiate the applicable reversal/refund. A replacement booking needs the customer's selection and fresh availability. An extra successful payment for an already paid booking is reconciled separately and cannot create a second reservation.

Refund requests must never exceed the remaining refundable collected amount after previous refunds. A failed refund remains visible in the finance queue with safe retry and audit history. Show “Refund processing” until confirmed; do not promise a completion date without a verified provider basis. Partner settlement and its reversal are separate from the customer's refund outcome.

### Selected model: venue-specific cancellation, following Playo

1. Each owned or partner venue configures its cancellation eligibility, cutoff and deduction schedule. No universal 12-hour, 24-hour or fixed percentage was established by the verified Playo sources. Those earlier questions are superseded; administrators supply each venue's actual values before paid booking goes live.
2. Display the venue policy before payment and preserve it with the ticket, price and fee breakdown. Show the calculated refund and deductions before the customer confirms cancellation. Later policy edits cannot change existing accepted terms.
3. For ordinary customer cancellation, retain any disclosed convenience fee, following Playo's support guidance. This does not introduce a fee amount: NET Z's fee amount and associated treatment must be configured separately. Do not call a court-price refund a full total-order refund when a fee is retained. Future rental, retail and delivery lines remain separate.
4. Return eligible monetary refunds to the original payment source. Playo publishes 5–7 business days; this is a competitor reference, not a verified NET Z processing promise. NET Z must show an estimate supported by its own payment arrangement and track actual processing status. Store-credit refunds are not a launch requirement arising from this choice.
5. After the booked slot has expired, disable ordinary customer self-service cancellation and show the reason. Staff can still investigate non-delivery, errors or disputed charges through a separate authorised case; expired slot and expired checkout hold are different events.
6. For NET Z administration, venue admins edit only assigned venues' policy configurations; Super Admin sets platform constraints and reviews exceptions. Version and audit all changes. This is NET Z governance design, not a claim about Playo's private admin controls. Whether every edit needs prepublication approval remains a configurable governance decision.
7. Venue-caused cancellation stays a separate support/operations workflow. Playo directs customers to support when a venue asks them to cancel; the reviewed source does not specify a universal refund breakdown for that situation. NET Z's proposed remedy remains a full refund of amounts collected for the unprovided court booking or a replacement the customer explicitly accepts. That specific remedy still needs business finalisation. Partial service needs its own documented remedy.
8. Customer exceptions require a permitted approver, recorded reason and amount. Venue closure must not be labelled customer cancellation to change the refund calculation. Refund permissions do not grant access to alter payment evidence.

For a timed rule, calculate against the reserved venue's local start time using the authoritative server clock. Publish whether the exact cutoff is included; the proposed wording “at least” includes it. Accept the request once with a timestamp and calculate consistently even if processing completes later. Record venue-caused cancellation time and cause separately.

### Rescheduling: selected Playo-style behaviour and safe implementation

Allow customer rescheduling only when the venue policy permits it, the request meets its deadline/change-count limits, and replacement availability exists. Restrict this flow to the same venue, sport and duration; moving to another venue requires a separate booking and the original booking's applicable cancellation handling. Exact limits are venue configuration, not a universal one-change or two-hour rule.

Following Playo's explicit support article, a successfully customer-rescheduled booking cannot subsequently be cancelled through ordinary customer self-service. Show this consequence before confirmation and on the updated ticket. Failed or abandoned reschedule attempts do not consume an allowance or disable cancellation. Venue-caused changes and authorised dispute remedies stay separate; a venue cannot evade its responsibilities by moving a booking first.

Show the new court/time, price difference, refund or additional charge, and resulting cancellation terms before acceptance. Keep the previous booking and policy history. Collect an increased slot price or refund the eligible lower-price difference, with fee-line calculations separately specified.

Hold the proposed replacement while retaining the original confirmed reservation. Collect any required difference, then commit the replacement and release the original together. If the replacement cannot be secured or payment fails, keep the original and release the temporary replacement. Reconcile a late difference payment without silently moving the booking. If a lower price creates a refund, the booking can be moved successfully while the refund has its own visible processing status.

Recheck eligibility when committing. Serialize reschedule and cancellation operations for a booking so two requests cannot each act on an obsolete state. A successful customer reschedule closes subsequent self-service cancellation under the selected policy. For any further permitted reschedule, define the deadline basis explicitly in the venue terms; a new date must not silently reset the maximum change count.

### Staff, games and later rental effects

- An assigned venue admin can create a walk-in only after the shared calendar accepts it. Record cash as a staff-recorded payment with actor and receipt history; do not label it gateway-verified. Online connectivity is required to guarantee a new reservation at launch; offline notes are unconfirmed requests.
- A closure preview lists affected bookings, classes and events. Authorised resolution must handle each commitment before publishing the replacement allocation. Academy staff cannot overwrite a venue reservation, and venue staff cannot overwrite a protected class.
- A no-show is an explicit service outcome after the reporting/grace policy; it does not automatically authorise charging extra or releasing time for resale. Grace periods remain open.
- The host pays the court bill in the first release. Cancelling the linked court updates the hosted game, stops invalid joining and informs participants. Moving it shows the new time and lets participants reconsider attendance. Game chat does not reveal phone, email or DOB.
- In P3, reserve the court and selected branch rentals consistently for the whole required interval. Recheck stock, size, condition and buffers when moving. Explain unavailable selected accessories. Court cancellation explicitly previews the linked rental refund/release; an unrelated retail delivery is not silently cancelled.
- Send confirmations and changes only from saved outcomes. Failed notifications are retried without undoing a valid reservation. Old reminders are invalidated after cancellation or rescheduling.

### Required implementation acceptance scenarios

| ID | Scenario | Expected outcome |
|---|---|---|
| BK-01 | Two customers try the same last slot simultaneously | One valid allocation; other customer receives an availability change without an invalid charge |
| BK-02 | Walk-in competes with online checkout or an academy reservation | Same conflict enforcement for all channels; no staff bypass |
| BK-03 | Confirmed success arrives twice or out of order | One effective payment/booking outcome; older messages cannot reverse it |
| BK-04 | App closes after debit but before confirmation | Reopened booking retrieves reconciliation status; no required repeat payment |
| BK-05 | Payment succeeds after original hold expires and court is taken | No overlap or forced replacement; collected amount enters reversal/refund handling |
| BK-06 | Expiry worker processes an old hold after a newer allocation exists | New allocation remains intact |
| BK-07 | Customer submits cancellation exactly at the approved cutoff | Deterministic result using the accepted policy and recorded request time |
| BK-08 | Refund confirmation is delayed, duplicated or fails | Honest processing state, one effective refund and an actionable exception queue |
| BK-09 | Reschedule price-difference payment fails or replacement is lost | Original booking preserved; temporary replacement released and collected difference reconciled |
| BK-10 | Cancellation and rescheduling arrive together | One consistent final booking outcome; no orphan court or duplicate refund |
| BK-11 | Operator changes prices/policy after purchase | Existing booking retains accepted terms; new purchases use new version |
| BK-12 | Recurring class horizon is shorter than public booking horizon | Extend and validate protection before opening those future times for sale |
| BK-13 | Venue closes a court with several paid bookings | Impact list, authorised remedies and customer-visible outcomes; no silent overwrite |
| BK-14 | Booking cancellation affects hosted game and reminders | Joining/reminders reflect committed cancellation; no contact-data disclosure |
| BK-15 | Two successful attempts pay for one booking | One reservation; excess collection enters traceable reconciliation/refund |
| BK-16 | P3 reschedule moves rental into an unavailable interval | Explain accessory conflict before acceptance; preserve original until resolution |
| BK-17 | Customer cancels an eligible booking with a convenience fee | Preview retains the disclosed convenience fee and correctly itemises the refundable balance |
| BK-18 | Customer successfully reschedules, then attempts cancellation | Self-service cancellation denied with an explanation; support remedies remain separate |
| BK-19 | Customer abandons or fails a reschedule, then cancels | Original cancellation eligibility preserved; no completed-change count added |
| BK-20 | Customer attempts to move a booking to another venue | Reschedule rejected; explain separate-booking and original-policy requirements |
| BK-21 | Customer books after the venue cancellation deadline already passed | Show the immediate cancellation restriction before payment; do not imply a new grace period |
| BK-22 | Venue tries to label its own cancellation as a customer request | Reject unauthorised cause changes and route to a recorded operations case |

Release gate: execute these scenarios against implemented services, including simultaneous requests and payment-provider sandbox failures. Verify customer, staff, calendar and financial records agree, and rehearse unresolved-payment/refund support. The current navigation mock and paper walkthroughs do not establish production correctness or an error-free app.

### Playo source evidence for the selected booking model

Verified from public official pages on 15 September 2026; no authenticated app or private backend inspection was performed.

- [Cancellation and refund policy](https://playo.co/cancellation-refund): merchant-specific terms shown before purchase and on tickets; refund preview and original-source return.
- [Cancellation charges support](https://playo.freshdesk.com/support/solutions/articles/1070000107643-what-is-the-cancellation-policy-for-my-booking-and-what-are-the-cancellation-charges-applicable-): venue variation and non-refundable convenience fee on policy-based cancellation.
- [Refund method support](https://playo.freshdesk.com/support/solutions/articles/1070000107648-how-will-i-receive-my-refund-): original payment account/wallet and published 5–7-business-day estimate.
- [Cancellation after rescheduling](https://playo.freshdesk.com/support/solutions/articles/1070000107644-i-have-rescheduled-my-booking-but-it-doesn-t-allow-me-to-cancel): successful rescheduling prevents later cancellation.
- [Expired slot](https://playo.freshdesk.com/support/solutions/articles/1070000107646-can-a-booking-be-cancelled-once-the-slot-has-expired-): no cancellation after the slot expires.
- [Venue asks customer to cancel](https://playo.freshdesk.com/support/solutions/articles/1070000107651-the-venue-has-asked-me-to-cancel-my-playo-booking-what-do-i-do-): customer support escalation, without a specified universal remedy.
- [Cross-venue transfer](https://playo.freshdesk.com/support/solutions/articles/1070000107638-can-i-reschedule-transfer-a-booking-from-one-venue-to-another-): not supported.
- [Reschedule limits](https://playo.freshdesk.com/support/solutions/articles/1070000107635-why-am-i-not-able-to-reschedule-my-booking-): venue controls allowed change count.
- [Rescheduling feature](https://playo.co/rescheduling-feature): same venue, sport and duration; collect or refund slot-price difference. This older feature page is used only for these specific details, alongside newer support guidance.

The general 2025 Playo blog offers broad examples of timing and fees; it does not establish a universal numeric cutoff or deduction. Prefer the specific policy/support pages above. Section 10 applies to court booking operations. The user's subsequent broader Playo request is developed separately in the [Playo reference feature plan](NET_Z_Playo_Reference_Feature_Plan.md), including paid participation and organised-session refunds. Those rules must not be confused with court cancellation. NET Z's academy, rental and retail-return rules remain separate.

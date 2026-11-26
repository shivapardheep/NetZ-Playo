# NET Z — Tournament, scoring and player-record lifecycle

16 September 2026. Phase P2 development specification. No competition software or tests have been executed by writing this plan. Confirmed ranking choices remain intact; new operational defaults are proposals. Actual federation/event rules must be checked when selected. No specific current official scoring format or category eligibility is asserted here.

## 1. End-to-end delivery

Authorised organiser → event and category rules → court reservation → registration/eligibility/payment → confirmed entries → seeds/draw → fixtures/officials → player check-in → umpire scoring → live public view → submitted result → approval → bracket/standings → final category positions → rankings/statistics → certificates/archive.

This is a connected workflow, not independent screens. P2 depends on P1 identity/guardian links, permissions, shared court inventory, verified payments, policy versions and notifications. Tournament points require approved category finishing positions; approving one early-round match alone cannot award an event finish.

## 2. Event setup and entry

| Stage | Required decisions and checks |
|---|---|
| Organiser access | Academy/venue/event assignment, supplier/payment recipient and authorised referee. Umpires get assigned-match access only. |
| Event draft | Name, venue/branches, dates/timezone, format, capacity, fees, contacts, cancellation/refund arrangements and publication audience. |
| Categories | Singles, doubles, mixed or team structure; age/other eligibility, exact cutoff/date bounds and rule version. U17/U19/U18/U20 labels alone are not eligibility calculations. Categories are configurable, not automatically recognised official divisions. |
| Rulebook | Games/points, winning conditions, intervals, service/ends, rest, draw/tie rules, withdrawals/walkovers/retirements/disqualification, protests, ranking eligibility and finishing-position rules. |
| Facilities | Reserve tournament court blocks in the same inventory used for classes/public bookings. Venue authorisation and conflict resolution precede publication of a confirmed venue. |
| Entry request | Stable player identity, requested category, guardian where needed, acceptance, private eligibility evidence and applicable payment state. |
| Doubles entry | Invite/link both players; confirm both participants and their eligibility. Store pair identity separately from permanent player identities. |
| Review/confirmation | Check duplicates, category restrictions, capacity and fees. Confirm only when all required conditions pass; payment alone is not acceptance. |
| Waitlist/rejection | Publish rules for slot offers, payment timing, incomplete partners and failed eligibility. No refund promise or waitlist deadline is invented here. |

Proposed entry states: draft, awaiting partner, awaiting review/payment, confirmed, waitlisted, withdrawn or rejected. Independent payment/refund records keep their own state. If an entry is paid but not accepted, resolve the money under published terms and record the decision. Changes of partner before/after draw publication need explicit restrictions and eligibility rechecks; never rewrite historic pair records.

Team events additionally require roster eligibility, player/line-up limits, match order, tie winner rules, substitution policy and separate team-versus-individual awards. Team and individual ranking points must not be inferred from each other; enable ranked team events only after those rules are specified.

## 3. Draws, scheduling and check-in

- Support knockout, round robin and group-to-knockout using approved templates. Save seed sources, cutoffs, draw version and any randomisation record so the result can be explained.
- Preview duplicate entries, byes, group sizes, advancement counts, tie-break ordering and missing partners before publish. A bye advances an entry under rules; it is not a played match or fabricated score.
- Published draws are versioned. Late withdrawals, replacements or redraws require authorised changes, affected-player notification and preserved earlier versions.
- Fixtures check court blocks, both doubles partners, multiple categories, officials, event hours and required rest after actual play. Scheduling must support uncertain preceding-match end times.
- Distinguish estimated fixture time, revised time and official call/check-in. Delays cannot silently consume a customer's separately reserved court interval; organiser/venue staff resolve capacity.
- QR/manual check-in validates the actual entry and status. Proposed late/no-show decisions require an authorised official under published rules; a notification delivery failure must not fabricate a result.

## 4. Umpire workspace and live scoring

Use an umpire-only workspace in the shared app/web backend first; a separate installable app can reuse it later. It opens assigned matches without exposing finances, student fees, contacts or DOB evidence.

| Action | Safeguard |
|---|---|
| Prepare match | Download assignment, identities, rule version and prior server-confirmed state. Verify participants/sides and initial service choices. |
| Start/score | Validate scoring actions against the selected rulebook; show current game, server/receiver where supported, ends, intervals and match state. |
| Undo/correct | Append an authorised correction with history; do not erase the original action. Recalculate service/ends/game outcome as needed. |
| Pause/resume | Record suspension/incident and authorised resumption. Preserve score; distinguish technical disconnect from an official pause. |
| Submit | Validate complete score/outcome, prevent extra scoring after submission and present official review state. |
| Approve | Assigned referee/result approver confirms the result under the event workflow. Published final corrections use a separate reviewed path. |

Proposed match states: scheduled, called, live, suspended, awaiting approval, final, disputed, corrected or cancelled. Result outcome is a separate field: played win, walkover, retirement, disqualification or abandonment. Numeric score alone must not represent all of these.

Each scoring event has a unique identifier, ordered sequence, match, assigned scorer and authority version. Persist locally before acknowledging an offline action. The server deduplicates retries and rejects invalid sequence/rule/state transitions. One active scoring authority exists per match; simultaneous devices cannot both add points.

Offline scoring needs prior valid assignment and a downloaded rulebook. Show local unsynchronised status. On reconnect, upload in order and reconcile with server state; do not blindly overwrite a newer state. Referee-controlled takeover increments authority and revokes the old scorer. Old-device offline events enter conflict review, not automatic merging. Lost unsynchronised device data requires an operational referee score record; software cannot promise recovery of data never transmitted or backed up.

Spectators receive authorised public score snapshots/events with last-server-update time, games, provisional/final/disputed state and relevant fixture/bracket context. Reconnecting viewers fetch a current snapshot before later updates. An offline scorer means a stale public score, not a false continuously live indicator. Fan-out/read capacity must be tested separately from the small number of scoring devices.

## 5. Approval, appeals and corrections

1. Umpire submits; authorised official checks outcome and rule compliance. Detailed routine approval delegation remains L04.
2. Approved result advances the correct draw/standings using the event version and schedules permitted follow-up actions once. Public provisional scores do not independently award ranking points.
3. Publish appeal window, evidence requirements and decision authority before entry. Players may report/protest; they cannot directly edit an official result.
4. A correction records previous/new result, reason, evidence, initiator and approver. Review effects on bracket, group ties, event positions, certificates, statistics and rankings.
5. If affected later matches have started, suspend affected progression for an official decision. Never silently replace an opponent in a match already played.
6. Recompute dependent records from approved versions. Publish one consistent update/version, notify affected people and retain correction history. Repeated recalculation must not add points twice.

An appeal does not universally erase results or stop unrelated matches. Its effect on publication/progression follows the event's agreed policy. Event cancellation/abandonment needs explicit decisions for fees, unplayed fixtures and ranking eligibility.

## 6. Ranking model — confirmed choices and open settings

Confirmed by user:

- Finishing-position points.
- All eligible approved results in the current calendar year count.
- Same points table for all approved events at launch; no event-size multiplier.
- Doubles ranks each player individually and keeps pair history.
- New verified records initially; historical imports later.

Calculate per published scheme/category/discipline/season, avoiding an unapproved mixture of singles, doubles and incompatible categories. Conceptually:

`player season total = sum of eligible finishing-position awards for that player in that scheme and year`

No numeric table is selected here. Doubles allocation (for example, whether both receive the full position award) still requires a decision. Tournament standings, NET Z rankings, academy training level and subjective skill rating are separate.

Before activating ranked entries, specify: approved events/minimum field, exact points by finish, shared finishing positions, bye/walkover/withdrawal/retirement/disqualification treatment, ties, doubles allocation, category transition and appeal corrections. Proposed governance is platform approval of platform-wide ranking schemes; organisers cannot arbitrarily award extra NET Z points.

Season-boundary rule needs an explicit event/date basis and timezone. An event spanning New Year or a delayed result approval must not acquire whichever year a background job happens to run in. Corrections to a previous season update its version rather than becoming new current-year points. Age changes do not erase older category history or automatically transfer points.

Award entries reference player, event/category finish, source result/placement version, scheme version and eligibility status. Rebuild totals reproducibly and publish a consistent ranking version/time. Preserve previous annual standings. Display NET Z rankings without claiming federation accreditation. Counting all events, as chosen, can favour more frequent participation; event approval and duplicate/fake-event checks protect integrity without silently imposing a best-results cap.

## 7. Player records and privacy

| Record/view | Included information and limits |
|---|---|
| Public/permitted sports profile | Display identity allowed by visibility policy, disciplines, verified match history, event/category positions, NET Z ranking and computed statistics. Junior naming/photos remain subject to guardian/publication decisions. |
| Official match record | Stable player/pair IDs, event/category, opponents, date/court, games/points actually recorded, outcome, scorer/approver, rule version and provenance. Public view omits restricted operational fields. |
| Statistics | Played matches, wins/losses, win rate, games/points, streaks and head-to-head with period/discipline filters. Publish the counting definition. Administrative outcomes must be distinguishable from played matches. |
| Private account/academy data | Phone/email/DOB, identity/age evidence, guardian contacts, fees, attendance, medical information and private strategy/feedback remain permission-controlled. |
| Corrections/history | Retain original and corrected versions plus reasons. Users can request review but cannot self-edit verified results. |

Example only: with 10 eligible played matches, 6 wins and 4 losses, a played-match win rate is 60%. A separate walkover does not automatically turn that metric into 7/11: its treatment requires the published definition. If there are no eligible played matches, display no-data rather than a misleading 0% performance claim.

Score entry cannot establish smash accuracy, unforced errors, rally length or fitness unless separately captured and verified. Advanced video/tag analytics remain later. Stable identities prevent records being lost on branch changes. Reviewed duplicate-player merging preserves provenance; it cannot merge another player's results on request without identity checks. Account deletion and historical result retention require the applicable privacy policy, not an unconditional promise to retain every personal field forever.

## 8. Planned acceptance tests and event rehearsal

| ID | Required outcome |
|---|---|
| TR01 | Both doubles partners pass private eligibility/consent checks; expired or missing partner confirmation prevents invalid entry. |
| TR02 | Duplicate entry/payment callbacks create one entry and reconciled payment effect; failed eligibility follows refund terms. |
| TR03 | Draw generation handles byes/seeds/groups/ties without invented matches; published changes preserve history. |
| TR04 | Shared inventory and multi-category player scheduling reject conflicts and enforce configured rest rules. |
| TR05 | Scoring follows selected rulebook boundaries, service/ends and match completion; invalid extra points rejected. |
| TR06 | Duplicate/out-of-order offline events cannot double count; disconnect shows stale public status. |
| TR07 | Umpire takeover prevents old authority from overwriting new score; conflicting offline data goes to review. |
| TR08 | Umpire accesses only assigned matches; public APIs/live subscriptions/files never expose private fields. |
| TR09 | Final correction after downstream play triggers reviewed bracket handling and consistent records, not silent replacement. |
| TR10 | Repeated ranking rebuild gives identical totals; one event finish is not awarded repeatedly. |
| TR11 | Walkovers/retirements/abandonment/shared finishes use explicit rules; stats and ranking definitions stay distinct. |
| TR12 | Partner change preserves individual and pair history; an approved identity merge does not duplicate awards. |
| TR13 | New Year, late approvals and category changes follow the published season/transition rule. |
| TR14 | Junior visibility change is respected by current public profile, share pages, search/cache and exports. |
| TR15 | Realistic spectator load, reconnect storms and service restart preserve approved scores and readable status. |
| TR16 | Tournament cancellation and refunds reconcile while retaining permitted completed-match history. |

Referee/organiser rehearsal must include singles and doubles, group and knockout progression, a disconnection/takeover, a disputed correction and financial exception handling. Record operator acceptance and actual test evidence before a live ranked tournament; none is claimed by this document. L03–L05 remain open for event/category/rulebook/points/appeal settings. This detailed P2 scope does not postpone or expand P1 booking/academy delivery.


## 9. Local implementation increment — 11 November 2026

The user now explicitly requests student match history/ranking, academy test/trial scores, singles/doubles tournament progression through finals, and a separate shareable umpire link for every match usable in browser or app. They confirmed **training and tournament records stay separate**. The local demo implements these workflows with a versioned demonstration rulebook and point table; this does not approve numeric official ranking or tournament policies in §6.

`platform/COMPETITIONS.md` is the authority for implemented routes, schema, permissions, demo numbers, tests, populated synthetic records and unresolved work. The full lifecycle in §§1–8 remains broader: verified eligibility, partners/guardian acceptance, official categories and rules, paid registration, groups/round robin, withdrawals/walkovers/retirements, offline queues, protests and approved-result corrections are not completed by this increment. Results are approved before advancement; only completed eligible demo tournaments award finishing-position points. Guest entries are not automatically linked to accounts or ranked across events.

The user will choose a custom domain after deployment. A provider default URL is acceptable for that stage; no hosting account or reachable deployment is currently provisioned. Localhost links remain local until deployment.

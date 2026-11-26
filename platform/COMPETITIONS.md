# Net Z competition delivery — 11 November 2026

This is the implemented local demonstration, not a production tournament release or federation ranking. It extends the older single-game showcase without reinterpreting its unnamed sides as real player records.

## Connected workflows

- Student: **Academy → Matches & rankings** shows approved played/won/lost counts, tournament/test/trial filters, individual game scores, opponents/pairs, pending results, byes and season rankings. Counts exclude byes and unapproved results. Training and tournament records remain separate, as the user explicitly confirmed.
- Coach: **Coach studio → Test & trial matches** creates a singles or doubles training match, selects assigned branch learners or adds guest display names, removes mistakes before publishing, starts the match, issues/replaces/revokes its umpire link, and approves its completed result. Coaches can create training matches in Flutter; tournament administration remains web-only.
- Academy/venue organiser: **Web administration → Tournaments & matches** creates an event, selects branch students or adds guest entries, previews and publishes a seeded knockout draw, reserves individual ready-match court hours, creates a different umpire link for each match and approves results. Approved winners advance until the final. Draws support 2–32 entries and automatic byes; a bye is not a played win. Entry order supplies the seeds. Published entries lock; there is no silent redraw.
- Umpire: `/umpire.html#TOKEN` is a responsive standalone browser page; no sign-in or app install is required. `/app/#umpire=TOKEN` opens the Flutter scoreboard. An installed Flutter client can also paste the complete link into **Tournament → Open umpire link**. Native universal-link OS associations have not been provisioned or tested.
- Spectator: **Tournament → Tournaments & rankings** shows published tournament draws, game scores and separate singles/doubles season tables. Private academy tests/trials are excluded from the public feed.

Registered learner selection links results to the existing account ID. Guest names create separate event identities, not login accounts; they are not automatically merged with students and do not receive season ranking points. The selectable registered-player list is limited to the organiser's branch learners or the coach's assigned active learners. Cross-branch participant invitations/account lookup and verified guest account linking remain future work.

## Demo rules and result approval

Each event stores `demo-v1`: 21 points, win by two, cap 30; choose one game or best of three. Each point is validated server-side. A completed game starts the next game, or the match moves to `submitted` when a side wins the required games. The umpire can undo until organiser approval. Approval locks the result, invalidates scoring links, notifies linked students and advances the bracket transactionally. Submitted results do not award final-event ranking points.

The user confirmed training/test/trial results remain separate from tournament rankings. Demo ranking points: winner 100, finalist 60, semifinalist 30, other participants 10. Ranked demo events require at least four entries and a completed, approved final. All eligible completed events in the declared event-date calendar year count equally. Both registered doubles partners receive the full finishing-position award; singles and doubles stay separate. Equal totals share a competition rank (1, 1, 3). Totals are derived from final records rather than incremented on each request, so retries do not duplicate awards. Year selection uses India time; old event dates do not become this year's points after a delayed approval. These numbers and tie rules are labelled **demo**, not adopted official commercial/competition policy.

Walkovers, retirements, disqualification, mixed/team events, round robin/groups, official category eligibility, protests, approved-result corrections and downstream rollback are not implemented. Do not edit final data to simulate those workflows.

## Link and scoring integrity

- Each issue generates 32 random bytes for one match. Only its SHA-256 digest is stored. Tokens stay in URL fragments and JSON bodies; public feeds never include them. Links expire after seven days in this demo.
- Issuing a replacement revokes the previous link. Explicit revocation, expiry, result approval or loss of the issuer's branch authority stops further scoring. Link possession grants only that one match's minimal scoring view/actions, not student reports, billing, administration or other matches.
- Updates require the current match version and a unique request ID. Concurrent stale updates are rejected. A successful request replay returns its saved receipt without adding another point; changed details with the same ID are rejected. Flutter and browser clients preserve a pending point across a network-error retry and disable further scoring until reconciliation.
- Score receipts, undo snapshots, links, bracket state and audit records persist in SQLite. Undo appends an action; it does not erase the audit trail. This is online scoring, not an offline queue or an exclusive per-device officiating lease.
- Events alone do not reserve courts. The web organiser can reserve one hour for a ready match; shared court allocations and known player class/booking/other-match conflicts are checked. Waiting rounds cannot reserve seats/courts until both sides are known. Shared event rest-time optimisation and automatic duration overruns are not implemented.

## Files and data

Backend: `platform/competition.mjs`, integrated by `server.mjs`. Additive tables: `competition_events`, `competition_entries`, `competition_matches`, `competition_links`, `competition_actions`.

Routes: `GET /api/competition/public`; `GET /api/competition/teaching`; coach `POST /api/competition/teaching/events` and event actions `entries`, `remove-entry`, `draw`, `link`, `revoke`, `approve`, `schedule`; corresponding web-cookie-only routes under `/api/admin/competition`. Anonymous capability routes: `POST /api/competition/umpire/view` and `/score`. Own records are included in `/api/account.competition`; scoped web data in `/api/admin/overview.competition`.

Flutter: `lib/connected_competition.dart`, linked from student Academy, coach studio and Tournament. Shared `MobileSize`, `NetzIcon`, finite motion and the existing 3D coach/calendar/trophy PNG family are reused. Web: `competition-admin.js`, `competition.css`, `umpire.html`, `umpire.js`.

An explicit `node platform/seed-competition-demo.mjs` import adds four labelled synthetic events/six matches for the existing **Demo Arjun 1/2** accounts: completed test and trial, a completed four-entry demo cup, and a ready training match. It never runs at startup, never changes existing imported results on rerun, and checks the synthetic identities before writing. Pre-change backup: ignored `platform/data/competition-before-2026-11-11.sqlite`. No real learner's history was fabricated.

Live local API checks confirmed Demo Arjun 1 has four approved played records (two training, two tournament), singles demo rank 1 with 100 points. Coach Tara issued a temporary anonymous link; its read view matched the assigned ready match and remained 0–0. That link was revoked and all temporary authentication sessions signed out. Web owner overview exposed four scoped events; public feed exposed only the one tournament.

## Availability and remaining deployment work

The server remains bound to loopback. **Localhost links work on this computer, not unrelated phones/computers.** Cross-device access requires a reachable HTTPS deployment, configured API origin, production host/origin policy and native association/signing where appropriate. No public deployment, real event operation or external message sharing was performed. Browser interaction remains unverified under the existing browser-tool URL security restriction; API checks and Flutter renders do not establish live browser or device behaviour.

Broader academy billing/guardian flows and full tournament governance/payment/registration lifecycles remain unfinished.


## Verification

Full backend suite: **46 passed**, including eleven competition cases. Full Flutter suite: **49 passed**, including nine new rendered states at 360/390/430px and 1.0/1.3× text with scrolling; all nine reviewed. Tests cover student filtering, private view removal, stale coach responses, revoked entry forms, and preserving point identity through network-error retries. Analyzer clean. Logs: `platform/competition-backend-test.log`, `netz-mobile-prototype/competition-flutter-test.log`, `competition-analyze.log`; renders in `netz-mobile-prototype/test/competition-review/`. Web scripts passed Node syntax checks; browser interaction remains unverified.

User clarification: a custom domain can be decided after deployment. A hosting provider's default HTTPS URL is sufficient; no domain purchase is needed to proceed with future hosting setup. No hosting account has been provisioned in this session.

Release delivery: Flutter web build succeeded in **141.3 seconds** (`netz-mobile-prototype/competition-build.log`). The restarted local backend is healthy and serves the rebuilt `/app/` directory. The native/browser interaction limits and loopback-only availability above remain unchanged.

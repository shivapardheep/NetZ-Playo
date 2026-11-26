# Academy one-class switching

11 November 2026. User-confirmed behavior: **move one class only, keep the regular batch; at most three switches per student per month; unused switches do not carry over.**

## Implemented rule

- A student chooses an upcoming, unmarked class from their own active training timetable, sees alternative dates/times and available seats, then confirms the old/new class details.
- Only the selected occurrence moves. The regular batch membership and all other scheduled classes stay intact. No paid balance, programme level, physical court allocation or class for another learner changes.
- Each successful switch spends one allowance in the **calendar month of the successful request**, in `Asia/Kolkata` (India time). The limit is shared across the student's classes/memberships. The fourth is rejected by the server.
- A new month starts with exactly three, regardless of whether zero, one, two or three were used previously. No daily job or balance carry-forward is needed: the server counts successful ledger events for that year-month. Reset is the first at 00:00 IST, including year boundaries.
- Failed choices, unavailable seats, stale source classes, cancelled/started classes and duplicate retries do not spend extra allowances. A deliberate second move, including moving back to the original class, is another switch.
- Current eligibility is same academy branch, level and programme type, with a different available future time and no overlapping academy class for that learner. This preserves the existing plan context; cross-branch/level/financial transfer remains separate work. Actual candidate dates come from scheduled classes, not invented time slots.

## Inventory and privacy

SQLite transaction + a persisted idempotency receipt reserve the destination roster place, remove only the learner's source roster row, increment both roster versions and record the switch atomically. Last-seat and monthly-limit races are rejected. Pending/approved source leave is marked superseded with audit history; a return to that class can submit a fresh leave request. Cancelled classes are not marked absent. The switch allowance is not automatically refunded for a later class cancellation; a separate refund-of-allowance policy has not been specified.

The destination coach sees the guest in that class's roster and can mark attendance and review that class's leave. They do not receive the student's original batch's private assessments or ongoing assessment authority. The regular coach retains the original membership relationship. Coach roster changes generate notifications. Student history shows from/to classes and the month in which the switch was used.

The current app supports adult accounts where account and student identity coincide. Future guardian-managed students must retain per-student counting, not share one guardian allowance.

## API and storage

- `GET /api/academy/classes/:id/switch-options`: authenticated ownership check, source, monthly allowance, compatible alternatives with remaining seats.
- `POST /api/academy/classes/:id/switch`: `target_class_id`, required `Idempotency-Key`. Same key/details replay the existing receipt; changed details with that key fail.
- `/api/account` → `academy.switch_allowance` and `academy.switches` (own history only).
- New additive `academy_switches` table and `(user_id,month)` index; existing idempotency, audit, notification and roster tables are reused. Persisted counts survive restart. No destructive migration.

## App journey

Academy → My training → Timetable & attendance → **Switch this class** → filter Morning/Afternoon/Evening → select a class → Review class switch → confirm. Remaining allowance is displayed in My training, timetable and picker. History retains the class-switch record. Empty/full/exhausted states preserve the existing reservation. Source and destination are shown before confirmation. Automatic account changes clear pending private results.

## Demonstration and verification

`node platform/seed-academy-switch-demo.mjs` explicitly adds a matching Beginner / Monthly programme evening batch at Rajajinagar, with three 19:00 classes. It is repeat-safe and skips conflicting court/coach times. It does not consume Demo Player's allowance. The running local API was checked with Demo Player: three available alternatives and all three monthly switches remaining.

Seven backend switch tests cover one-class preservation, retry deduplication, changed-key-body rejection, quota exhaustion and exact IST reset with no rollover, competing quota requests, competing last-seat requests, protection from later regular-seat approval, eligibility/ownership/time checks, guest privacy/leave/attendance, switching back, and persistence after restart. The full prior backend suite plus these scenarios passes. The full Flutter suite passes 41 tests; three new tests cover three screen states at 360/390/430px and 1.0/1.3× text, confirmation and timeout retry keys, and late-response isolation after sign-out. Final targeted reruns and analysis are in `switch-targeted-test.log` and `switch-analyze.log`.

Browser interaction and native-device verification remain unverified under the recorded browser-tool limitation. Widget renders in `netz-mobile-prototype/test/academy-review/switch-*.png` were visually inspected. Build result is recorded in the academy implementation status.

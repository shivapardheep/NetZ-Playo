# NET Z — Roles and permissions specification

Date: 16 September 2026. Status: development specification for review, not implemented access controls. Existing user-approved role boundaries are preserved. New action-level restrictions and approval workflows below are proposed defaults; they do not close D13–D16 or authorise real appointments.

## Confirmed academy workflow of 14 November 2026

| Role | Branch-scoped permissions in the connected local demo |
|---|---|
| Branch manager | Creates named admissions staff accounts and grants or removes admission and batch-time request access independently. |
| Chief coach | Views students across assigned branches, creates coaches, publishes batches and dates their first class, selects head-coach privileges, records payments and awards customised certificates. |
| Head coach | Can read receipts, identity cards and certificates in explicitly assigned branches on the web or in Coach studio. Can receive branch student directory, class scheduling, assigned leave review and assigned training match privileges. Each is independently revocable. |
| Senior coach, assistant coach and coach | Record attendance and private remarks or skill assessments for assigned students. |
| Admissions staff | With the corresponding privilege, admit students only into available chief-published batches or ask the chief for another start time. |
| Student | Downloads automatically generated personal PDFs for admission, recorded payments, identification and customised certificates. |

The platform owner appoints a branch manager or chief to specific branches through People & access. These confirmed academy rules supersede older academy-role proposals below.

## 1. Model and non-negotiable existing boundaries

One named account can receive several explicit roles. Each grant specifies organisation, branch/event/resource, allowed actions, grantor, start/expiry and status. An independent academy affiliation is a limited sharing agreement, not an ownership merge. Switching workspaces changes context; it does not grant rights.

- Platform Super Admin alone controls platform-level administration and E-commerce Admin appointment/removal.
- Super Admin can appoint an academy/venue branch admin directly. Group admins manage their authorised network and branch appointments.
- Retail catalogue editing requires an explicit E-commerce Admin role, including for the platform owner. Venue roles can edit only their local rental offering.
- Coaches access assigned teaching work and recommend advancement; academy admins approve advancement.
- Umpires access assigned matches, not academy, finance or general administration.
- Public/game-host access never exposes account phone/email/DOB or creates venue-management rights.
- Birthday visibility is staff-only with consent and without age/year. Guardian access applies only to verified linked children.

Role titles are not enough: access must match the action AND resource scope AND relationship AND current workflow state. A broad read permission does not imply export, edit, publish, refund or appoint. Default is deny. Financial caps and other unsettled grants remain disabled until configured; an empty cap must never mean unlimited.

## 1A. Confirmed channel and profile rules — 23 September 2026

User's 18 September clarification, continued 23 September, overrides earlier mobile-admin proposals. All administration is in the responsive web admin portal: Platform Super Admin, Platform Operations/Admin, Super Academy Admin (the existing Academy Group Admin role), Academy Branch Admin, Venue Group/Branch Admin, E-commerce Admin and administrative tournament/support/finance/reception work. A phone browser may open that portal; no admin workspace or admin switcher entry is built into the native customer app. Administrative and non-administrative roles held by the same person remain separate grants.

The native app always provides the ordinary NET Z experience for eligible users. Additional mobile contexts are student academy access, verified parent/guardian access to linked children, assigned Coach/Teacher work, and assigned Umpire work in P2. Other professional/task contexts require an explicit published capability and assignment, not an open-ended role menu. Professional consultations remain subject to their release boundary. An admin can use the native app personally and see a separately assigned coach context, but admin status alone exposes neither coach tools nor admin screens there.

One login, several authorised contexts: derive switcher entries from current server grants, enrolment-access rights and verified guardian links. No self-selection of “I am an admin/coach/parent” grants access. Public academy/coach profiles do not imply affiliation or teaching access. Admission/payment alone cannot bypass the approved enrolment/guardian verification workflow. Display pending access in the application status, not as an active workspace.

Keep authenticated actor separate from the subject student and selected academy/branch. Parent actions record the parent as actor, not an impersonated child. For multiple children or academies, label each context and require an explicit selection when the action could affect money, attendance or private records. Coaches and teachers see only assigned classes/students; umpire rights are scoped to assigned matches and valid authority. Teacher is a teaching-role label with explicit actions, not an administrator by default.

Switching checks current access, changes the contextual navigation and clears/rekeys private caches, subscriptions and in-flight responses. Late responses from the previous context must not render in the new one. Check access again for reads/writes, direct links, refresh and notifications. On revocation, deny future access and remove the context, safely return to NET Z, and preserve permitted personal receipts/history. Offline queued writes must revalidate rights on reconnection; umpire conflicts follow the existing competition protocol. Completed/inactive/break enrolment status does not by itself mean loss of all historical academic access; lifecycle policy determines remaining read rights.

Hidden UI is not authorisation. Administrative operations require the intended privileged web authentication/session and actual action/resource scope; a client-supplied “web” flag, role, branch or student ID is never trusted. Shared backend/data remain authoritative across the native app and web portal.

Additional planned acceptance cases (not executed): CH01 ordinary account gets no private contexts/admin entries; CH02 admin-only account has personal native access and scoped web admin access; CH03 admin+coach account gets only its coach context in native; CH04 unlinked child/unassigned branch and forged context requests denied; CH05 switching children cannot mix fees/messages/media or late responses; CH06 revocation/expiry denies links, notifications and queued writes; CH07 published profile visibility never grants teaching/academic access; CH08 umpire context cannot access organisation/finance administration. Test both displayed options and server operations.

## 2. Appointment and delegation

| Appointment/action | Who can perform it | Boundary |
|---|---|---|
| Appoint/remove Platform Super Admin | Owner-authorised Super Admin process | Strong verification and recovery process required; protect the last recoverable owner account. No subordinate can promote themselves. |
| Appoint Platform Operations Admin | Super Admin | Assigned partner portfolio and support actions only. |
| Appoint Academy/Venue Group Admin | Super Admin | Explicit organisation/network scope. |
| Create owned academy branches | Academy Group Admin; authorised Super Admin | Owned organisation only. New physical courts must reconcile with shared inventory. |
| Add independent partner affiliation | Authorised parties under platform onboarding | Proposed: both organisations accept the exact data/actions shared; no private access while pending. |
| Appoint branch academy/venue admins | Relevant Group Admin within delegable scope; Super Admin | Cannot grant wider scope than authorised or appoint unrelated roles. |
| Assign coach/reception staff | Academy/Venue Admin with explicit staff-management grant | Proposed: approved role templates, assigned branch/batches and optional expiry. No implicit finance approval. |
| Appoint/remove E-commerce Admin | Super Admin only | Confirmed. Retail and rental permissions remain separate. |
| Assign tournament organiser/referee/umpire | Authorised event administrator | Proposed: organiser assignment within owned/authorised event; referee approval and umpire scoring are separate grants. No platform ranking-rule edit. |
| Revoke delegated access | Authorised grant manager/security response process | Invalidate affected sessions/subscriptions/jobs and future downloads; retain audit evidence. Revocation cannot retract files already legitimately downloaded. |

Delegation must state which actions are grantable. Holding a permission does not automatically confer authority to delegate it. Temporary substitutes and officials receive time-limited assignments where practical.

## 3. Academy and calendar actions

All staff actions below are limited to assigned/contracted organisations and branches. Group-wide visibility is limited to owned branches or explicitly shared partner scope.

| Action | View / initiate | Change / approve | Important restriction |
|---|---|---|---|
| Student admission and guardian link | Applicant/guardian and admissions staff | Authorised Academy Admin verifies/approves | Coaches cannot self-link unrelated guardians; conflicting guardian claims need a reviewed workflow. |
| Student roster | Academy Admin; coach's assigned batches | Academy Admin | Coach receives necessary teaching fields, not whole financial/identity records. |
| Contact details | Student/verified guardian; designated staff with operational need | Owner/guardian correction or authorised verified update | Proposed: coach contact access is a separate grant; prefer in-app messaging. Never public or game-host visible. |
| Medical/safety information | Designated safeguarding/evidence reviewer; coach gets relevant safety instructions | Authorised reviewer | Full medical evidence is not automatically shared with every admin or coach. |
| Classes, coaches and courts | Authorised staff; participants see own timetable | Academy Admin; coach may propose changes | Confirm assignments against shared court/coach capacity. A teacher-created event does not independently reserve a court. |
| Attendance | Coach for assigned class; admin; student/guardian own record | Assigned coach records; admin correction with reason | Preserve history. Recalculate affected follow-ups/entitlements after correction. |
| Feedback / mistake annotations | Assigned coach; student/guardian receiving published feedback | Coach drafts/publishes within assignment | Private by default. Proposed admin review requires explicit academic-review scope, not general venue access. |
| Level progression | Coach recommends; student/guardian views | Academy Admin approves | Check capacity, timetable and fee acceptance. Recommendation is not approval. |
| Break request and return | Student/guardian requests; coach may recommend | Academy Admin approves under plan | Show protected balance, expiry and seat effect; no automatic cash refund. Exception finance permissions are separate. |
| Inactivity / graduation / withdrawal | Authorised academy staff; own student/guardian | Academy Admin confirms | No automatic platform-account suspension; retain approved historical records appropriately. |
| Fees, invoices, paid status | Student/payer/authorised guardian own record; scoped finance staff | Academy Admin with billing grant | Coach/venue role gets no default fee ledger. Manual receipt is recorded with source; cannot fabricate provider payment confirmation. |
| Fee plans and discounts | Academy Admin/group template owner | Explicit plan-publish/discount grant | Existing accepted terms retained. Refund authority is separate. |
| Student/staff IDs and certificates | Holder/guardian; authorised academy staff | Academy Admin with issue/revoke grant | Proposed: coaches can recommend achievement; public QR reveals minimum validity/status, not DOB/contact/fees. |
| Events and festivals | Intended participants/staff | Coach/admin within scope | Event audience, capacity and facility reservation checked separately. Personal reminders belong to their creator. |
| Birthdays | Only scoped staff after required consent | Adult/guardian controls consent; authorised staff correct source | No public/student birthday feed. Medical or fee access does not follow from birthday access. |
| Cross-branch transfer | Student/guardian and source admin | Source and destination authorised admins | Proposed bilateral acceptance; share necessary transfer record, not entire independent partner database. |

## 4. Booking, retail, rentals and community

| Action | Permitted role/action | Restrictions |
|---|---|---|
| Venue listing/courts/prices | Venue Branch Admin within scope; Venue Group Admin within delegated scope | Platform onboarding approval is separate from routine permitted listing updates. |
| Public booking | User creates/views own bookings | All callers use the same inventory rules; reception cannot force overlapping allocation. |
| Walk-ins/check-in | Venue staff with explicit booking/check-in grant | Minimum customer fields; no unrelated academy records. |
| Cancellation/reschedule | Customer under accepted terms; staff under their scoped permissions | Exceptions, closures and refunds are separate authorised actions with financial impact shown. |
| Maintenance/provider closure | Venue staff with closure grant | Show affected bookings/classes/events; notify and reconcile each affected service. Cannot silently erase commitments. |
| Rental catalogue and availability | Assigned Venue Admin | Venue/time/quantity/size/condition scope; no global retail edits. |
| Retail products/prices/offers | Explicit E-commerce Admin | Appointment only by Super Admin. Other staff may request a change, not apply one. |
| Order packing/collection/delivery | Proposed fulfilment grant under commerce administration | Assigned orders and minimum delivery information only; no catalogue-price change or unrelated customer history. |
| Community hosting | User manages own game under host rules | Hosting is not venue ownership. No account contact/DOB access; cannot alter another player's official result. |
| Game chat | Eligible participants; authorised case-based moderation | Audience/history after leaving is still D15. No general staff right to read all private chat. |
| Reports and blocks | User reports/blocks; scoped moderator handles case | Proposed reviewer access tied to case, reason and time; preserve appeal/evidence policy. |

## 5. Tournament and public player permissions

| Action | Permitted actor | Boundary |
|---|---|---|
| Set up event/category/draw/fixtures | Assigned organiser | Use approved rulebook and shared inventory; private eligibility review uses a separate grant. |
| Approve eligibility | Assigned eligibility reviewer | Verify category bounds and both doubles players; spectators/umpires do not receive DOB proof. |
| Enter event / partner invitation | Player or verified guardian | Both partners confirmed; cannot overwrite partner identity or consent. |
| Enter live score | Current assigned umpire authority | Assigned match only, version/sequence checks, no arbitrary final-record overwrite. |
| Scoring takeover | Assigned authorised referee/event controller | Revoke previous authority; conflicting unsent data goes to review. |
| Submit/approve result | Umpire submits; authorised referee approves under event workflow | Proposed separate review for disputed/post-final corrections; never treat self-submission as universal approval. |
| Correct final result | Authorised referee/correction workflow | Reason, old/new versions, affected draw/stats/rankings reviewed and recomputed. |
| Set platform ranking scheme / ranked-event eligibility | Proposed Super Admin ranking-policy grant | Organisers cannot award extra platform points to their event; exact ranking governance remains for approval. |
| Calculate ranking/statistics | Restricted system worker from approved records | No direct client edits; reproducible input/rule versions and duplicate prevention. |
| Public scores/results/profile | Spectator or permitted audience | Allowlisted sports fields only; junior publication rules apply; private profiles must not leak via exports, search or caches. |
| Merge duplicate player records / import history | Proposed specialist review grant | Identity/provenance checks and audit; no user self-merge of another player's record. Historical sports import remains later. |

## 6. Sensitive approvals and support — proposed defaults

- Separate requesting a refund from approving and executing it. Automatic in-policy refunds run under published rules; manual exceptions require an explicit financial grant and configured cap. Values and approvers remain D12/D13. Avoid self-approval for exceptional credits/refunds or payout changes; a small team still needs a designated second authorised reviewer.
- Payout/bank changes require strong re-verification, independent approval and notification to existing verified business contacts. A venue-listing role cannot redirect payouts.
- Export is a separate permission with limited fields/scope, purpose, audit and protected download. Bulk private-data exports are not a default Super Admin or branch-admin screen action.
- Super Admin retains platform governance, but proposed routine dashboards use necessary aggregate/operational data. Access to private coaching, medical or chat content requires a specific support/safeguarding scope and logged purpose. Emergency access is time-limited and reviewed; exact process remains open.
- Platform Operations support sees assigned cases and necessary booking/payment status. No access to passwords, raw payment secrets, unrestricted chat, medical documents or unrelated partner records.
- Engineers have no default production customer-data access. Use synthetic test data and controlled, logged operational access when needed.
- No admin impersonates a customer invisibly. If a future assisted-session feature is introduced, it needs explicit scope, indication, history and restrictions on financial/consent actions.

## 7. Enforcement and test requirements

Server checks must cover APIs, exports, background tasks, search, media, realtime subscriptions and cached responses. Never trust an organisation/role supplied by the client. Check active grant, tenant/resource relationship, action, field visibility and workflow state. Private pending jobs recheck access before delivery. Use expiring file access and revocation-aware handling where stronger immediate protection is required.

Required negative tests, not yet executed:

1. Branch A staff guesses Branch B student, invoice, media, QR or export IDs: denied.
2. Affiliated partner requests unshared fields or a revoked agreement's records: denied.
3. Coach tries fee export, self-approved promotion or an unassigned batch: denied.
4. Venue admin or Super Admin without E-commerce role changes retail price: denied.
5. Venue admin modifies another venue's rental inventory: denied.
6. Umpire reads finance data, edits an unassigned match or uploads after authority takeover: denied/reviewed as appropriate.
7. Host requests participant contacts or edits official sports statistics: denied.
8. Revoked staff uses an existing session, realtime channel, queued export or expired media URL: future access denied; logout/role cache refreshed.
9. Guardian requests an unlinked child or disputed link's restricted information: denied pending the authorised process.
10. A restricted user calls an admin API directly despite hidden buttons: denied.
11. Broad list/search/export results and notifications contain no private fields beyond the caller's allowed view.
12. A user holding two roles cannot combine scopes into a permission neither grant provides; a valid explicit role for the resource still works.

Turn each row into permission identifiers, backend checks and test cases during implementation. Assign owner, evidence and release gate using execution plan §16. Outstanding approval caps, emergency/support access and guardian/chat publication details remain in D13–D16; this file makes proposed defaults reviewable rather than falsely finalising them.

# NET Z — Hosted games, private chat, calendar and notifications

Updated 17 September 2026. Development specification, not implemented or tested behaviour. Preserves confirmed scope and privacy choices. New defaults are proposals; D14/D15/D17 and later paid-community L01 remain open where noted.

## Latest direction: Playo-style hosting

User explicitly reiterates that hosting a game must work like Playo. Use the verified public hosting/joining behaviour as the functional reference, while preserving NET Z's hidden contact details and scoped permissions. This is not a claim of access to Playo's internal implementation or complete current app parity.

- Create activity, enter its details and choose public or invite-only visibility. Ordinary players can host; venue-admin status is not needed.
- Regular games use join requests and host/co-host acceptance. Accepted participants can access the game conversation. Leaving includes a reason and updates membership, capacity and access.
- Add an explicit host action to close joining (“Mark full”) before numeric capacity is reached, and reopen subject to capacity. Store host-closed status separately from occupancy; never invent occupied seats. A closed game cannot accept new memberships even if an earlier request remains pending. Waitlists remain a NET Z proposal, not verified Playo parity.
- Hosting can precede court booking. Only an eligible host/co-host may initiate linking a new booking to the game; actual booking changes/refunds remain with the authorised booking owner/operator. A named venue is not a reservation.
- Pay & Join is a separate joining mode: participation becomes confirmed following verified payment and seat allocation, rather than describing every paid entry as awaiting host approval. NET Z's current release sequence keeps participant payments in P1E; this reminder does not silently move it into P1. Do not label initial host-paid games complete Playo parity.
- Group discussion is in-app. NET Z adds the explicit requirement that account phone/email/DOB are not exposed to other players; exact Playo privacy internals were not verified.
- Court cancellation and participant cancellation use distinct policies. Playo's published paid-game policy distinguishes ordinary hosted Pay & Join from its platform-organised GameTime. Record this separation in P1E; do not apply a GameTime cutoff to every hosted game. No new NET Z fee amount or cutoff is set by this update.

Official sources checked 17 September 2026:
- [Hosting a match](https://playo.freshdesk.com/support/solutions/articles/1070000107582-how-does-hosting-a-match-work-): creation, requests, acceptance, manual full status, visibility/payment-mode edits and later host/co-host booking.
- [Joining an activity](https://playo.freshdesk.com/support/solutions/articles/1070000107590-how-to-join-an-activity-): regular approval, participant conversations, reason for leaving and paid confirmation.
- [Paid-game cancellation policies](https://playo.freshdesk.com/support/solutions/articles/1070000140932-cancellation-policies-for-pay-join-gametime-activity-): regular paid-game host cancellation/removal refunds gross amount including convenience fee; GameTime separately describes participant withdrawal and organiser cancellation. NET Z paid implementation must resolve its full policy matrix before launch.
- [Older official feature article](https://blog.playo.co/you-shouldnt-be-missing-out-on-this-features-of-our-app/): co-hosts, linked bookings and automatic private activities. This historical article does not establish that automatic activity creation is a current universal requirement; NET Z retains its explicit linked-game creation flow pending a separate design decision.

Additional planned check CM17: host-closing a game below capacity blocks pending/new acceptances; reopening respects remaining capacity and does not alter existing players. No new test has been executed.

## 1. Hosting and joining — P1

Two supported starts: create a game from a confirmed court booking, or create a clearly labelled unbooked public/invite-only game and secure the venue later. Venue tagging is never proof of reservation. P1 host pays the court bill; participant payments and host settlements remain P1E.

| Step | Behaviour and authority |
|---|---|
| Draft | Host selects visibility, venue/time, skill level, format, player capacity and participation rules. Identify whether host counts in capacity; recommended default counts every confirmed playing participant, including host. |
| Link booking | Verify booking owner's authority, active court/time and available capacity. A proposed one-active-game-per-booking-allocation rule prevents accidental double use; multi-court sessions need explicit court mapping. |
| Publish | Show booking status honestly. Public discovery exposes permitted game details; invite-only entries are not indexed or revealed to unrelated users. |
| Join request | User/guardian requests a place; validate eligibility, duplicates, blocks and any relevant restrictions. A request is not a confirmed place. |
| Accept | Host/co-host with participant-management permission accepts within capacity using an atomic seat check. Notify accepted user; rejected applicants do not receive chat access. |
| Waitlist | Proposed waitlist offers a bounded chance to accept a newly free place. Deadline/capacity/notification rules require configuration; no payment charged in P1. |
| Play | Record game participation/check-in as community history, distinct from academy attendance or official tournament results. |
| Finish | Close participation changes; apply published chat/archive policy and offer appropriate report/review actions. Do not invent official ranking points from casual play. |

Separate game states (draft, open/full, in progress, completed, cancelled) from venue commitment (unbooked, booking confirmed, venue issue) and membership (requested, waitlisted, invited, accepted, left, removed, rejected). Capacity is derived from active confirmed player memberships, not chat-member count or pending invitations. Any provisional seat reservation must be explicit and expire safely.

Hosts can manage only their own game. Co-host permissions are explicit and do not imply booking ownership, refunds or host-payment transfer. A regular user hosting a game does not become a venue admin; listing a venue for public bookings follows partner onboarding separately.

## 2. Changes, departures and cancellation

- If a court booking moves, propose updating the linked game/calendar with clear old/new details and participant notification. Material changes need a defined participant acknowledgement/withdrawal workflow; unanswered participants must not be assumed to have accepted a different time.
- If the court booking is cancelled, mark the game venue commitment invalid immediately. Proposed default pauses new acceptances and alerts everyone; host resolves a verified replacement or cancels the game. Never keep displaying a confirmed court that no longer exists.
- Cancelling a game does not silently cancel the host's paid court. Show the separate court-cancellation options and financial consequences under its accepted policy.
- Leaving/removal frees the community seat once and updates waitlists/calendar/chat access. P1 participant departure creates no app participant-refund obligation because the platform collected no participation fee. Court refunds remain the payer's separate workflow.
- Host departure needs an accepted eligible replacement host or cancellation. Administrative transfer of game responsibilities does not transfer the court bill or give the new host access to payment methods.
- Proposed blocking rules prevent new direct contact and joining blocked-host games. Existing shared-game conflicts need an explicit leave/remove/report process; blocking alone is not proof the other player was removed. Notifications must not disclose the reporter's identity unnecessarily.

## 3. Discreet game chat

Use NET Z identities/display names. Participant-facing APIs, search, exports, notifications and shared links omit account phone numbers, email and DOB. Keep coaching feedback, guardian documents and private fees outside game chat.

| Audience | Proposed default |
|---|---|
| Public viewer / pending or rejected applicant | Published game details only, no participant conversation. |
| Accepted participant / authorised co-host | Game chat while membership is active. Proposed new members see messages from joining plus current pinned logistics, not the entire previous conversation automatically. |
| Person leaving or removed | No future messages or new private attachment access. Proposed default stops fetching game chat after departure; precise past-history availability/retention remains D15. Receipts and reporting remain available through separate authorised paths. |
| Staff member | No blanket chat access from an academy/venue role. |
| Moderator | Explicit case-based access to relevant evidence with reason, scope and audit. No routine unrestricted browsing. |

Message sends and reads require current membership, including realtime subscriptions. On removal, revoke subscription/future fetch; queued notifications recheck the audience. Give messages stable client/server identifiers so reconnect retries do not create duplicates. Show queued/failed/sent status honestly; delivery/read receipts are optional policy choices, not proof a participant understood a schedule change.

Proposed initial messages: text and system logistics, with attachments enabled only after type/size validation, private storage/access and content-report handling are ready. Do not automatically include a contact card or reveal identities through uploaded metadata. Invite URLs use revocable, hard-to-guess tokens and server-side membership checks; possession of a link need not mean automatic chat admission.

Hidden account fields do not prevent a person typing their phone number or uploading an image containing it. Possible contact-sharing warnings/filters must be evaluated for false positives and bypasses; no guarantee of perfect detection. Final policy remains D15. Likewise, revoking access cannot retrieve screenshots or messages already received. Do not claim end-to-end encryption or complete anonymity; neither has been specified/implemented.

## 4. Guardian and abuse controls

Proposed junior default: guardian-managed participation with private identity settings; no unrestricted adult-to-child direct messaging. Any youth group communication requires an approved audience/guardian/coaching arrangement before enabling it. Exact age/access/guardian-verification policy remains D14; do not infer it from tournament category labels.

Reporting workflow: select relevant message/game → submit reason/minimal evidence → restricted moderation case → triage → proportionate action → notification/appeal where appropriate. Preserve evidence under a defined retention policy, not forever. Hosts cannot delete a complaint or report evidence to avoid review. Moderation actions, notification content, response hours, escalation owner and emergency handling must be defined operationally.

Rate-limit invitations/messages/reports and investigate repeated abuse without allowing mass reports alone to determine guilt. Apply limited blocking, membership removal or suspension with reasons/history according to policy. Privacy/safety restrictions must be enforced in search, suggestions and invite routes as well as chat screens.

## 5. One calendar from underlying records

The calendar is a permission-filtered view of bookings, memberships, enrolments, fixtures and explicit events. It must not be a second editable copy that can diverge from the actual booking. Use a stable source/occurrence identity and version; edits route through the source workflow.

| Event | Audience and effect |
|---|---|
| Court booking / hosted game | Customer/accepted participants and authorised staff. When both refer to one session, group them or cross-link clearly rather than showing duplicate obligations. |
| Academy class/trial/assessment | Assigned students/guardians/coaches and scoped academy admins; exact date/time and coach/court allocation. |
| Coach leave/substitution | Authorised staff see operational details; students see resulting schedule/substitute, not private leave reasons. |
| Academy event | Coach may publish assigned-batch announcements; broader audience, fees or resource reservation require the proper admin authority. |
| Birthday | Staff-only after adult/guardian consent; day/month only, no age/year, no court block. Consent covers student and teacher birthdays individually. |
| Festival | Relevant authorised audience; informational unless a separately approved closure blocks resources. |
| Tournament fixture | Event/player visibility rules; reserve court through scheduling, display delays/call times honestly. |
| Personal reminder | Creator only by default; sharing requires an explicit feature/action. |
| Closure / maintenance | Operational staff plus appropriate affected-customer notices; preview all commitments and resolve through their source workflows. |

Recurring classes generate real occurrences over a controlled horizon. Changes distinguish one occurrence, future occurrences and whole series; historical completed sessions stay intact. Check coaches, courts, branch hours and applicable travel/rest buffers; warn about known student conflicts without exposing another private appointment.

Store timestamps consistently and preserve named venue timezone; display branch time and user-local clarification where needed. All-day events are date-based. Birthday leap-day handling and selected festivals require policy/source setup; never compute age for a birthday reminder. Withdrawal removes future birthday reminders but cannot retract already delivered copies.

External calendar export/sync is a separately specified capability: omit sensitive information, use authorised/revocable feeds where supported and warn that a downloaded copy cannot be remotely withdrawn. Do not enable public birthday feeds or promise instant updates to external calendar providers. P1 internal calendar does not depend on an external calendar integration.

## 6. Notifications and consistency

Proposed baseline: in-app inbox plus push, with required authentication/receipt channels selected during provider setup. Email/SMS/WhatsApp availability depends on provider setup, permissions and templates; campaigns are not automatically enabled by registering an account.

- Create notification work from committed business changes, with source version, intended audience and delivery purpose. Notification failure must not undo a confirmed booking/payment.
- Recheck source status, consent and current recipient access before sending. Cancel obsolete reminders after a cancellation/reschedule/leave approval; a late retry must not advertise the old time.
- Separate service notices from marketing choices. Birthday staff reminder consent does not grant birthday marketing permission.
- Use neutral lock-screen text for private feedback, medical/fee concerns and messages; retrieve details only after authentication and authorisation. Shared devices and notification history remain privacy risks to address in device settings/product guidance.
- Deduplicate logical messages and retry provider failures safely. External networks can deliver duplicates despite a single logical send; do not claim perfect exactly-once push/SMS delivery.
- Show service status in-app independently of delivery receipts. For time-critical court changes, define a monitored staff escalation path if delivery fails; push is not guaranteed attendance acknowledgement.
- Finalise recipients, timing, quiet hours, urgent exceptions, fallback channels, retry limits and retention under D17. A fallback cannot ignore marketing consent or expose data to an unverified address.

## 7. Later paid participation — P1E boundary

Pay-to-join and platform-organised games remain roadmap scope. Before enabling them, specify participant seat holds, payment confirmation, split costs/fees, organiser identity, payouts, withdrawal/no-show/refund rules, host cancellation and disputes. A participant may be owed a refund even when the host's court is non-refundable. P1 host-paid booking is not evidence that this financial model is ready. Do not suggest private phone/payment exchange as the default solution to missing platform payments.

## 8. Planned verification

| ID | Expected result |
|---|---|
| CM01 | Unbooked game stays clearly labelled; a venue tag never creates a court reservation. |
| CM02 | Two accepted join requests competing for one place produce at most one confirmed membership. |
| CM03 | Rejected/unaccepted users cannot fetch chat, attachment links or private participant fields. |
| CM04 | Host/co-host cannot manage unrelated games, court ownership or financial credentials. |
| CM05 | Removal revokes future chat/realtime/media access and queued private notifications. |
| CM06 | Reconnect and message retries create one logical message with honest send status. |
| CM07 | Expired/revoked invite links and blocked invitations do not bypass membership checks. |
| CM08 | Guardian/junior restrictions apply across join, chat, profile, search and notifications. |
| CM09 | Booking change updates linked game/calendar once and suppresses stale reminders. |
| CM10 | Game cancellation preserves underlying court financial obligations until separately handled. |
| CM11 | Series edits preserve past classes and reject conflicting future allocations. |
| CM12 | Birthday withdrawal prevents future scoped reminders; venue calendar exposes no birthdays/DOB. |
| CM13 | Coach substitution updates necessary audience without revealing leave evidence. |
| CM14 | Notification timeout/outage does not invalidate booking/payment; failed urgent delivery reaches configured review. |
| CM15 | Reports/evidence are protected from unrelated staff and the reported user's administrative changes. |
| CM16 | Timezone/date boundaries and all-day events render consistently without duplicate obligations. |

These 16 tests are unexecuted specifications. Privacy, guardian, chat retention and notification choices remain D14/D15/D17; paid-community commercial rules remain L01. Assign owners and obtain actual evidence under execution plan §16 before enabling each workflow.

# NET Z — current mobile UI and motion specification

**3 October 2026 connected edition:** `lib/main.dart` now launches the server-connected Flutter app; the historical visual concept remains in `lib/prototype.dart`. See `NET_Z_Connected_Build_Status.md`. Latest shared sizing, logo, motion and icon rules below remain authoritative. The website and web admin share the brand tokens, not native admin workspaces. Runtime coverage is a subset of the full design inventory.

Updated 24 September 2026 (reference decision: 23 September). This is the current design specification. The five references supplied in the latest user request supersede the 17 September monochrome Home and the earlier request to ignore similar images. Product rules and release gates remain unchanged.

## 1. Deliverables and honest status

- Target: one consistent mobile experience for iOS and Android. All administrator workspaces stay on the separate web portal.
- Current implementation: `netz-mobile-prototype/lib/main.dart` is the connected Flutter edition. The earlier local-state concept remains separately runnable as `lib/prototype.dart`. The neighbouring project's Expo application has not been modified.
- Figma: https://www.figma.com/design/1ATh1kLaq9wDeQupHQeMCD was created, but the Starter-plan MCP limit blocked the first inspection/write workflow. **The Figma file is empty; no editable screens, components or interactions were added there.** The user explicitly allowed a Flutter prototype, which is the working fallback.
- Local accounts, server-enforced scopes, demo reservations/orders, stock updates and participant chat are implemented in the connected edition. Payments, production identity, verified rankings and complete business lifecycles remain pending; see `NET_Z_Connected_Build_Status.md`. Local tests are not production acceptance or a security audit.
- Earlier design specifications and preview evidence remain in the neighbouring source project's `design/archive/NET_Z_UI_Design_Direction_before_2026-09-23.md`; that archive was not copied here. Dated prototype evidence below is historical.
- Deleted design-prompt files remain deleted. This document is an implementation/design specification, not a generation prompt.

## 2. Reference authority

The earlier source project's reference images (unchanged) are in `../Net Z 1/design/reference-2026-09-23/`. This workspace contains the later Home/Venues/Store references in `design/reference-2026-09-24/`, which govern current sizing under §14:

| File | Screen | Required visual character |
|---|---|---|
| home.png | Home | Logo/bell/avatar; lavender search; blue sports hero; asymmetric Court/Coaching/Membership tiles; four colourful shortcuts; curved gradient navigation |
| welcome.png | Welcome | Large athletic imagery and ribbons; expressive headline; light form panel; gradient primary action; phone and social sign-in composition |
| academy.png | Academic entry | Racket/shuttle imagery; purple heading accent; light rounded panel; academic identity |
| venues.png | Venue discovery | Location/search/filter controls; photo-led venue cards; amenities; hourly price and booking action |
| store.png | Store | Product-collage banner; categories; product discovery; bag, offers and collection/delivery |

Match the composition, spacing rhythm, palette and asset quality closely. The phone hardware, Dynamic Island, status bar and outer glow belong to the reference presentation, not application content. Do not bake text or controls into a screenshot. Original artwork and editable source typography were not supplied; generated replacement art and font estimates cannot honestly be called pixel-identical.

Adapt dense reference rows to usable mobile dimensions. Store uses the three-product reference composition at 390px and wider normal-text viewports; use two columns below 330px of available content width or above 1.15× text scale. Full names/details remain available on product detail. Larger text must reflow rather than shrink. The Academy reference's separate login form does not override the approved one-account/context-switch design.

## 3. Design foundations

| Token | Value / usage |
|---|---|
| App background | #FBFCFF; light throughout |
| Surface | #FFFFFF |
| Main text | #11112A |
| Secondary text | #737991; verify contrast at intended size before production |
| Blue | #006EFF |
| Violet | #7135FF |
| Primary gradient | #006EFF → #4137FF → #A24DFF |
| Soft lavender | #F1EFFF |
| Border | #E9EAF4 |
| Success | #087C63, with a status label/icon |
| Nutrition accent | #E94383, decorative; never sole status indicator |
| Typeface | Bundled Manrope variable font, SIL Open Font License; original font unknown |
| Headings | 24–30px, bold/extra-bold; section headings 18px |
| Body | 14px with approximately 1.45 line height; normal controls 14–16px |
| Cards | 18–22px radius; light border and restrained shadow |
| Main controls | Rounded pill; at least 48px touch target in final implementation |
| Spacing | 8 / 12 / 16 / 20px rhythm; 16px phone gutters; shared panel padding 14px |
| Layout | Start at 390px; check 360 and 430, text scaling, safe areas and keyboard |

Reusable Flutter components: Brand, GradientText, ActionButton, Panel, SectionTitle, Tag, FeatureIcon, ArtBanner, InfoRow and WaveNav. Keep these as the shared source of visual decisions. Use vector Material icons for consistent crisp controls. The reference's colourful dimensional icons are approximated through coloured icon tiles, not copied as low-resolution fragments.

## 4. Home and navigation

Home order:
1. Original brand icon + Netz wordmark/tagline; notifications and avatar.
2. Search courts, locations and coaching.
3. Hero: Play More / Live Better, athlete at right, editable copy at left, Play Now action.
4. Tall Book a Court tile left; Coaching and Membership stacked right.
5. Academic, Events, Fitness & Nutrition and Store shortcuts.
6. **Venues near you**: horizontal suggestion rail immediately above **Play together**. Each card shows photo, venue/locality, sample distance, rating and from-price; tap opens venue details. Play together previews a hosted game with player count and seats left, with See games opening the full Games tab. Personal calendar follows.
7. Compact floating white navigation dock; a curved recess and blue–violet active bubble travel to the selected destination.

24 September user revision: **Home / Venues / Games / Tournament / Trainee**. Games replaces the central Booking tab, with a groups icon. Court booking remains available from Home and Venues. Use Venues consistently rather than alternating Courts and Venues. Trainee opens public academy discovery for everyone; it never reveals private records without a granted context. Profile is reached through the avatar. Games/community remains prominent on Home; Calendar is reached through Events, Profile and My Academy. Store is a Home shortcut.

Only the current destination is selected and raised. Games has no permanently raised treatment. Profile and non-tab destinations show no active bubble. Academy, staff and commerce detail screens retain a Back affordance. System Back must return within the flow rather than silently sign out. Production phase-one navigation must hide or deliberately explain unreleased Tournament/Store/Nutrition destinations; the full-vision prototype labels future concepts explicitly.

## 5. Account and access design

One login; personal NET Z is always available. Additional contexts appear only when returned by the authenticated server: Student, verified Parent + child + academy, assigned Coach/Teacher, assigned Umpire. All Super Admin, Super Academy Admin, branch/venue/commerce/operational management remains web-only.

- Avatar opens Profile when no additional access exists; otherwise it opens Your spaces.
- Always include NET Z · Personal. Show granted role and child/branch scope; do not show locked unavailable role choices as a promotion mechanism.
- An academic entry can use the reference's hero and rounded panel, but signed-in users choose a linked academic context rather than create another account/password.
- Public academies/coaches and academy ratings are discoverable without private access. Public discovery IDs never grant access.
- Production context changes must clear scoped caches, subscriptions, stale responses and protected back history. Revocation removes a context immediately, not the personal account.
- The Flutter prototype contains explicitly labelled **Prototype settings → Sample access scenarios** solely for review. It is not a production permission mechanism. No admin scenario exists.
- Public player/chat views exclude phone, email and DOB. Staff birthday reminders require consent and omit age/year.

## 6. Connected screen inventory

| Family | Prototype destinations | Interaction scope |
|---|---|---|
| Entry | Splash, Welcome, Terms | Animated brand reveal, browse prototype, explanatory sign-in controls; no credentials collected |
| Personal | Home, Profile, Settings, Notifications | Navigate services; reduced motion; load labelled sample access scenarios |
| Booking | Venues, Venue, Slots, Rentals, Checkout, Confirmation | Search/type filter, favourite, court/date/slot selection, unavailable slot, optional available rental, total, policy acknowledgement, simulated confirmation |
| Academy public | Academies, Academy profile, Coach profile | Programme/rating examples, enquiry feedback; no message sent |
| Academy private | My Academy, Calendar, Feedback, Fees, Credentials | Granted student/child view, progress, sample balances, break-request state, private feedback, invalid/demo credential artwork |
| Teaching | Coach/Teacher day, Attendance, Write feedback | Assigned batch, present/unmarked draft, local text feedback preview |
| Community | Games, Host, Game detail, Chat | Location/radius/skill filters, Nearby/My games/Hosted, seat counts, full state, pending request/withdrawal, explicit simulated acceptance, per-game private chat, leave game |
| Tournaments | Events, Event, Rankings, Player | Category chips, sample public score, illustrative ranking and sporting record |
| Umpire | Assignments, Score | Assigned sample match, tap score, undo; no full scoring rule engine or submission |
| Commerce | Store, Product, Bag, Order | Category/search, per-product quantities/prices, collection/delivery selection, simulated order |
| Other | Membership, Fitness & Nutrition | Future-service concepts with clear limitations |

There are 40 route states including Splash. A route count is not proof of complete product implementation. Some screens intentionally describe future interactions rather than simulate them incorrectly. Screen-level specification IDs remain in the existing screen map; the above names map to those responsibilities rather than replacing the domain contracts.

## 7. Domain rules retained in the visual design

- Shared court inventory must include public/reception bookings, academy classes, tournaments and closures. UI selection is not a reservation. Production requires server quote → hold → payment reconciliation → confirmation and failure recovery.
- Rentals are venue/time-specific; sold-out items are excluded from recommendations. Retail products/prices belong to E-commerce Admin on the web; venue rentals belong to scoped venue administration on the web.
- Checkout shows an itemised total and the actual venue's versioned terms before payment. The prototype's 24-hour cancellation example is not an approved operating policy.
- Academy offers monthly plans and session packages. Three eligible consecutive absences trigger follow-up; 30 days and at least three expected classes trigger inactivity review, never automatic account suspension.
- Approved training breaks freeze eligible unused training and release the seat; return is capacity-dependent. Coach recommends advancement; academy admin approves on web.
- Birthday reminders remain consented and staff-only. Festival/event entries do not reserve courts unless an authorised scheduling action does so.
- Hosting is distinct from court booking. A join request normally awaits host approval; prototype acceptance is explicitly simulated. Only accepted members may access the game chat.
- Rankings use all approved eligible results in the calendar year with equal event weighting. Doubles rank individuals and retain pair history. Actual points/ties policy remains open; illustrative scores are not final rules.
- Tournament age categories/cut-off dates are configured per event. Do not infer eligibility from a public age or expose DOB.
- Retail launch supports both branch collection and home delivery. Nutrition remains a later professional service, not automated medical advice.

## 8. Motion specification

| Element | Prototype treatment | Production expectation |
|---|---|---|
| Logo opening | 1.1s opacity/scale reveal; welcome follows at 1.6s | Use original icon; no distortion; allow immediate access and respect reduced motion |
| Screen change | 260ms fade + slight slide, ease-out | Correct forward/back direction and system gestures; avoid transition stacks |
| Main button | 110ms press scale to 0.975 | No delay in action; visible disabled/loading states |
| Slot selection | 180ms surface/gradient change | Show both text/check and colour; preserve focus/semantics |
| Bottom sheet | Native Flutter presentation | VoiceOver/TalkBack focus and dismissal verification |
| Score update | 180ms number switch | Never delay authoritative score or hide sync/conflict status |
| Reduced motion | In-app setting + device setting | Remove transforms/repeated motion; retain clear state changes |

No automatic carousel rotation or looping confetti. If an animated hero is added later, keep it light and pause it off-screen. Figma Smart Animate/timeline sequences have not been created because the connector is rate-limited.

## 9. Required state coverage before production

This prototype covers useful local interactions but does not replace these outstanding states and engineering checks:
- Loading/skeletons, no results, offline/stale data, retries and image failures.
- Booking conflicts, hold expiry, price/terms changed, pending/failed/duplicate/late payment, cancellation, refund and reschedule.
- Guardian verification, multiple academies, expired/revoked rights and cross-context data isolation.
- Real calendar recurrence, timezone rules, closures, festival configuration and birthday-consent changes.
- Commerce variants/sizing, stock race, mixed fulfilment, shipping/tax quotation, returns and refunds.
- Game approval/rejection/waitlist/capacity/co-host controls, moderation/report/block and retention.
- Tournament bracket/eligibility/withdrawal rules, full badminton scoring, service rotation, offline umpire recovery, referee approval and verified records.
- Text at large accessibility sizes, minimum touch targets, contrast, screen readers, keyboard, platform Back, gestures, low-end phones and real devices.

Acceptance evidence must say exactly what was run and on which platform. Do not describe this as a bug-free, secure or back-tested production application.

## 10. Assets and handoff

Prototype assets are local under `netz-mobile-prototype/assets/`:
- Original logo copied unchanged from the supplied NET Z icon.
- hero.png: generated blue-shirt badminton player with pale blue/lavender ribbons and negative space for editable copy.
- shop.png: generated unbranded racket, backpack, shoes and shuttle product scene.
- academy.png: generated racket/shuttle composition on a light lavender background.
- court.png and coach.png: reused from the existing local Expo design assets; illustrative, not verified venue/player photography.
- fonts/Manrope.ttf and OFL.txt: bundled open font and licence.

New imagery used the built-in image-generation tool. Source references remain unchanged. Product photography, people, venue photos, coach qualifications and merchant branding need real approved assets before launch. Do not represent generated imagery or sample ratings as customer evidence.

Implementation files: lib/design.dart (tokens/components/motion), lib/main.dart (prototype state/context/navigation), lib/discovery.dart (Home/discovery/academy/Store), lib/journeys.dart (booking, private academy and tournament flows), lib/games.dart (nearby games and Home venue rail). The README records launch/check commands and limitations. Review screenshots and test evidence are separate from this specification.

## 11. Prototype verification — 24 September 2026

Executed: Flutter 3.47.5 / Dart 3.13.4; analyzer reports no issues; 10 widget tests passed, including 39 non-splash route states at 360/390/430px and six main screens with 1.3× text scaling. Release browser build succeeded. Initial Home/Welcome/Venues/Academy/Store golden images were visually inspected. Running browser smoke confirmed Home → Booking → 6:00 AM selected / ₹400 → venue rental step. Preview is open at http://localhost:8092/ while the local server is running.

Evidence: netz-mobile-prototype/test-run.log, analyze.log, build.log, test/widget_test.dart and test/goldens/. Final lint correction added braces only. Golden images were created in this run and are review baselines, not prior independent approval. Native compilation/device tests, full accessibility audit, Figma editing and production backend/security verification remain unperformed or blocked as described above.

## 12. Nearby venues and hosted-game discovery — 24 September 2026

Confirmed user change: venue suggestions above Play together, and replace central Booking with Games. The personal application still supports court booking through Home/Venues. Games is visible to normal users; no academy/staff rights are required for public game discovery.

Games shows a manual sample-location selector (HSR Layout/Koramangala/Whitefield), 2/5/10 km radius and playing-level filters. Nearby results sort by sample distance. My games includes pending/accepted participation; Hosted contains locally created sample games. Cards show venue/locality/distance, day/time, level, doubles, host display name, confirmed-player count/capacity, seats left, court-confirmation state and a view/join action. Full games remain inspectable with joining disabled. Empty results offer filter reset. Location/distance data is explicitly synthetic; no GPS permission or real nearby query is implemented.

Seat counts include confirmed participants (including the playing host where applicable), not pending requests. Request → pending → host acceptance is distinct; chat stays private until acceptance. In the prototype a separate labelled control simulates acceptance; no request is transmitted. Capacity checks are local demonstrations, not concurrency enforcement. Game IDs isolate participation and chat state. Hosting does not reserve a court. Production needs authoritative location search, visibility restrictions, transactional seats, host/co-host moderation and live updates before release.

Research basis: Playo's official [joining guide](https://playo.freshdesk.com/support/solutions/articles/1070000107590-how-to-join-an-activity-) and [player-discovery guide](https://playo.freshdesk.com/support/solutions/articles/1070000107581-how-to-find-other-players-on-playo-) describe Games discovery, join requests, host acceptance and participant conversations. NET Z's card layout and radius choices are our design, not a claim to duplicate Playo's private implementation.

Revision verification, 24 September: 12 widget tests passed; analyzer clean; release web build succeeded. New checks cover nearby filtering, pending requests without seat consumption, per-game accepted membership/chat and full games. Layout sweeps retain 39 routes at 360/390/430px; seven major screens including Games pass 1.3× text checks. The Games review image and running browser Home venue rail / Games participant-and-seats cards were visually checked. No real location service, shared capacity backend or native device test is implied.


## 13. Compact layout and travelling curved navigation — 24 September 2026

Latest user instruction overrides the oversized reference proportions: retain the light NET Z brand direction with a denser, professional mobile layout. Shared typography uses 24px page headings, 18px section headings and 14px body text. Header logo was 34px in this revision (updated to 44px by §14); primary actions retain a minimum 48px height. Search/input vertical padding is 12px; panels use 14px padding. Home promo columns reduce from 316px to 252px; stacked promos from 152px to 120px each, growing with accessibility text size. Hero copy and artwork remain editable and content can expand. Venue photos and the Home suggestion rail are smaller; all game and booking actions remain available.

Navigation: inset white dock, rounded corners, fine outline and subtle shadow; 42px gradient active bubble sits in a shallow concave recess. The recess and bubble travel together to any selected tab over 380ms with ease-out cubic easing. Icons crossfade and labels change colour/weight; full tab cells remain tappable. Base overall navigation height is 87px versus the previous 108px; safe areas remain outside the dock and larger text increases height. Device/app reduced-motion preference makes all dock transitions immediate. Do not scale the entire app or cap system text scaling to achieve density.

Implementation remains the local Flutter concept; this change does not alter backend scope or the empty/blocked Figma status. Current execution results are in the prototype README and logs.

Compact revision delivery: all 13 widget tests passed; analyzer clean; release web build succeeded. Refreshed browser and exercised Home → Games → Home with the compact dock. Preview remains http://localhost:8092/ while the local server runs.


## 14. Locked reference sizing and Store composition — 24 September 2026

Latest user instruction: match the attached Home, Venues and Store proportions and maintain the same component scale for future features. Ignore the navigation in those images: retain the modern animated floating dock from §13. New untouched reference copies are `design/reference-2026-09-24/{home,venues,store}.png`. These establish the composition inside the phone; hardware, status bar and outer frame are excluded. Original reference art is flattened, so editable reconstruction and replacement photography are not pixel-identical source assets.

The code sizing contract is `MobileSize` in `netz-mobile-prototype/lib/design.dart`. New features must reuse this contract, shared components and text styles; an intentional exception must be documented and checked at 360/390/430px plus larger text. Do not disable accessibility scaling to force a match.

| Element | Shared reference size / rule |
|---|---|
| Reference viewport | 390 logical pixels; no phone hardware in content |
| Page gutters / standard gap | 16 / 12px |
| Card radius / standard padding | 18 / 14px |
| Page / section / body / caption | 24 / 18 / 14 / 12px |
| Header brand icon | 44px; wordmark 27px |
| Main / compact touch target | 48 / 44px; visual compact buttons may be smaller inside the target |
| Home feature pair | 252px base tall tile, 120px each stacked tile; expand with text scale |
| Home / Store reference banner | Full content width; approximately width/1.75 or width/1.9 with a 194px minimum; expand for large text |
| Store categories | Six icon tiles, minimum 60px height; shared rail gives Accessories 1.25× width to keep its label intact, with horizontal scrolling when narrow or at larger text |
| Store products | Three cards at normal 390/430px; two below 330px available width or above 1.15× text; 8px card gaps |
| Product content | Shared image aspect ratio, title/description slots, aligned price and 44px quick-add target |
| Navigation | Existing compact floating animated dock; no reversion to reference wave |

Store order: header and bag count → title/subtitle → search/filter → Better Gear / Brighter Play banner → All/Rackets/Shuttles/Shoes/Apparel/Accessories tiles → featured product cards → Special Offers panel → Popular Brands row. Cards show independent product photographs, save control, sample brand/title/description/price and quick-add. Product detail, bag totals, category/search, saved state, full catalogue sheet and brand empty states are interactive local demonstrations. The featured default includes racket, shuttles and shoes; other categories have sample products. No live discount, brand partnership, order or inventory claim is made. Brand names are plain typographic reference labels; generated unbranded product photography is not official manufacturer photography. Product photos live in assets/product-racket.png, product-shuttles.png and product-shoes.png.

Home retains the added venue suggestions above Play together. Venue cards use compact side-by-side photos/details, labelled amenities and a price/booking action row that wraps for larger text. Latest navigation and access rules are unchanged. All prototype services remain local fixtures; Figma remains empty/blocked.

Reference sizing revision delivery: release web build succeeded; running browser Store categories, product cards, Special Offers and Popular Brands visually checked. Local preview server was restarted on localhost:8092. Fourteen widget tests and analyzer passed; no production service or native-device verification is claimed.


## 15. Badminton imagery and icon refresh — 24 September 2026

The latest user screenshots identify the Home Court/Coaching/Membership tiles, Venues navigation glyph and venue filter icons for improvement. Preserve §14 sizing and the existing animated dock. Home uses new generated court-and-shuttle artwork (`assets/court-tile-v2.png`) and a full-colour badminton coach (`assets/coach-tile-v2.png`); Membership uses an editable tilted navy NET Z card over lavender. The stacked tiles stretch to the full column width, with pale text-safe overlays. These are illustrative images, not verified venue or coach photographs.

Use `NetzIcon` from lib/design.dart throughout the prototype. Its vector painter supplies a feather shuttlecock and an oval strung badminton racket without a ball. Legacy sports icon identifiers are mapping keys only; they must not render the original tennis racket-and-ball glyph. The Venues dock uses a shuttlecock, Store uses distinct racket/shuttle symbols, Indoor uses a roof, and Premium uses a premium badge. Future screens must reuse this renderer and the established component sizing.

All 14 widget tests passed after the width/contrast correction, including route sweeps at 360/390/430px and seven larger-text screens. Home tiles, Venues and Store review images were inspected. Final analyzer/build/browser results are recorded in the prototype README and delivery state. No native/backend verification is implied.

Badminton refresh delivery: final analyzer clean, release web build succeeded; refreshed running browser Home tiles and Venues icons/filters visually verified. All 14 widget tests passed.


## 16. Service-specific Home icons and image contrast — 24 September 2026

Latest user correction: Book a Court must use a court icon; Coaching must use a coach icon. A generic shuttle is not appropriate for these two service tiles. `NetzIcon` now includes service vectors: court boundary/service markings/net, and a coach silhouette with whistle. Home passes the actual promo icon rather than overriding it with a shuttle. Store equipment and the Venues dock retain their established badminton glyphs.

The court photograph is presented with a deep navy top gradient and white title/copy, replacing the washed-out pale overlay. Coaching keeps its full-colour portrait and a pale text-safe left area with a 30px service badge. Membership uses the same badge size. Existing image assets are reused; this revision changes their presentation, not their source pixels. Compact tile dimensions, profile permissions, actions and dock motion remain unchanged.

All 14 widget tests passed; analyzer clean. Home tile review image visually checked. Final release-build and browser evidence recorded in prototype README/delivery state.

Service-icon revision delivery: release web build passed; refreshed running browser Home visually checked for court/coach icons and court contrast.


## 17. Profile-picture onboarding — 24 September 2026

After successful account creation, the product must ask the user to choose an illustrated avatar, select a gallery photo or take a camera photo. Prototype entry: Welcome → Explore the prototype → Choose your look → Continue to NET Z. The separate Explore Netz hero remains guest browsing. No real account is created by this preview. Profile → Edit profile photo reopens the same editor with the saved choice.

Six original flat vector characters are defined in `lib/avatars.dart`: Arjun, Dev and Kabir (male); Maya, Tara and Riya (female). All six are available to everyone; selection never infers or writes gender. Pastel backgrounds, varied skin tones/hair, sports tops, consistent silhouettes and blue/violet accents follow the shared compact system. Assets are editable CustomPainter vectors, not image-generation output or external stock. Names identify illustrations, not account names. Do not gate characters by account gender.

Editor: identity heading → circular live preview → labelled three-column/two-row avatar grid → Gallery/Camera actions → Save/Continue. Selection has a border and checkmark as well as colour. Personal photos support centred circular framing and a 1–2× zoom control. A separate save commits the draft; cancelling leaves the saved choice unchanged. Selected picture is reused in the header and personal Profile. Continue is disabled until a choice is made. Role/context switching remains separate from editing personal identity; academy grants and admin restrictions are unaffected. Motion respects reduced-motion settings; screen scrolls at larger text sizes.

Gallery and Camera are connected to Flutter's image_picker, requested only after tapping the corresponding action. iOS purpose strings were added. Browser capture availability depends on the browser/device; Gallery remains a fallback. Picker cancellation preserves the draft. Invalid/oversized images display a retry message. Current prototype limits are 5 MB and 16 megapixels, then a maximum 768px side; decoded pixels are re-encoded to PNG without copying source EXIF metadata. Zoom is local presentation state. Photos and avatars remain in memory for the session: no server upload, permanent storage, account link, live public profile or production authentication is implemented.

Production requirements: authenticated own-profile write, durable avatar ID/photo object and crop, server-side type/decode/size enforcement and metadata stripping, removal/replacement/retention rules, thumbnail derivatives, junior/guardian visibility policy, Android activity-destruction recovery for the picker, device camera/gallery/permission-denial checks, and secure storage/access controls. Native builds, camera hardware and process-recovery behaviour remain unverified. Do not describe a local photo choice as an uploaded or permanently saved account photo.

Verification: 17 widget tests pass. New tests cover six-avatar selection/explicit save/cancel preservation, picker cancellation/invalid input, and decoded-photo save with an injected picker. Layout coverage adds this screen at 360/390/430px and 1.3× text. The new profile-photo review image was visually inspected. Native picker/camera interaction is not established by injected widget tests. Final analyzer/build/browser results are recorded in README/delivery-state.

Implementation reference: Flutter-maintained [image_picker](https://pub.dev/packages/image_picker) and its [web implementation](https://pub.dev/packages/image_picker_for_web), consulted 24 September 2026.

Profile-picture delivery: final analyzer clean and release web build passed. Local preview restarted on 8092. Browser showed all six avatar choices and Gallery/Camera controls; saved Dev avatar visually confirmed in the app header. Real file chooser/camera hardware not exercised.


## 18. NET Z opening motion from supplied recording — 24 September 2026

User supplied `D:/#GrowB/TVSB/NET Z/start.mp4` and explicitly requests their Z symbol appearing first, moving right while NET appears, and settling as NET Z in brand colours. Inspected the opening sequence with timestamp-based video extracts (FFmpeg seek); frame-index sampling produced inconsistent times in this recording, so only timestamp extracts inform timing. Review evidence: `design/playo-opening-review/opening-timing.jpg` and `timestamp-detail.jpg`. Approximate observed sequence: symbol alone around 2.0–2.8s of the recording, letters assembling around 3.0–3.5s, completed wordmark through about 4.0s, next screen around 4.25s. The phone's launch transition precedes this; it is not included in our in-app animation.

The replacement uses original NET Z logo alpha tinted white, uppercase white NET, and blue→indigo→violet brand background. No Playo logo, text or green artwork is embedded in the app. The requested composition/movement is recreated, not a claim of pixel-identical timing across devices. `lib/brand_opening.dart` owns the progress-based lockup and colours.

Timeline (2300ms): symbol fades/scales gently during 0–184ms, holds centrally; 897–1541ms Z translates 59 logical pixels right with ease-in-out cubic. N/E/T reveal in staggered intervals overlapping this movement, each with an 8px settling translation. Final lockup is established by about 1564ms and held until transition to Welcome at 2300ms. Logo 56px, NET 44px, lockup centred in a 200×76 box. No tagline or extra loading UI. Brand artwork uses fixed proportions while accessible semantics announce NET Z. Reduced motion shows the finished lockup immediately without spatial animation. Existing navigation and the rest of the app remain unchanged.

Settings → Replay welcome & logo replays the same sequence. This implements the Flutter in-app opening; native OS launch screen matching, cold-start behaviour and real iOS/Android timing/performance remain unverified. No artificial backend-ready claim is made.

Verification: 19 widget tests passed, including intermediate/final logo positions, staggered letter opacity, immediate reduced-motion lockup, single Welcome handoff and three review frames (`opening-symbol`, `opening-reveal`, `opening-lockup`). These frames were visually inspected. Existing 40 non-splash routes/layout and avatar tests remain passing. Final analyzer/build/browser evidence is recorded in README/delivery-state.

Opening-motion delivery: analyzer clean, release web build passed; running browser Settings replay showed white Z on gradient and automatically reached Welcome. Intermediate/final frames checked through widget evidence. Native-device timing remains unverified.


## 19. Canonical brand name and lockup — 25 September 2026

Latest user correction: visible brand spelling is **Net Z**, with a real space; never Netz/NetZ. Shared headers/welcome/profile-photo use the text **Net**, a 9px gap, then the original coloured Z symbol as the final letter; tagline below. The miniature membership card uses the same order with a 5px gap. The symbol is not placed before a redundant wordmark. Opening animation now reveals title-case **Net** before the white Z symbol, retaining its separation, movement and 2300ms timing. Plain text (welcome, buttons, profiles, sample venues, commerce and tournament labels), accessibility names and platform/browser display labels use Net Z. Technical package/class identifiers and historical reference artifacts are not brand copy and remain intact.

Nineteen widget tests passed; analyzer clean. Updated Welcome, profile-photo and opening lockup review images visually inspected. Future UI must reuse Brand and this spelling. Final build/browser evidence is in README/delivery-state.

Naming revision delivery: final 19 widget tests passed, analyzer clean and release web build succeeded. Welcome text/logo checked in running browser; membership lockup reviewed in Home-tiles golden. Final preview refreshed.

## 20. Connected app UI and motion refinement — 3 October 2026

The owner requested a professional complete-app UI review and creative animation. Current implementation and review evidence are in `NET_Z_UI_Review.md`. This covers 29 implemented connected screens/states; it does not claim the full future screen inventory exists.

Reuse `MotionReveal`, `NetzMotion` and `RallyHeader` from the shared design library. Entrances settle over 380–555ms, translate at most 12px, and do not replay on ordinary data refresh. Rally headers draw court/flight-line decoration once over 900ms. Routes use a short fade/slide; button label changes and profile-avatar selection borders animate gently. Respect reduced-motion and accessible-navigation preferences; do not add infinite decorative loops.

Games, Live, host, login/registration and support share the new header treatment. Profile uses a lavender identity panel; empty states have contextual icons and useful next actions. Shared chip text is explicitly dark, focused inputs have a violet outline, secondary text is darker, and secondary page bars align to the content width. Booking date choices show both weekday and date without oversized selection ticks. Home/Venues/Store reference proportions, the opening logo, dock, brand order and service icons remain authoritative under §§14–19. This is a refinement of those rules, not a replacement reference.


## 21. Connected app visual redesign — 3 October 2026

The owner supplied the previous Tournament screen and explicitly requested a complete, more attractive and professional UI. This supersedes the prior refinement-only treatment for the connected Flutter app. The direction is an editorial sports club: cool off-white canvas, white surfaces, deep blue ink, electric-blue actions and restrained lime highlights for live scores. Original Net Z brand order, logo opening, custom badminton/service icons and the travelling dock remain intact.

Shared `ClubHeading` adds a small contextual eyebrow, strong headline and clear supporting copy. `ClubHero` separates foreground text from illustration using a dark scrim, sizes from its content and reflows with text scaling. Home, Training and Store use this treatment; search, service tiles and category/product grids retain the shared compact spacing and reference column proportions. `MobileSize` remains the sizing authority. Buttons have 14px corners, blue surfaces and press/label motion; inputs use white fills and clear blue focus borders. Rally headers use a light court-line treatment for Games, host, authentication and support.

The match centre replaces stacked team rows with a head-to-head scoreboard, large lime scores, team markers and a clear demo status. Score changes fade/scale over 240ms; reduced motion is immediate. Upcoming events and community games use date tickets. Venue cards group imagery, court information, price and a compact slot action. Profile is a personal identity card with an outlined avatar and explicit picture-edit action. These are presentation changes over the existing connected API; no fabricated match video, reviews, prices, account statistics or new production capabilities are implied.

Use finite entrance motion, preserve focus and semantics, and verify shared changes at 360/390/430px plus 1.3× text. Current verification and render paths are recorded in `NET_Z_UI_Review.md`; historical evidence above does not verify this redesign.


## 22. Academy 3D visual direction — 11 November 2026

The user explicitly prioritises academy, coaches, batches and colourful 3D PNG imagery. The academy now has mint, peach, lavender and butter-yellow surfaces, an illustrated gradient hero, three clear shortcuts (Batches / Coaches / Progress), and Explore / My training / Coaches sections. The dock destination is now **Academy**. Preserve Net Z lockup, original opening and travelling dock, `MobileSize`, semantic service vectors and accessible reflow.

`AcademyArt` displays three generated transparent PNGs: coach with whistle and shuttle, badminton group/calendar, and progress trophy/steps. These are illustrations, not real person photos or proof of achievements. `AcademyHero` uses finite 650ms scale settling plus shared entrance motion; reduced motion renders settled content immediately. Real text stays in Flutter, with no text baked into icons. Add icons from this matching family rather than mixing unrelated clipart. Exact prompts and generated asset provenance are in `netz-mobile-prototype/assets/academy-art.md`.

New connected views include batch details, timetable/history, leave request, progress journal, coach studio, attendance and skill assessment. No made-up performance numbers or live class dates; stats reflect saved records and empty states explain the next action. Eleven academy states were rendered at 360/390/430px and normal/1.3× text, scrolled and visually inspected. The full Flutter suite passed 38 tests. Backend and release evidence and unresolved academy workflows are recorded in `NET_Z_Academy_Build_Status.md`.


## 23. One-class switching — 11 November 2026

Reuse the academy batch PNG, shared spacing and animated page primitives for the flexible-class picker. Show a clear “N of 3 switches left” panel and no-rollover/first-of-month copy. Students open the picker from an upcoming class, filter time of day, select an available matching class, and confirm both old and new times. The regular batch remains unchanged. Empty/exhausted states retain the source class; selection uses both a check icon and mint background. Three picker states were checked at 360/390/430px and 1.0/1.3× text. Rules and evidence: `platform/ACADEMY_CLASS_SWITCHING.md`.

## 24. Enrolled student workspace — 11 November 2026

The latest user instruction supersedes §22's discovery-first layout for enrolled students. An authenticated learner with at least one **active batch membership** opens directly into **My Academy**. Do not show Explore, public discovery chips, or public Batches/Coaches shortcuts in that workspace. An enquiry or requested/declined/withdrawn membership does not establish enrolment; people without an active membership retain discovery. Reevaluate membership on account refresh without requiring relaunch.

Use a personalised pastel hero with existing coach PNG, a prominent butter-yellow **Coach reports** card with the actual report count, and compact two-column toolkit cards: Timetable, Attendance, My progress, Switch a class, Leave requests and Updates. Follow with the next scheduled personal class, monthly switch allowance, own batch/coach cards, history and support. Preserve shared sizing, finite entrance motion, reduced-motion handling and original dock. Reports are private, ordered newest first and include saved skill ratings/advice, author, batch and date; earlier application notes also remain accessible. No report count represents unread status. Empty states must say no report has been recorded rather than inventing achievements or feedback.

Attendance opens History directly with completed-class counts for present, late, absent, approved leave and unmarked. Leave history shows saved decisions/reasons and links to upcoming classes for a new request. These are connected views of existing records, not new paid-plan, guardian, certificate or direct coach-chat capabilities. Implementation and verification: `NET_Z_Academy_Build_Status.md`.


## 25. Student competition records and umpire workspace — 11 November 2026

Academy gains a prominent **Matches & rankings** card using the existing 3D trophy. Match history separates Tournament / Test / Trial, shows saved game scores and explicit pending/final/bye results; ranking cards use the actual derived season total. Keep training assessments and training-match scores separate from tournament ranking points. Honest empty states explain missing records and guest identities.

Coach studio links to **Test & trial matches** using the matching 3D coach/calendar imagery. Tournament links to draws, season rankings and an umpire-link opener. Preserve original dock/branding, shared `MobileSize`, `NetzIcon`, finite motion and reduced-motion support. Scoring uses a dark navy, two-column scoreboard with large lime numbers, visible Side A/Side B and player names; pair names wrap. Point actions remain disabled while a request or retry is pending. Browser umpiring uses the same visual family and works without app installation or account login, subject to reachable deployment.

Web organisers receive a Tournaments & matches section with entry previews, round cards through the final, individual link controls and result approval. Do not place admin tournament management in the native app. Nine new Flutter competition states were rendered at 360/390/430px and normal/1.3× text with scrolling and visually reviewed. Detailed implementation, demo rulebook and limits: `platform/COMPETITIONS.md`.


## 26. Home 3D illustration direction — 11 November 2026

The user's latest Home screenshot requests replacement of the photographic banner and service-card imagery with colourful, professional 3D icon images. This supersedes §21's photo treatment **for connected Home only**. Use the four transparent PNGs `home-play-3d`, `home-court-3d`, `home-coaching-3d`, and `home-member-3d`: badminton rackets/shuttle, miniature court with location pin, whistle/tactics board, and membership passes/rosette. Do not substitute tennis imagery or generic unrelated service symbols.

`connected_home_art.dart` owns `HomePlayHero`, `HomeArt` and the updated `ServiceTile`. A lavender/mint hero places illustration beside readable text, above a full-width blue action. The tall court card is mint, Coaching peach and Membership lavender. Retain the reference two-column service arrangement and `MobileSize.homePromoHeight` (252 at normal text); do not enlarge the cards to accommodate decorative art. Text and images use separate layout space, small tiles retain semantic `NetzIcon` headers, and decorative PNGs are excluded from duplicate accessibility announcements. Labels/brand remain native Flutter text and the original brand lockup/dock stay unchanged.

Art settles from .92 scale to 1 over 600ms, respecting reduced motion. All four originals are 1254×1254 RGBA PNGs with real transparency, copied unchanged into the app bundle. Built-in imagegen provenance and exact prompts: `netz-mobile-prototype/assets/home-3d-art.md`. No coach portrait or venue photo is presented as part of these decorative icons. Verification and updated review images: `NET_Z_UI_Review.md`.

## 27. Games 3D illustration direction — 11 November 2026

The latest Games screenshot requests colourful, professional 3D icon images. Replace the drawn rally banner on Games and Host with matching transparent community and calendar illustrations; replace the flat empty-state shuttle with a discovery illustration. `connected_games_art.dart` provides mint/blue/lilac and lilac/peach headers, a blue/violet illustrated hosting action, and a pale-blue empty card. Use `games-community-3d.png`, `games-host-3d.png` and `games-discover-3d.png`, generated with the built-in image tool. Exact prompts and source paths: `netz-mobile-prototype/assets/games-3d-art.md`.

Keep native readable labels separate from decorative art, shared `MobileSize` spacing/radii and meaningful `NetzIcon` controls. Reuse `HomeArt` for finite 600ms settling and reduced-motion handling. Original branding and animated dock remain. Preserve game filters, hosting navigation and the explanation that a proposed venue still requires a separate court booking. Illustrations are not evidence of actual players or confirmed games. All three originals are 1254×1254 transparent RGBA PNGs. Verification: `NET_Z_UI_Review.md`.

## 28. Match centre 3D illustration direction — 11 November 2026

The user's two Tournament screenshots request the same colourful professional 3D treatment. `connected_match_art.dart` introduces a mint/blue/lilac banner with a broadcast shuttle and compact illustrated actions: gold trophy/bracket for Tournaments & rankings, cobalt whistle/chain links on lavender for Open umpire link. Upcoming demo events reuse the trophy alongside their native date ticket. A small broadcast shuttle replaces the scorecard's flat decorative shuttle. Keep the dark scoreboard, readable lime scores, real player names and actual data/status labels.

Three new transparent originals (`match-live-3d.png`, `match-trophy-3d.png`, `match-umpire-3d.png`) are 1254×1254 RGBA PNGs. Built-in imagegen prompts/source paths: `netz-mobile-prototype/assets/match-3d-art.md`. Use shared `MobileSize` spacing/radii, existing `HomeArt` 600ms finite settling/reduced motion and `NetzIcon` controls. Art remains decorative; labels/dates/scores remain accessible Flutter text. Original Net Z opening, lockup and dock remain. Navigation, registration-interest semantics, scoring permissions and demo-ranking boundaries are unchanged. Reflow/release evidence: `NET_Z_UI_Review.md`.

## 29. Home community and personal activity cards — 11 November 2026

The latest screenshot requests replacing the repeated flat shuttle in Home's Play together empty state and Your game plan card. Use `HomeInvitationCard` in `connected_home_art.dart`: native title/copy beside a separate 88×96 decorative illustration, then the existing full-width action. Play together uses the existing community PNG on mint; Your game plan uses a new lilac planner/clock/shuttle PNG on lilac. Preserve personalised/guest copy and navigation, native labels, shared Panel/radius/gap/button sizing, original brand/dock, and finite reduced-motion-aware `HomeArt` settling. Do not change every shared EmptyCard or replace populated game data.

The new `home-planner-3d.png` is 1254×1254 RGBA with real alpha, generated using built-in imagegen and copied unchanged. Exact prompt, saved/source paths and reused community provenance: `netz-mobile-prototype/assets/home-activity-art.md`. Check guest/signed-in identity states and lower-Home reflow at 360/390/430px and 1.0/1.3× text. Evidence: `NET_Z_UI_Review.md`.

## 30. Venues and court booking illustrations — 11 November 2026

The latest Venues instruction requests colourful professional 3D images while explicitly keeping original venue photographs. `connected_venue_art.dart` supplies a mint/blue/lilac discovery header using the existing Home court/location icon. VenueCard on Venues and Home must retain its original 88×88 `assets/court.png` photograph; do not substitute decorative 3D art for venue photography. Court booking uses a matching decorative illustrated header with the indoor hall. Search descriptors use meaningful custom vector icons and mint/lilac/blue colours. Preserve shared dimensions/prices and backend inventory, dates, availability, quote/hold flows and branch identity.

Use the new `venue-indoor-3d.png` transparent 1254×1254 RGBA original and existing `home-court-3d.png`. Generated hall is a generic decorative illustration, not a verified real-branch photograph or amenities claim. Exact built-in imagegen prompt and provenance: `netz-mobile-prototype/assets/venue-art.md`. Keep native text, prices and action labels separate from illustrations; shared radii/spacing, meaningful `NetzIcon` search control, finite/reduced-motion-aware `HomeArt`, original branding and dock remain. Verify 360/390/430px and 1.0/1.3× text, search no-results/filtering, and View slots opening the selected venue.

## 31. Original-logo badminton opening — 12 November 2026 (superseded by §32)

The user's latest three references explicitly request a complete replacement of the opening animation with badminton and shuttlecock motion and the exact supplied logo. This supersedes the earlier 2300ms white-symbol/title-case-Net reveal **for launch and replay only**. Use the full colour owner-supplied wordmark directly (`net-z-original-wordmark.png`) to preserve its lettering and Z geometry exactly; do not approximate it with a font or regenerate it. Source/copy hashes and provenance: `netz-mobile-prototype/assets/original-wordmark.md`. Ordinary UI spelling remains Net Z and the existing app header/dock lockup remains unchanged.

The new 3200ms `BrandOpening` has one controlled racket swing, incoming feather shuttle, contact accent and outgoing tapered flight trail over a restrained perspective court. Blue/violet gives way smoothly to white before the original colour wordmark is revealed, followed by “Pinnacle of badminton”. The racket, string bed, shaft, feathers and cork are native Flutter canvas geometry; never use a tennis ball. No repeating particles, flashing strobe or endless loading animation. Preserve image aspect ratio and separate native tagline text from the source logo.

Launch/replay provide a 48px-minimum Skip intro target. Reduced motion shows the settled wordmark without the rally and hands off after 450ms. Connected launch and replay use the same duration source and guard completion/skip against duplicate handoffs. Prototype timing is updated to the shared 3200ms duration. Verify normal/skip/reduced launch, replay route preservation, 360/390/430px at 1.0/1.3× text, intermediate frames and final source fidelity. Review evidence and animated preview: `NET_Z_UI_Review.md`.


## 32. Original-logo contour assembly — 12 November 2026

The latest user instruction explicitly removes badminton/shuttlecock content and requests a complete creative professional animation using the supplied logo, with tracing allowed. This supersedes §31 for launch/replay. Remove the racket, shuttle, court, strike/trail and sports tagline from the opening. Do not change sporting features elsewhere in the app.

Use a 3000ms sequence on pearl-white with faint blue/violet edge light: trace the original Z contours, assemble its three coloured pieces centrally, move the symbol to its original position while NET reveals in sequence, pass one restrained light sweep across the logo, then settle on the intact supplied full-colour wordmark. Native supporting copy is “PLAY. CONNECT. GROW.” The finished frame uses the original image directly, not a replacement font or AI redraw. Uppercase lettering and source colours remain part of the supplied artwork; ordinary UI copy remains Net Z.

`brand_contours.dart` contains seven contour paths generated from the source with subpixel-at-display approximation (0.8 source-pixel contour simplification). They clip the original image during motion, preserving its interior colour gradients. `tool/trace_brand_contours.py` reproduces the masks without editing the PNG. The final frame bypasses masks and uses the unmodified source. Provenance: `assets/original-wordmark.md`.

Keep 48px-minimum Skip intro, single guarded completion, shared launch/replay/prototype duration and reduced motion showing the final logo immediately with a 450ms handoff. No loop in the app. No flashing or sustained particle motion. Check 360/390/430px at 1.0/1.3× text, intermediate frames, skip/replay route preservation and reduced motion. Original header/dock and venue photos remain. Latest rendered preview and evidence: `NET_Z_UI_Review.md`.

## 33. Logo-only guide proposal — 13 November 2026 (superseded by §34)

The user requests a complete professional logo brand guide for **Net Z**, tagline **Pinnacle of Badminton**, plus **Net Z Academy**. This is an artifact design request; it does not instruct replacement of the live app logo or opening. Sections 19 and 32 remain the implementation authority for their existing surfaces.

Proposed family uses Manrope ExtraBold 800 for title-case Net, the three-part Z on the right, Manrope Bold 700 for a centred tracked ACADEMY descriptor and Medium 500 for the title-case tagline. Includes primary, tagline, academy, academy-with-tagline and symbol signatures, each in colour/black/white. The Z is a smoothed tracing of the supplied transparent icon with reconstructed blue/indigo/violet gradients, not the recovered original vector or a pixel-identical colour reproduction. Unchanged original PNGs are included separately.

Deliverables: ten-page `output/net-z-logo-brand-guide/Net-Z-Logo-Brand-Guide.pdf`, 15 outlined SVGs, 15 transparent 3000px-wide PNGs, preview, font/OFL licence and README; all packaged in `output/Net-Z-Complete-Logo-Kit.zip`. Reproducible authoring source: `design/brand-guide-2026-11-13/build_brand_guide.py`. Palette: ink #111A45, blue #168BFF, indigo #3436FF, violet #9A52EE, white #FFFFFF. Guide covers clear space, working minimum sizes, approved-background proposals and misuse. These design choices remain proposed pending user feedback. No runtime/UI changes or new app test claims accompany this artifact.

## 34. Exact original logo and separate signatures — 13 November 2026 (artifact method superseded by §35)

Latest user correction is explicit: the attached logo must remain **exactly the same**. Do not replace the original uppercase NET with a font, trace or regenerate the Z, or reconstruct its gradients. **NET Z + Academy** and **NET Z + Pinnacle of Badminton** must be two separate logos; no combined Academy-plus-tagline signature. This supersedes all §33 lettering/tracing and combined-signature proposals. Ordinary written brand names remain Net Z and Net Z Academy.

Corrected kit: `output/Net-Z-Exact-Logo-Brand-Kit/`, packaged as `output/Net-Z-Exact-Logo-Brand-Kit.zip`. Fourteen-page guide, two standalone native 2172×960 PNGs, two placement PDFs, two hybrid SVGs, both unchanged source images, fonts/licences, README and source manifest. New lockups embed the entire supplied 2172×724 PNG at x=0,y=0, then add one descriptor below. Pixel equality verifies every original source pixel in the top 724 rows of both native PNGs. Both attached originals are copied byte-for-byte, including the original blue reference's lowercase badminton. New colour tagline uses title-case **Pinnacle of Badminton**. The source artwork background remains opaque; hybrid SVGs embed the original PNG and outline only the new descriptor. They are not full-vector masters.

Supporting font recommendation: **Sora** primary (600/700 headings, 500 Academy), **Manrope** secondary (400 body/tagline, 500/600 emphasis), **IBM Plex Mono** tertiary (400/500 numbers, schedules and short labels). These fonts do not claim to identify or replace original NET lettering or the original blue tagline font. New descriptor baseline is y=800, optical centre x=1092.5: tagline Manrope400 size84 tracking6; ACADEMY Sora500 size88 tracking24, both #111A45. Guide includes typography specimens, source-sampled supporting colours, 0.20H clear space, minimum widths, native-resolution limits, source fidelity and file-use rules. Authoring source: `design/brand-guide-2026-11-13/build_exact_brand_guide.py`.

Existing app/header/opening assets are not changed by this artifact task. Do not describe the new supporting font recommendations as deployed UI typography.

## 35. Native vector logo restoration and separate identities — 13 November 2026

Latest user explicitly authorises tracing or creating the attached logo to match it, rejects using an image of the logo as the output, permits colour options, and requests a professional complete logo guide with primary/secondary/third fonts. Preserve the supplied **uppercase NET Z** letter shapes, fold and symbol; do not substitute title-case Net or a new NET font. This instruction supersedes §34's prohibition on tracing and embedded-raster delivery method. **Academy and Pinnacle of Badminton remain separate logos, never a combined descriptor.** Existing app assets remain unchanged.

Native vector restoration: seven exterior contours from the large attached colour source, a separate N ribbon boundary, source-fitted editable gradients and outlined descriptors. No embedded raster in SVG/PDF/guide. Exact source NET font is unknown; the additional limited **Net Z Signature** TTF encodes only traced N/E/T/Z and a full-mark U+E000 glyph, for monochrome use, not a full invented alphabet. Supporting fonts remain **Sora** primary (Academy Medium 500), **Manrope** secondary (Pinnacle Light 300), **IBM Plex Mono** tertiary. Tagline uses requested title case, while the blue source reference has lowercase badminton; the original tagline font is not claimed identified.

Latest deliverable folder/ZIP: `output/Net-Z-Vector-Logo-Brand-Kit`. Four signature types (Pinnacle, Academy, master, Z symbol) × six colour options (original gradient, frost, navy, black, white, electric blue), each in SVG/vector PDF/3600px transparent PNG. Fourteen-page native-vector guide in `01-Guide/`, fonts/licences in `05-Fonts/`, trace data and validation in `06-Editable-Source/`. Authoring script: `design/brand-guide-2026-11-13/build_vector_brand_kit.py`. Clear space 0.20H. Final contours closely follow the source; gradients are reconstructed rather than pixel-identical or recovered original vector artwork. Treat these distinctions accurately when handing off or implementing later.

## Administration web app · 14 November 2026

Use visible labels with locally bundled Material icons for navigation, branch tasks, document types and row actions. Reuse approved 3D artwork on the workspace launcher. Desktop uses a compact sidebar and title bar. Phones use a bottom dock and a More sheet when the operator has additional workspaces. Branch selection, student search and document viewing are available within Academy desk. Student details expand from a portrait and batch summary. Use actual profile images or initials and show missing contact information explicitly.

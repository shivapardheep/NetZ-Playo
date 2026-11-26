# Net Z UI and motion review

3 October 2026. Review of the implemented connected Flutter app. This does not claim that the unbuilt master-plan screens or production services are complete.

## Delivered redesign

The owner supplied the old Tournament screen and requested a complete visual change. The connected app now uses a modern sports-club direction: cool off-white canvas, crisp white surfaces, deep ink, electric-blue actions and lime score highlights. This replaces the earlier refinement-only treatment; see UI direction §21.

- Editorial headings and dark photographic heroes on Home, Training and Store; clearer venue cards with price/slot actions; date tickets for games and events.
- A head-to-head match centre with animated numeric scores, team markers and explicit demo status. Public viewers never see assigned umpire controls.
- A new profile identity card, consistent white form fields, blue focus borders, 14px action buttons and light illustrated headers for Games, hosting, login/registration and support.
- Shared finite content entrances, route fades/slides, button-label changes and avatar selection motion. Scores fade/scale for 240ms. The original Net Z opening and travelling curved dock remain in place.
- Reduced-motion and accessible-navigation preferences suppress spatial motion. No new perpetual decorative loops. Secondary page bars remain constrained to the content width and the activity tab strip keeps the active category in view.
- Shared `MobileSize`, compact service/category/product proportions, original artwork and custom `NetzIcon` sport/service vectors are retained. All administration remains web-only. The backend contract is unchanged.

## Review coverage

30 captured screens/states: Home, Venues, Games, Live/umpire controls, public Live within the complete app shell, Trainee, Store, login, registration, signed-in profile, guest profile, profile photo, booking selection, held checkout, hosting form, game detail, academy enquiry, bag, empty calendar/orders/notifications, support, unassigned coach, populated bookings/orders/academy/notifications, resumable checkout, host management and assigned coach.

The review sweep verifies these at 390px with normal text and 360px with 1.3× text, including scrolled content. Existing main-screen and checkout sweeps continue to cover 360/390/430px at 1.0/1.3× text. These are Flutter widget renders with synthetic fixtures; the screens do not imply real customer records.

The redesign passes all 35 Flutter tests (`redesign-test.log`), with intentionally regenerated golden images and no overflow exceptions. Analyzer is clean (`redesign-analyze.log`). The expanded 30-state review, including public navigation to Tournament and absence of umpire controls, passed separately (`redesign-review.log`). All rendered screens were visually reviewed. The release web build passed in 91.4 seconds (`redesign-build.log`). The local server on 8095 serves the rebuilt files; refresh the existing app tab. Build evidence is also recorded in `NET_Z_Connected_Build_Status.md`.

Live Flutter browser interaction remains unverified because the browser tool previously rejected the local app URL under its security policy. This review uses independent widget rendering rather than bypassing that restriction. Native-device gestures, camera integration, frame-rate profiling and a screen-reader audit remain pending.

## Files to inspect

- `netz-mobile-prototype/test/ui-review/`: all 30 full-size screen PNGs.
- `netz-mobile-prototype/test/ui-review/rally-motion.gif`: exported recording of ten rendered Flutter frames, 100ms apart, showing the Games entrance and drawn rally. The GIF repeats for preview; app entrances run once per mount.
- `netz-mobile-prototype/test/ui-review/redesign-sheet-0.jpg` through `redesign-sheet-4.jpg`: contact sheets.
- `netz-mobile-prototype/lib/club_design.dart`: editorial headings, photo heroes and event date tickets.
- `netz-mobile-prototype/lib/motion.dart`: shared motion and rally illustration.
- `netz-mobile-prototype/test/ui_review_test.dart`: reproducible screen-state review.
- `netz-mobile-prototype/test/motion_test.dart`: motion behavior checks.

The earlier visual concept in `lib/prototype.dart` is retained. Its shared components receive theme refinements, but the current connected app is the reviewed product surface.

## Preview links

[Public match centre](netz-mobile-prototype/test/ui-review/live-public.png) · [Home](netz-mobile-prototype/test/ui-review/home.png) · [Motion preview](netz-mobile-prototype/test/ui-review/rally-motion.gif) · [Games](netz-mobile-prototype/test/ui-review/games.png) · [Profile](netz-mobile-prototype/test/ui-review/profile.png) · [Booking](netz-mobile-prototype/test/ui-review/booking.png)

[Review sheet 1](netz-mobile-prototype/test/ui-review/redesign-sheet-0.jpg) · [Review sheet 2](netz-mobile-prototype/test/ui-review/redesign-sheet-1.jpg) · [Review sheet 3](netz-mobile-prototype/test/ui-review/redesign-sheet-2.jpg) · [Review sheet 4](netz-mobile-prototype/test/ui-review/redesign-sheet-3.jpg) · [Review sheet 5](netz-mobile-prototype/test/ui-review/redesign-sheet-4.jpg)


## Home illustration replacement — 11 November 2026

Replaced the connected Home photography and flat membership-card decoration with four matching generated transparent 3D PNGs. The light lavender/mint main banner, mint court card, peach coaching card and lavender membership card keep existing actions and shared sizing. Original brand/dock and meaningful court/coach vector symbols remain. Text sits separately from artwork; Home art uses finite 600ms settling and reduced-motion support.

Files: `lib/connected_home_art.dart`, Home bindings in `lib/connected.dart`, asset registrations in `pubspec.yaml`, and `assets/home-*-3d.png`. Exact prompts and source provenance: `assets/home-3d-art.md`. Paths are relative to `netz-mobile-prototype`.

The existing connected-screen test passed at 360/390/430px and 1.0/1.3× text. New Home goldens `test/connected-goldens/home.png` and `home-3d-services.png` were generated and visually inspected. Browser/native verification limits above still apply; no backend or account data changes were made.


Home 3D verification: **49 Flutter tests passed** (`home-3d-flutter-test.log`); analyzer clean (`home-3d-analyze.log`, 8.1 seconds). Golden capture now preloads all bundled PNGs, avoiding incomplete-logo/store captures when run alone. Current Home and service-card PNGs were reviewed after that correction. This was a visual/asset change; no backend records or authority rules changed.

Home 3D release: web build passed in **73.0 seconds** (`netz-mobile-prototype/home-3d-build.log`); all four original PNGs verified in the release bundle. Existing local server serves the rebuilt `/app/`; no backend restart was necessary. API health OK. Refresh the app to load the new design. Browser/device interaction limits remain unchanged.

## Games illustration replacement — 11 November 2026

The latest Games reference now uses three matching transparent 3D illustrations: community players for the banner, calendar/shuttle for the hosting action and form, and shuttle/magnifier for the empty state. Mint/blue/lilac and peach surfaces keep text separate from artwork. Shared sizes, original branding/dock, existing filters and navigation remain. The empty state retains the separate court-booking explanation. Art uses the existing finite 600ms settling animation with reduced-motion support.

Source: `lib/connected_games_art.dart`, bindings in `lib/connected_community.dart`, three registered `assets/games-*-3d.png` originals (1254×1254 RGBA, transparent), and `assets/games-3d-art.md` for exact built-in imagegen prompts/provenance. Paths here are relative to `netz-mobile-prototype`.

Visually reviewed `test/ui-review/games.png`, `games-empty.png` and `host.png`. The review now renders 31 states; it checks 390px normal text and 360px at 1.3× text, scrolling and the empty-state Host action's navigation. The connected reflow test also covers populated/empty Games and Host at 360/390/430px and 1.0/1.3× text. All **49 Flutter tests passed** (`games-3d-flutter-test.log`); analyzer clean in 8.3s (`games-3d-analyze.log`). No backend changes. Browser/native interaction limits above still apply. The older rally GIF and contact sheets remain historical; the individual Games/Host PNGs are the current artwork review.

Release web build passed in **116.0 seconds** (`games-3d-build.log`). All three PNG hashes match their release-bundle copies. Local API health is OK; the existing server serves the rebuilt `/app/` without restart.

## Match centre illustration replacement — 11 November 2026

Replaced the flat match-centre header with a pastel 3D shuttle banner. Tournament/rankings and umpire-link actions use new trophy/bracket and whistle/link illustrations; upcoming event cards reuse the trophy above the native date ticket. The dark scoreboard retains its lime numeric scores and saved names, with a small decorative 3D shuttle. Native labels, registration-interest behavior, competition navigation and scoring authority remain. Shared radii/gaps and finite 600ms art motion respect reduced-motion settings.

Source: `netz-mobile-prototype/lib/connected_match_art.dart`, bindings in `lib/connected_community.dart`, three registered `assets/match-*-3d.png` originals, and `assets/match-3d-art.md` for exact built-in imagegen prompts/provenance. All three originals are transparent 1254×1254 RGBA PNGs.

Reviewed refreshed `test/ui-review/live-public.png` and `live-public-events.png`, including the unchanged original logo/dock. Connected reflow checks cover 360/390/430px at 1.0/1.3× text. The 31-state review checks normal and larger text, scrolling, public Live access without scoring controls, and the illustrated umpire action opening Umpire scoreboard. The navigation check scrolls back to build the lazy-list item before tapping. All **49 Flutter tests passed** (`match-3d-flutter-test.log`); analyzer clean in **7.1s** (`match-3d-analyze.log`). Browser/native interaction remains unverified under the limits above. No backend changes or fabricated results.


Match centre release web build passed in **82.0 seconds** (`match-3d-build.log`). All three artwork hashes match the release bundle; local API health is OK. The existing server serves the rebuilt `/app/` without restart. Refresh to load the update.


## Home community/activity illustrations — 11 November 2026

The two screenshot cards now use `HomeInvitationCard` in `lib/connected_home_art.dart`: community players on mint for Play together, and a new planner/clock/shuttle on lilac for Your game plan. Native labels and personalised/guest copy sit beside separate decorative PNGs, with existing full-width actions below. Original branding/dock, shared sizing, populated games and account routes remain. Art reuses finite 600ms settling and reduced-motion support. Asset provenance/exact built-in prompt: `netz-mobile-prototype/assets/home-activity-art.md`; the planner is a transparent 1254×1254 RGBA original copied unchanged.

All **49 Flutter tests passed** (`home-activity-flutter-test.log`); analyzer clean in **7.3s** (`home-activity-analyze.log`). The connected reflow test explicitly scrolls to the lower Home cards for signed-in and guest accounts at 360/390/430px and 1.0/1.3× text. The expanded 32-state review passed separately (`home-activity-review-test.log`), including the activity action opening Your activity. The screenshot capture explicitly preloads the two lower-card assets after scrolling, avoiding an incomplete image during asynchronous test rendering. Visually reviewed `netz-mobile-prototype/test/ui-review/home-community-activity.png` with both images present. Browser/native interaction remains unverified under the existing limits. No backend changes.


Home community/activity release build passed in **73.3 seconds** (`home-activity-build.log`). Planner and reused community artwork hashes match their bundle copies. Local API health is OK; existing server serves the rebuilt `/app/` without restart.


## Venues decoration with original photographs — 11 November 2026

The user's latest clarification explicitly preserves venue images. VenueCard now retains the original `assets/court.png` photo at 88×88 on Home and Venues; removed the interim `VenueArtTile`. Its original file SHA256 is `AF3BC23318FE9D3F5FFD458906E5C7DA206B312B722D1A98AD5A766B3E6E5CF2`. `VenueArtHeader` supplies the colourful decorative discovery/booking headers, reusing Home court art and the existing indoor-hall illustration. Mint/lilac/blue descriptor tags use semantic court/shuttle vectors and wrap with vertical spacing. Native prices, branch details, search, inventory and quote/hold actions remain unchanged. No backend changes.

Visually reviewed `netz-mobile-prototype/test/ui-review/venues.png`: 3D header with original photo thumbnails. Source: `lib/connected_venue_art.dart`, `lib/connected_discovery.dart`, asset registrations and `assets/venue-art.md`. Updated Home goldens preserve original card photographs. Existing connected checks cover 360/390/430px and 1.0/1.3× text; the 32-state review checks venue no-results, filtering to Whitefield and View slots opening that venue. Browser/native interaction limits remain unchanged.

Venues final regression: **49 Flutter tests passed** (`venue-photos-flutter-test.log`); analyzer clean in **7.2s** (`venue-photos-analyze.log`). The final rendered descriptor uses the custom court-markings vector.


Venues release build passed in **70.4 seconds** (`venue-photos-build.log`). Original court photo SHA256 is unchanged and matches its release copy; both decorative header assets also match their bundle copies. Local API health is OK. Existing server serves the rebuilt `/app/` without restart.


## Original-logo badminton opening — 12 November 2026

Replaced the previous symbol/text slide with a finite 3200ms custom Flutter rally: racket entry/swing, incoming shuttle, contact accent, outgoing tapering trail, perspective court, blue/violet-to-white transition, then original colour wordmark and “Pinnacle of badminton”. Logo is the owner's exact unchanged file, with matching SHA256 recorded in `netz-mobile-prototype/assets/original-wordmark.md`; no generated or approximate trace substituted for the supplied lettering. Original app header/dock remain. Launch/replay offer Skip intro and short 450ms settled reduced motion. Completion and skip are guarded; replay leaves its parent route intact. Prototype timing uses the shared duration.

Source: `lib/brand_opening.dart`, launch/replay wiring in `connected.dart` / `connected_account.dart`, prototype timing, asset registration and `test/brand_opening_test.dart`. Tests cover normal completion, skip, reduced motion, no later duplicate handoff, replay route preservation, all 360/390/430px × 1.0/1.3× text combinations, and intermediate/final rendering. Existing opening tests/goldens now follow the rally/strike/reveal/lockup phases. All **52 Flutter tests passed** (`opening-rally-flutter-test.log`); the three dedicated tests passed again after improving recorded frame timing (`opening-rally-final-frames.log`). No backend changes.

Visually reviewed strike, reveal and final frames, then corrected the transition so the white background settles before the source artwork appears. Recording advances real frame time so button colour transitions are represented accurately. `test/ui-review/opening-rally/frame-00.png` through `frame-40.png` render the whole animation; `net-z-rally-preview.gif` encodes those 41 frames at 80ms. The GIF loops for review; the in-app opening runs once. These are Flutter-rendered previews, not a browser/device recording; existing browser/native verification limits remain.

Opening analyzer: **no issues found**, 49.2s (`opening-rally-analyze.log`). The original source wordmark is 804,057 bytes; the animated preview is approximately 2.3 MB.


Opening release web build passed in **74.4s** (`opening-rally-build.log`). The original wordmark hash matches the release-bundle copy; existing local API health is OK. The server serves the rebuilt `/app/` without restart. Refresh to see the new intro or use the existing profile logo replay.


## Original-logo contour assembly — 12 November 2026

Latest user instruction supersedes the racket/shuttle opening: no badminton/shuttlecock content. New `brand_opening.dart` uses seven contour masks from `brand_contours.dart` around original logo pixels, with a central Z trace/assembly, staggered NET reveal, one soft light sweep and a settled original-colour wordmark on white. Supporting copy is PLAY. CONNECT. GROW. The three-second launch/replay/prototype animation retains Skip intro, guarded completion and 450ms reduced motion with the complete logo visible immediately. Original header/dock, venue photographs and all sports features elsewhere remain unchanged.

Masks are reproducible using `tool/trace_brand_contours.py`. They are approximate contour polygons for motion, not a re-rendered logo. Final lockup is the intact original image. Source and app asset hashes match: `8E499A5F0DEB6756672CB4AF68D6B46FE5E7D8CC691B3730A1079F02F4EE530D`. Exact provenance and trace method: `assets/original-wordmark.md`. No generated image or replacement font was used.

**52 Flutter tests passed** (`opening-signature-flutter-test.log`); analyzer clean in **3.4s** (`opening-signature-analyze.log`). Tests cover 360/390/430px at 1.0/1.3× text, intermediate/final frames, native copy without the old sports tagline, reduced-motion settling, once-only launch/skip and replay route preservation. Targeted tests also passed after adjusting letter timing to avoid collision with the moving symbol. Five stage goldens were regenerated. Forty-one rendered Flutter frames, contact sheet and animated preview are in `test/ui-review/opening-signature/`; visually inspected the contact sheet after final timing. GIF adds a final hold and repeats only for review; in-app animation runs once. Existing browser/native interaction/performance limits remain. Old opening-rally assets are superseded; use only the signature preview for this version.

Paths in this section are relative to `netz-mobile-prototype` except this document itself.

Signature opening release passed in **54.7 seconds** (`opening-signature-build.log`). Original source/app/bundle logo hashes match. Local API health is OK; existing server serves the rebuilt app without restart.

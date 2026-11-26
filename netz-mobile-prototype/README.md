# NET Z mobile design prototype

**Current entry point, 3 October 2026:** `lib/main.dart` launches the connected local Flutter application at http://localhost:8095/app/. The prior design-only app described below is preserved in `lib/prototype.dart`; run it separately with `flutter run -t lib/prototype.dart`. Read the workspace `../README.md` for backend/startup instructions and `../NET_Z_Connected_Build_Status.md` for actual scope/evidence. Historical no-server descriptions below refer to the original visual concept.

A separate Flutter UI prototype based on the five latest reference images. Built for a shared iOS/Android visual system; the browser target is a convenient review surface, not a new website or admin application. The existing Expo application has not been migrated or edited.

## Open and explore

Open **http://localhost:8092/** while the local preview server is running. Choose **Explore the prototype**. Home leads to booking, coaching, academies, membership, Events/Calendar, Nutrition, Store and games. The curved navigation opens Home, Venues, Games, Tournament and Trainee.

To review student, parent, coach, teacher or umpire screens:
1. Open the avatar → Prototype settings.
2. Select a **Sample access scenario**.
3. Open Switch profile / avatar and choose the authorised fictional space.
4. Use **Account & prototype settings** in the sheet to return or load Normal player.

The scenario loader is visibly labelled design-review tooling. It is not a real access-control system. No admin role appears in the native prototype. In the production app, these contexts must come from authenticated server grants.

## Included

40 route states including animated Splash and Welcome, Home, venue discovery/details, court and date/slot selection, available rental choice, booking review/confirmation, public academy/coach profiles, private academy/guardian view, calendar, progress/feedback, fees, sample credentials, teaching day/attendance/feedback, hosted games/local chat, retail bag and fulfilment choice, tournament/ranking/player concepts and assigned umpire score/undo.

Motion includes logo scale/fade, 260ms page transitions, button press feedback, animated slot states, native sheets and score transitions. Reduced motion follows the device setting and the prototype preference.

Shared component source is `lib/design.dart`. Full design specification is `../NET_Z_UI_Design_Direction.md`. The original references are preserved unchanged in `../design/reference-2026-09-23/`.

## Run locally

Flutter stable was installed for this work at `C:/Users/admin/develop/netz-flutter-sdk`. It is not added to the system PATH. This run uses Flutter 3.47.5 / Dart 3.13.4.

From PowerShell in this folder:

```powershell
& 'C:/Users/admin/develop/netz-flutter-sdk/bin/flutter.bat' pub get
& 'C:/Users/admin/develop/netz-flutter-sdk/bin/flutter.bat' run -d chrome
```

For the lightweight built preview:

```powershell
& 'C:/Users/admin/develop/netz-flutter-sdk/bin/flutter.bat' build web --release
python -m http.server 8092 --bind 127.0.0.1 --directory build/web
```

Use an available port if 8092 is already running. No public deployment was created. Native Android/iOS scaffold folders exist; native compilation, signing, app-store setup and device validation are not completed. iOS builds require the Apple toolchain on macOS. Flutter setup reference: https://docs.flutter.dev/install/manual

## Validation — 24 September 2026

- Fourteen Flutter widget tests passed, including normal/granted/revoked sample context presentation, blocked unavailable slot, selection/price arithmetic, mixed-product bag totals, score undo and confirmed-booking snapshot preservation.
- Layout sweeps covered 39 non-splash route states at 360, 390 and 430 logical pixels. Seven major screens were also checked at 360px with 1.3× text scaling.
- Six current review images (including Games) are available; five initial review images were generated under `test/goldens/` and visually inspected: Home, Welcome, Venues, Academy and Store. These are newly established review images, not independently approved production baselines.
- Flutter analyzer: no issues found. Release browser build: succeeded. `test-run.log`, `analyze.log` and `build.log` preserve the command output. The final lint-only correction added braces without changing behaviour.
- Running browser preview was visually checked; Home → Booking → selecting 6:00 AM updated the total to ₹400 → venue-specific rental step was exercised. This is a local smoke check, not a real reservation.
- Initial checks exposed fixed-height banner clipping and a ListTile background issue; those were corrected. Large-text navigation height, tile readability and per-product bag pricing were also corrected.

To repeat the checks:

```powershell
& 'C:/Users/admin/develop/netz-flutter-sdk/bin/flutter.bat' analyze
& 'C:/Users/admin/develop/netz-flutter-sdk/bin/flutter.bat' test
```

Golden images depend on this font/runtime rendering environment. Use `--update-goldens` only when intentionally approving a reviewed visual change.

## Nearby discovery revision — 24 September 2026

Home now places the venue recommendation rail immediately above Play together. The central Games tab replaces Booking; court booking remains in Home/Venues. Nearby games have manual sample location, radius and skill filters; cards show hosts, time, venue, confirmed count and remaining seats. Pending requests do not consume seats. Only simulated accepted players can open that game's chat; full games cannot be joined. Participation and chat are stored per game.

The 12-test suite includes new filter, per-game join, pending/full capacity and chat-access checks. Games is also covered at 1.3× text. These tests exercise local UI state, not backend authorisation or concurrent real reservations. Analyzer is clean and the release web build succeeded. The running browser was checked for the Home venue rail placement and Games cards with confirmed-player counts and remaining seats.

## Deliberate limitations

All people, venues, prices, ratings, scores, balances and permissions are fictional fixtures. No account is created, no OTP is sent, no inventory/court is reserved, no money is charged and no message is transmitted. State is temporary and resets when the page/app reloads. The booking confirmation is not valid for entry; credential QR artwork is not a valid credential.

The scoring pad demonstrates add/undo only, not the full badminton scoring/offline/referee system. Rank points are illustrative pending policy. Hosting uses fixed sample options. Games supports sample location/radius/level filters, seats-left/full states, per-game participation and chat. Join requests remain pending until a separate labelled control simulates host acceptance. Most future service controls explain their concept rather than creating a real request. Calendar is a sample agenda, not a recurrence or scheduling engine. Real payment, refunds, stock, policy versioning, data isolation, moderation, security, accessibility conformance and native device behaviour still require implementation and specialist review.

The five supplied images are flattened references. The prototype follows their colour, layout and photographic direction using editable widgets and replacement artwork; it is not a pixel-identical reconstruction. Brand/product photography and verified venue assets are still needed for release.

## Figma status

A new file was created: https://www.figma.com/design/1ATh1kLaq9wDeQupHQeMCD

The Figma Starter MCP limit then blocked access before any screens or interactions could be written. **That file remains empty.** The Flutter prototype is the alternative explicitly allowed by the user. Do not present the empty file as a completed Figma design.

## Asset provenance

Original logo copied unchanged from the supplied NET Z icon. New hero, Store and Academy artwork was produced with the built-in image-generation tool and copied into `assets/`. Court and coach illustrations were reused from the existing local Expo assets. Manrope is bundled with its SIL Open Font License. Generated people/products are illustrative; no real identity, brand endorsement or venue verification is implied. No deleted design-prompt files were recreated.


## Compact interface revision — 24 September 2026

Reduced header/logo, shared headings, card padding, input spacing, hero and feature tile sizes. Body copy remains 14px; primary actions retain 48px minimum height and system text scaling remains enabled. The light floating navigation dock replaces the tall gradient wave: its concave recess and gradient active bubble travel together across all five tabs in 380ms, with icon crossfades and animated label emphasis. Overall base height is 87px, previously 108px. App/device reduced motion makes transitions immediate. Non-tab routes have no selected bubble.

A dedicated widget check covers intermediate/final indicator movement, immediate reduced-motion positioning, compact height and deselection on Profile. Existing route/layout, larger-text and interaction checks remain in the suite. Golden images were intentionally updated for the revised design; Home, Venues and Games were visually reviewed. No native device or production backend verification is implied.

Compact revision delivery: all 13 widget tests passed; analyzer clean; release web build succeeded. Refreshed browser and exercised Home → Games → Home with the compact dock. Preview remains http://localhost:8092/ while the local server runs.


## Reference sizing and Store revision — 24 September 2026

Latest references are preserved in `../design/reference-2026-09-24/`. `MobileSize` in lib/design.dart defines the shared sizing contract for future features. Header, Home/Store reference banners, Home tiles and compact venue cards use the reference proportions inside the phone; the latest animated navigation remains unchanged. See UI direction §14 and workspace AGENTS.md for the durable rule.

Store is now in lib/store.dart: six icon categories, a three-card featured row (two columns for narrow or larger-text layouts), independent product photos, save/quick-add controls, full-catalogue sheet, search/category/brand empty states, offers panel and brand row. Local cart and per-product prices are preserved. `assets/product-{racket,shuttles,shoes}.png` were generated as unbranded catalogue illustrations with the built-in image tool. These are not official manufacturer photographs; sample brand labels and offers do not assert real seller inventory or discounts.

All 14 widget tests passed, including Store category filtering, empty search, saving and quick-add of the correct product. Route sweeps at 360/390/430px and seven screens at 1.3× text passed. Analyzer reported no issues. Updated Home/Venues/Store and Store-bottom review images were visually inspected. Rendering baselines are local design evidence, not native-device or backend verification.

Reference sizing revision delivery: release web build succeeded; running browser Store categories, product cards, Special Offers and Popular Brands visually checked. Local preview server was restarted on localhost:8092. Fourteen widget tests and analyzer passed; no production service or native-device verification is claimed.


## Badminton artwork and icon refresh — 24 September 2026

Home court and coach tiles use new built-in image-tool assets: `assets/court-tile-v2.png` (indoor badminton court with racket and feather shuttle foreground) and `assets/coach-tile-v2.png` (full-colour coach holding badminton equipment, pale text-safe left side). Originals are retained. Membership is editable Flutter artwork. `NetzIcon` renders custom feather-shuttle and strung-racket vectors without a ball across the app. Indoor/Premium filters use roof/badge symbols. Tile widths, overlays and compact proportions were visually reviewed; dock motion remains unchanged.

Fourteen widget tests passed after the final width/contrast correction. Updated Home/Home-tiles, Venues and Store images were visually inspected. These are intentional new review baselines. See analyze.log/build.log and delivery-state for final compilation evidence. Generated portraits/courts are illustrative, not real coach/venue identity claims. No design-prompt file was created.

Badminton refresh delivery: final analyzer clean, release web build succeeded; refreshed running browser Home tiles and Venues icons/filters visually verified. All 14 widget tests passed.


## Home service icon correction — 24 September 2026

Book a Court uses a custom court-marking icon; Coaching uses a coach-and-whistle icon. Promo tiles now honour their supplied icon. Court image presentation uses a deep navy overlay and white text; existing court/coach source artwork is reused. Compact sizing and animated dock are preserved. Fourteen widget tests passed; analyzer clean; updated Home tile screenshot visually reviewed.

Service-icon revision delivery: release web build passed; refreshed running browser Home visually checked for court/coach icons and court contrast.


## Profile-picture onboarding — 24 September 2026

Welcome → Explore the prototype now opens Choose your look. Six original code-native vector avatars (three male, three female) live in lib/avatars.dart; no external/generated image assets are required. Pick any character, or use Gallery/Camera via image_picker 1.2.3. Circular preview, photo zoom, explicit save, draft cancellation and Profile editing are implemented. Header and personal Profile reuse the saved selection. Browser camera support varies by device/browser. The separate welcome hero allows guest exploration.

Photos are validated (5 MB/16 MP limits), decoded, scaled to at most 768px and re-encoded to PNG without copying EXIF metadata. They remain only in session memory. Reload discards the photo and avatar choice. No real registration/upload/persistent account storage is implemented. iOS camera/library descriptions are added, but native build, real camera, permission-denial and Android activity-loss recovery need device work before release. See UI direction §17 for production requirements.

Seventeen widget tests passed: avatar save/cancel, injected picker cancellation/invalid image and successful decode/save plus existing workflows/layouts. Screen sweeps now cover 40 non-splash routes and eight major screens at 1.3× text. The new profile-photo golden was visually inspected; it is a local design baseline. Injected tests are not proof of a real device picker or camera capture.

Profile-picture delivery: final analyzer clean and release web build passed. Local preview restarted on 8092. Browser showed all six avatar choices and Gallery/Camera controls; saved Dev avatar visually confirmed in the app header. Real file chooser/camera hardware not exercised.


## NET Z opening motion — 24 September 2026

Replaced the old stacked logo/Netz zoom with the user-requested horizontal NET Z reveal based on their start.mp4. White original Z appears at centre, holds, slides right as NET reveals letter by letter, and rests in the completed lockup. Full phone background uses blue/indigo/violet. Duration 2300ms, automatic Welcome handoff; Settings → Replay welcome & logo uses the same sequence. `lib/brand_opening.dart` is a deterministic progress-based widget. Reduced motion renders the final lockup immediately. Source video extracts and timing qualifications are in UI direction §18.

All 19 widget tests passed, including logo travel, letter reveal order, reduced motion and Welcome handoff. Three phase goldens visually inspected. This is in-app Flutter motion, not a verified native OS launch-screen or real-device cold-start implementation.

Opening-motion delivery: analyzer clean, release web build passed; running browser Settings replay showed white Z on gradient and automatically reached Welcome. Intermediate/final frames checked through widget evidence. Native-device timing remains unverified.


## Net Z naming correction — 25 September 2026

Visible brand text now uses Net Z. Brand renders Net + 9px gap + original Z symbol, tagline beneath; opening reveals title-case Net before the white symbol. Welcome/buttons/context/sample catalogue and venue/tournament labels updated consistently, including price matching fixtures. Native/web display labels corrected; internal package/class identifiers retained. Nineteen tests passed; analyzer clean. Welcome/profile-photo/opening review frames visually checked.

Naming revision delivery: final 19 widget tests passed, analyzer clean and release web build succeeded. Welcome text/logo checked in running browser; membership lockup reviewed in Home-tiles golden. Final preview refreshed.

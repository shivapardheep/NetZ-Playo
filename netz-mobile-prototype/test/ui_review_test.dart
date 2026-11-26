import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netz_mobile_prototype/connected.dart';
import 'package:netz_mobile_prototype/api.dart';
import 'package:netz_mobile_prototype/design.dart';

import 'connected_test.dart' as fixtures;
import 'booking_checkout_test.dart' as checkout;

class ReviewCoachApi extends NetzApi {
  ReviewCoachApi() {
    user = {
      'id': 'coach',
      'grants': [
        {'role': 'coach', 'scope': 'b1'},
      ],
    };
  }
  @override
  Future<dynamic> request(
    String path, {
    String method = 'GET',
    Json? body,
    String? key,
  }) async => path == '/teaching'
      ? [
          {
            'id': 'student1',
            'name': 'Maya Sharma',
            'venue': 'Net Z Rajajinagar',
            'venue_id': 'b1',
          },
        ]
      : {};
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/fonts/Manrope.ttf'))).load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
  testWidgets('complete connected UI review frames', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: Z.theme, home: const SizedBox()),
    );
    await tester.runAsync(() async {
      final context = tester.element(find.byType(SizedBox).first);
      for (final f in Directory(
        'assets',
      ).listSync().whereType<File>().where((f) => f.path.endsWith('.png'))) {
        await precacheImage(AssetImage(f.path.replaceAll('\\', '/')), context);
      }
    });
    final api = fixtures.fixtureApi(
      grants: [
        {'role': 'coach', 'scope': 'b1'},
        {'role': 'umpire', 'scope': 'm1'},
      ],
    );
    final guest = fixtures.fixtureApi(signedIn: false);
    final emptyGames = fixtures.fixtureApi();
    emptyGames.catalog['games'] = [];
    addTearDown(emptyGames.dispose);
    final held = checkout.CheckoutApi();
    addTearDown(api.dispose);
    addTearDown(guest.dispose);
    addTearDown(held.dispose);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    final populated = fixtures.fixtureApi();
    populated.account = {
      'bookings': [
        {
          'id': 'booking-1234',
          'venue': 'Net Z Rajajinagar',
          'date': '2026-10-10',
          'hour': 19,
          'court': 2,
          'amount': 45000,
          'status': 'demo_reserved',
          'terms': held.quote['policy'],
        },
      ],
      'orders': [
        {
          'id': 'order-123456',
          'amount': 339800,
          'fulfilment': 'collection',
          'status': 'demo_placed',
          'lines': [
            {'name': 'Aero Control racket', 'quantity': 1},
            {'name': 'Feather Flight · 12 pack', 'quantity': 1},
          ],
        },
      ],
      'admissions': [
        {
          'id': 'a1',
          'venue': 'Net Z Rajajinagar',
          'plan': 'Monthly programme',
          'status': 'approved',
        },
      ],
      'attendance': [
        {'admission_id': 'a1', 'date': '2026-10-03', 'status': 'present'},
      ],
      'feedback': [
        {
          'admission_id': 'a1',
          'text': 'A confident start. Keep your racket up and recover to the centre after each shot.',
        },
      ],
      'notifications': [
        {
          'title': 'Your court is ready',
          'body': 'Your demo reservation is saved. See you at the next rally.',
          'created': '2026-10-03T10:00:00Z',
        },
      ],
    };
    final coach = ReviewCoachApi();
    final hosted = fixtures.fixtureApi();
    (hosted.catalog['games'] as List).first['is_host'] = true;
    (hosted.catalog['games'] as List).first['membership'] = 'accepted';
    held.account = {
      'holds': [held.hold],
    };
    addTearDown(populated.dispose);
    addTearDown(coach.dispose);
    addTearDown(hosted.dispose);
    final screens = <String, Widget>{
      'home': AppShell(api: api, skipIntro: true),
      'home-empty': AppShell(api: emptyGames, skipIntro: true),
      'live-public': AppShell(api: guest, skipIntro: true),
      'venues': AppPage(
        title: 'Venues',
        child: VenuesView(api: api),
      ),
      'games': AppPage(
        title: 'Games',
        child: GamesView(api: api),
      ),
      'games-empty': AppPage(
        title: 'Games',
        child: GamesView(api: emptyGames),
      ),
      'live': AppPage(
        title: 'Tournament',
        child: TournamentView(api: api),
      ),
      'academy': AppPage(
        title: 'Trainee',
        child: AcademyView(api: api),
      ),
      'store': StorePage(api: api),
      'login': AuthPage(api: guest),
      'register': AuthPage(api: guest, register: true),
      'profile': ProfilePage(api: api),
      'guest': ProfilePage(api: guest),
      'photo': ProfileEditor(api: api),
      'booking': BookingPage(api: api, venue: api.venues.first),
      'checkout': BookingCheckoutPage(api: held, holdId: 'hold-1'),
      'host': HostPage(api: api),
      'game': GamePage(api: api, gameId: 'g1'),
      'enquiry': AdmissionPage(api: api, venue: api.venues.first),
      'bag': BagPage(api: api, bag: {'p1': 1, 'p2': 1}, onChanged: () {}),
      'calendar': ActivityPage(api: api),
      'orders': ActivityPage(api: api, initial: 'Orders'),
      'notifications': ActivityPage(api: api, initial: 'Notifications'),
      'support': SupportPage(api: api),
      'coach': CoachPage(api: api),
      'bookings-filled': ActivityPage(api: populated, initial: 'Bookings'),
      'orders-filled': ActivityPage(api: populated, initial: 'Orders'),
      'academy-filled': ActivityPage(api: populated, initial: 'Academy'),
      'notifications-filled': ActivityPage(
        api: populated,
        initial: 'Notifications',
      ),
      'resume-checkout': ActivityPage(api: held, initial: 'Bookings'),
      'host-management': GamePage(api: hosted, gameId: 'g1'),
      'coach-assigned': CoachPage(api: coach),
    };
    final directory = Directory('test/ui-review')..createSync(recursive: true);
    for (final width in [390.0, 360.0]) {
      tester.view.physicalSize = Size(width, 844);
      for (final entry in screens.entries) {
        await tester.pumpWidget(
          MaterialApp(
            theme: Z.theme,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(width == 360 ? 1.3 : 1)),
              child: child!,
            ),
            home: RepaintBoundary(
              key: const ValueKey('review-frame'),
              child: entry.value,
            ),
          ),
        );
        if (entry.key == 'live-public') {
          await tester.pumpAndSettle();
          await tester.tap(find.text('Tournament'));
          await tester.pumpAndSettle();
          expect(find.text('Live scores\nand draws'), findsOneWidget);
          expect(find.text('+1 A'), findsNothing);
          expect(find.text('Arjun / Dev'), findsOneWidget);
        }
        if (width == 390 && entry.key == 'games') {
          final motionDirectory = Directory('${directory.path}/motion')
            ..createSync(recursive: true);
          for (var frame = 0; frame < 10; frame++) {
            await tester.pump(const Duration(milliseconds: 100));
            final boundary = tester.renderObject<RenderRepaintBoundary>(
              find.byKey(const ValueKey('review-frame')),
            );
            await tester.runAsync(() async {
              final image = await boundary.toImage();
              final bytes = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              await File('${motionDirectory.path}/frame-$frame.png')
                  .writeAsBytes(bytes!.buffer.asUint8List());
              image.dispose();
            });
          }
        }
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: entry.key);
        if (entry.key.startsWith('notifications')) {
          final tab = tester.getRect(
            find.widgetWithText(ChoiceChip, 'Notifications'),
          );
          expect(tab.left, greaterThanOrEqualTo(0));
          expect(tab.right, lessThanOrEqualTo(width));
        }
        if (width == 390) {
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(const ValueKey('review-frame')),
          );
          await tester.runAsync(() async {
            final image = await boundary.toImage();
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            await File('${directory.path}/${entry.key}.png')
                .writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
        }
        final scroll = find.byType(Scrollable).first;
        await tester.drag(scroll, const Offset(0, -1000));
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: '${entry.key} scrolled at $width',
        );
        if (entry.key == 'venues') {
          await tester.scrollUntilVisible(
            find.byType(TextField),
            -300,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.enterText(find.byType(TextField), 'not-a-demo-venue');
          await tester.pumpAndSettle();
          expect(find.text('No courts found'), findsOneWidget);
          await tester.enterText(find.byType(TextField), 'Whitefield');
          await tester.pumpAndSettle();
          expect(find.text('Net Z Whitefield'), findsOneWidget);
          expect(find.text('Net Z Rajajinagar'), findsNothing);
          await tester.scrollUntilVisible(
            find.text('View slots'),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.tap(find.text('View slots'));
          await tester.pumpAndSettle();
          expect(find.text('Book a court'), findsOneWidget);
          expect(find.text('Net Z Whitefield'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
        if (entry.key == 'home-empty') {
          await tester.scrollUntilVisible(
            find.text('Open your activity'),
            300,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.runAsync(() async {
            final context = tester.element(
              find.byType(HomeInvitationCard).first,
            );
            for (final asset in [
              'assets/games-community-3d.png',
              'assets/home-planner-3d.png',
            ]) {
              await precacheImage(AssetImage(asset), context);
            }
          });
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
        if ((entry.key == 'live-public' || entry.key == 'home-empty') &&
            width == 390) {
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(const ValueKey('review-frame')),
          );
          await tester.runAsync(() async {
            final image = await boundary.toImage();
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            final name = entry.key == 'home-empty'
                ? 'home-community-activity'
                : 'live-public-events';
            await File('${directory.path}/$name.png')
                .writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
        }
        if (entry.key == 'home-empty') {
          await tester.tap(find.text('Open your activity'));
          await tester.pumpAndSettle();
          expect(find.text('Your activity'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
        if (entry.key == 'live') {
          await tester.scrollUntilVisible(
            find.text('Open umpire link'),
            -250,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text('Open umpire link'));
          await tester.pumpAndSettle();
          expect(find.text('Umpire scoreboard'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
        if (entry.key == 'games-empty') {
          await tester.ensureVisible(find.text('Host a game'));
          await tester.tap(find.text('Host a game'));
          await tester.pumpAndSettle();
          expect(find.text('Bring a game together'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
        await tester.pumpWidget(const SizedBox());
      }
    }
  });
}

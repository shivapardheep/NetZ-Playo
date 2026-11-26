import 'package:netz_mobile_prototype/brand_opening.dart';

import 'package:image_picker/image_picker.dart';
import 'package:netz_mobile_prototype/avatars.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netz_mobile_prototype/main.dart';
import 'package:netz_mobile_prototype/design.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final loader = FontLoader('Manrope')
      ..addFont(rootBundle.load('assets/fonts/Manrope.ttf'));
    await loader.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });
  Future<dynamic> start(
    WidgetTester tester, {
    double width = 390,
    double scale = 1,
    Future<Uint8List?> Function(ImageSource)? photoPicker,
  }) async {
    tester.view.physicalSize = Size(width, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: Z.theme,
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, 844),
            textScaler: TextScaler.linear(scale),
          ),
          child: Prototype(skipIntro: true, photoPicker: photoPicker),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final context = tester.element(find.byType(Prototype));
      for (final asset in [
        'logo',
        'net-z-original-wordmark',
        'hero',
        'shop',
        'academy',
        'court',
        'coach',
        'court-tile-v2',
        'coach-tile-v2',
        'product-racket',
        'product-shuttles',
        'product-shoes',
      ]) {
        await precacheImage(AssetImage('assets/$asset.png'), context);
      }
    });
    await tester.pumpAndSettle();
    return tester.state(find.byType(Prototype)) as dynamic;
  }

  testWidgets('ordinary player never sees an academic or admin workspace', (
    tester,
  ) async {
    final state = await start(tester);
    state.go('profile');
    await tester.pumpAndSettle();
    expect(find.text('Switch profile'), findsNothing);
    state.go('academy-private');
    await tester.pumpAndSettle();
    expect(find.text('This space is private'), findsOneWidget);
    state.sampleAccess('Parent');
    await tester.pumpAndSettle();
    expect(state.contexts, [
      'Net Z · Personal',
      'Parent · Aarav',
      'Parent · Meera',
    ]);
    state.changeContext('Parent · Aarav');
    await tester.pumpAndSettle();
    expect(find.text('Aarav’s academy'), findsOneWidget);
    state.sampleAccess('Normal player');
    await tester.pumpAndSettle();
    expect(state.contexts, ['Net Z · Personal']);
    state.go('academy-private');
    await tester.pumpAndSettle();
    expect(find.text('This space is private'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'slot choice changes total, booked slot cannot be selected, date change clears selection',
    (tester) async {
      final state = await start(tester);
      state.go('slots');
      await tester.pumpAndSettle();
      expect(
        find
                .widgetWithText(ActionButton, 'Continue booking')
                .evaluate()
                .single
                .widget
            is ActionButton,
        true,
      );
      await tester.tap(find.text('6:00 AM'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('7:00 AM'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('8:00 AM'));
      await tester.pumpAndSettle();
      expect(state.slots.length, 2);
      expect(state.total, 800);
      state.update(() => state.rental = true);
      await tester.pumpAndSettle();
      expect(state.total, 880);
      await tester.tap(find.text('25'));
      await tester.pumpAndSettle();
      expect(state.slots, isEmpty);
      state.go('checkout');
      await tester.pumpAndSettle();
      final confirm = tester.widget<ActionButton>(
        find.widgetWithText(ActionButton, 'Confirm demo booking · ₹80'),
      );
      expect(confirm.onTap, isNull);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('retail bag preserves per-product quantities and prices', (
    tester,
  ) async {
    final state = await start(tester);
    state.update(() {
      state.bag['Racket'] = 2;
      state.bagPrices['Racket'] = 2499;
      state.bag['Shoes'] = 1;
      state.bagPrices['Shoes'] = 3299;
    });
    state.go('cart');
    await tester.pumpAndSettle();
    expect(state.cart, 3);
    expect(state.cartTotal, 8297);
    await tester.tap(find.byTooltip('Remove one').first);
    await tester.pumpAndSettle();
    expect(state.cartTotal, 5798);
    expect(tester.takeException(), isNull);
  });
  testWidgets('umpire scoring undo restores previous score', (tester) async {
    final state = await start(tester);
    state.sampleAccess('Umpire');
    state.changeContext('Umpire · Net Z Open');
    state.go('score');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alex +1'));
    await tester.pumpAndSettle();
    expect(state.scoreA, 19);
    await tester.tap(find.text('Undo last point'));
    await tester.pumpAndSettle();
    expect(state.scoreA, 18);
    expect(tester.takeException(), isNull);
  });
  for (final width in [360.0, 390.0, 430.0]) {
    testWidgets('screen layout review at $width', (tester) async {
      final state = await start(tester, width: width);
      state.update(() {
        state.grants = [
          'Student · Alex',
          'Coach · Rajajinagar',
          'Umpire · Net Z Open',
        ];
        state.slots.add('6:00 PM');
        state.joined = true;
        state.bag['Aero Control racket'] = 1;
        state.bagPrices['Aero Control racket'] = 2499;
      });
      for (final route in [
        'welcome',
        'profile-photo',
        'home',
        'venues',
        'venue',
        'slots',
        'rentals',
        'checkout',
        'confirmed',
        'academy',
        'academy-detail',
        'coach-profile',
        'calendar',
        'store',
        'product',
        'cart',
        'order',
        'games',
        'host',
        'game',
        'chat',
        'tournaments',
        'tournament',
        'rankings',
        'player',
        'profile',
        'settings',
        'nutrition',
        'membership',
        'notifications',
        'terms',
      ]) {
        state.go(route, root: true);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$route at $width');
      }
      state.changeContext('Student · Alex');
      for (final route in [
        'academy-private',
        'feedback',
        'fees',
        'credentials',
      ]) {
        state.go(route, root: true);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$route at $width');
      }
      state.changeContext('Coach · Rajajinagar');
      for (final route in ['coach-work', 'attendance', 'write-feedback']) {
        state.go(route, root: true);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$route at $width');
      }
      state.changeContext('Umpire · Net Z Open');
      for (final route in ['assignments', 'score']) {
        state.go(route, root: true);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$route at $width');
      }
    });
  }
  testWidgets('larger text remains readable at narrow phone width', (
    tester,
  ) async {
    final state = await start(tester, width: 360, scale: 1.3);
    for (final route in [
      'home',
      'welcome',
      'profile-photo',
      'academy',
      'venues',
      'store',
      'profile',
      'games',
    ]) {
      state.go(route, root: true);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: route);
    }
  });
  testWidgets(
    'confirmed booking keeps its original selection after a new search',
    (tester) async {
      final state = await start(tester);
      state.update(() {
        state.slots.add('6:00 PM');
        state.rental = true;
      });
      state.confirmDemoBooking();
      state.update(() {
        state.slots.clear();
        state.selectedVenue = 'Net Z Sports Hub';
        state.day = '28';
        state.rental = false;
      });
      state.go('confirmed');
      await tester.pumpAndSettle();
      expect(find.text('Smash Arena'), findsOneWidget);
      expect(find.text('6:00 PM'), findsOneWidget);
      expect(find.text('₹480'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Games tab replaces Booking and nearby lists filter by location and distance',
    (tester) async {
      final state = await start(tester);
      expect(
        find.descendant(
          of: find.byType(WaveNav),
          matching: find.text('Booking'),
        ),
        findsNothing,
      );
      await tester.tap(
        find.descendant(of: find.byType(WaveNav), matching: find.text('Games')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Find your game'), findsOneWidget);
      expect(state.nearbyGames.map((g) => g.id), ['g1', 'g4', 'g2']);
      state.update(() => state.gameRadius = 2.0);
      await tester.pumpAndSettle();
      expect(state.nearbyGames.map((g) => g.id), ['g1', 'g4']);
      state.update(() => state.gameArea = 'Whitefield');
      await tester.pumpAndSettle();
      expect(state.nearbyGames.map((g) => g.id), ['g3']);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'game requests preserve capacity and chat stays private until accepted',
    (tester) async {
      final state = await start(tester);
      state.openGame(sampleGames[0]);
      await tester.pumpAndSettle();
      expect(find.text('After-work doubles'), findsOneWidget);
      expect(state.seatsLeft(sampleGames[0]), 1);
      final request = find.text('Request to join');
      await tester.ensureVisible(request);
      await tester.tap(request);
      await tester.pumpAndSettle();
      expect(find.text('Waiting for host approval'), findsOneWidget);
      expect(state.joined, false);
      expect(state.seatsLeft(sampleGames[0]), 1);
      state.go('chat');
      await tester.pumpAndSettle();
      expect(find.text('This space is private'), findsOneWidget);
      state.acceptDemoRequest();
      await tester.pumpAndSettle();
      expect(state.seatsLeft(sampleGames[0]), 0);
      expect(state.joined, true);
      state.openGame(sampleGames[1]);
      await tester.pumpAndSettle();
      expect(state.joined, false);
      expect(find.text('Easy Sunday rallies'), findsOneWidget);
      expect(state.seatsLeft(sampleGames[1]), 4);
      state.openGame(sampleGames[3]);
      await tester.pumpAndSettle();
      final full = tester.widget<ActionButton>(
        find.widgetWithText(ActionButton, 'Game full'),
      );
      expect(full.onTap, isNull);
      state.requestGame();
      expect(state.requestedGames.contains('g4'), false);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'compact dock moves to selected destination and respects reduced motion',
    (tester) async {
      final state = await start(tester);
      final indicator = find.byKey(const ValueKey('nav-indicator'));
      final startX = tester.getTopLeft(indicator).dx;
      final dock = tester.getSize(find.byType(WaveNav));
      expect(dock.height, lessThan(95));
      state.go('games', root: true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 110));
      final middleX = tester.getTopLeft(indicator).dx;
      expect(middleX, greaterThan(startX));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(indicator).dx, greaterThan(middleX));
      state.update(() => state.reducedMotion = true);
      await tester.pumpAndSettle();
      state.go('home', root: true);
      await tester.pump();
      expect(tester.getTopLeft(indicator).dx, closeTo(startX, .01));
      final travel = tester.widget<TweenAnimationBuilder<double>>(
        find.byKey(const ValueKey('nav-travel')),
      );
      expect(travel.duration, Duration.zero);
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.getTopLeft(indicator).dx, closeTo(startX, .01));
      state.go('profile');
      await tester.pumpAndSettle();
      expect(indicator, findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'Store categories, saved products and quick-add keep the right item',
    (tester) async {
      final state = await start(tester);
      state.go('store', root: true);
      await tester.pumpAndSettle();
      final add = find.byTooltip('Add Aero Control racket to bag');
      await tester.ensureVisible(add);
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(state.bag['Aero Control racket'], 1);
      expect(state.cartTotal, 2499);
      final save = find.byTooltip('Save Court Pro shoes');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(state.savedProducts.contains('Court Pro shoes'), true);
      await tester.ensureVisible(find.text('Shuttles'));
      await tester.tap(find.text('Shuttles'));
      await tester.pumpAndSettle();
      expect(find.text('Feather Pro 12'), findsOneWidget);
      expect(find.text('Aero Control racket'), findsNothing);
      state.update(() => state.query = 'no such product');
      await tester.pumpAndSettle();
      expect(find.text('No products found'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'six avatars preview then save; cancelling preserves saved choice',
    (tester) async {
      final state = await start(tester);
      state.go('welcome');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Explore the prototype'));
      await tester.tap(find.text('Explore the prototype'));
      await tester.pumpAndSettle();
      expect(find.text('Choose your look'), findsOneWidget);
      expect(find.byType(CharacterAvatar), findsNWidgets(6));
      await tester.tap(find.text('Tara'));
      await tester.pumpAndSettle();
      expect(state.avatarId, isNull);
      await tester.ensureVisible(find.text('Continue to Net Z'));
      await tester.tap(find.text('Continue to Net Z'));
      await tester.pumpAndSettle();
      expect(state.avatarId, 4);
      expect(state.route, 'home');
      state.go('profile');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit profile photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dev'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Cancel photo changes'));
      await tester.pumpAndSettle();
      expect(state.avatarId, 4);
    },
  );

  testWidgets('photo chooser cancellation and invalid image preserve avatar', (
    tester,
  ) async {
    Uint8List? result;
    final state = await start(tester, photoPicker: (_) async => result);
    state.go('profile');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit profile photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Maya'));
    await tester.ensureVisible(find.text('Gallery'));
    await tester.tap(find.text('Gallery'));
    await tester.pumpAndSettle();
    expect(state.draftAvatarId, 3);
    expect(state.photoError, isNull);
    result = Uint8List.fromList([1, 2, 3, 4]);
    await tester.runAsync(() async {
      await tester.tap(find.text('Gallery'));
      await Future<void>.delayed(const Duration(milliseconds: 150));
    });
    await tester.pumpAndSettle();
    expect(state.draftAvatarId, 3);
    expect(state.photoError, isNotNull);
    expect(state.photoBusy, false);
  });

  testWidgets(
    'selected photo is decoded locally and only saved on confirmation',
    (tester) async {
      final photo = (await rootBundle.load('assets/logo.png')).buffer
          .asUint8List();
      final state = await start(tester, photoPicker: (_) async => photo);
      state.go('profile');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit profile photo'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Gallery'));
      await tester.runAsync(() async {
        await tester.tap(find.text('Gallery'));
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pumpAndSettle();
      expect(state.draftPhoto, isNotNull);
      expect(state.profilePhoto, isNull);
      expect(state.photoError, isNull);
      await tester.ensureVisible(find.text('Save profile photo'));
      await tester.tap(find.text('Save profile photo'));
      await tester.pumpAndSettle();
      expect(state.profilePhoto, isNotNull);
      expect(state.avatarId, isNull);
      expect(state.route, 'profile');
    },
  );

  testWidgets(
    'opening reveals original artwork and settles immediately for reduced motion',
    (tester) async {
      await start(tester);
      Future<void> frame(double progress, {bool reduced = false}) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: Z.theme,
            home: BrandOpening(progress: progress, reducedMotion: reduced),
          ),
        );
        await tester.pump();
      }

      double reveal() => tester
          .widget<Opacity>(find.byKey(const ValueKey('opening-wordmark')))
          .opacity;
      await frame(0);
      expect(reveal(), 0);
      await frame(.08);
      expect(reveal(), greaterThan(0));
      expect(reveal(), lessThan(1));
      await frame(1);
      expect(reveal(), 1);
      expect(find.text('PLAY. CONNECT. GROW.'), findsOneWidget);
      expect(find.text('Pinnacle of badminton'), findsNothing);
      await frame(0, reduced: true);
      expect(reveal(), 1);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is CustomPaint &&
              (w.painter is BrandContourPainter ||
                  w.painter is BrandLightPainter ||
                  w.painter is BrandSheenPainter),
        ),
        findsNothing,
      );
    },
  );

  testWidgets('opening hands off once and saves visual timing frames', (
    tester,
  ) async {
    final state = await start(tester);
    state.go('splash', root: true);
    state.intro.stop();
    for (final frame in {
      'trace': .10,
      'assemble': .28,
      'compose': .50,
      'sheen': .74,
      'signature': 1.0,
    }.entries) {
      state.intro.value = frame.value;
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(Prototype),
        matchesGoldenFile('goldens/opening-${frame.key}.png'),
      );
    }
    await tester.pumpWidget(const MaterialApp(home: Prototype()));
    await tester.pump(const Duration(milliseconds: 2200));
    expect(find.byType(BrandOpening), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Net Z'), findsOneWidget);
    expect(find.byType(BrandOpening), findsNothing);
  });

  testWidgets('save phone design review images', (tester) async {
    final state = await start(tester);
    for (final route in [
      'welcome',
      'profile-photo',
      'home',
      'venues',
      'academy',
      'store',
      'games',
    ]) {
      state.go(route, root: true);
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(Prototype),
        matchesGoldenFile('goldens/$route.png'),
      );
      if (route == 'home') {
        await tester.drag(
          find.byType(SingleChildScrollView).first,
          const Offset(0, -220),
        );
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(Prototype),
          matchesGoldenFile('goldens/home-tiles.png'),
        );
      }
      if (route == 'store') {
        await tester.ensureVisible(find.text('Popular Brands'));
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(Prototype),
          matchesGoldenFile('goldens/store-bottom.png'),
        );
      }
    }
  });
}

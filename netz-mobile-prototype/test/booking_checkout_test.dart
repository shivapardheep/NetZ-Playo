import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netz_mobile_prototype/api.dart';
import 'package:netz_mobile_prototype/connected.dart';
import 'package:netz_mobile_prototype/design.dart';

class CheckoutApi extends NetzApi {
  CheckoutApi() : super(baseUrl: 'http://localhost') {
    user = {'id': 'player'};
  }
  final int time = DateTime.now().millisecondsSinceEpoch;
  late final Json quote = {
    'id': 'quote-1',
    'venue': 'Net Z Rajajinagar',
    'venue_id': 'b1',
    'court': 2,
    'date': '2026-10-10',
    'hour': 19,
    'amount': 45000,
    'expires': time + 180000,
    'server_time': time,
    'policy': {
      'version': 'local-court-demo-v1',
      'title': 'Local demonstration reservation',
      'text': 'One hour of synthetic court inventory. No money is collected, no real admission is granted, and cancellation releases only this local reservation. No refund is involved.',
    },
  };
  late Json hold = {
    'id': 'hold-1',
    'quote': quote,
    'status': 'active',
    'expires': time + 300000,
    'server_time': time,
  };
  final confirmationKeys = <String?>[];
  Json? submitted;
  bool failConfirmation = false;
  @override
  Future<void> refresh() async {}
  @override
  Future<dynamic> request(
    String path, {
    String method = 'GET',
    Json? body,
    String? key,
  }) async {
    if (path == '/booking-holds' || path == '/booking-holds/hold-1') {
      return {...hold};
    }
    if (path.endsWith('/release')) {
      hold['status'] = 'released';
      return {...hold};
    }
    if (path == '/bookings') {
      confirmationKeys.add(key);
      submitted = body;
      if (failConfirmation) {
        throw const ApiFailure('Connection timed out. Retry this request.', 0);
      }
      hold['status'] = 'confirmed';
      return {'id': 'booking-1'};
    }
    throw StateError(path);
  }

  void logout() {
    user = null;
    notifyListeners();
  }
}

void main() {
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/fonts/Manrope.ttf'))).load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
  Future<void> mount(
    WidgetTester tester,
    Widget page, {
    double width = 390,
    double scale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 844);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      MaterialApp(
        theme: Z.theme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: page,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('account activity resumes its persisted checkout', (
    tester,
  ) async {
    final api = CheckoutApi();
    api.account = {
      'holds': [api.hold],
    };
    addTearDown(api.dispose);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await mount(tester, ActivityPage(api: api, initial: 'Bookings'));
    await tester.tap(find.text('Resume checkout'));
    await tester.pumpAndSettle();
    expect(find.text('Court held for 5:00'), findsOneWidget);
    expect(find.text('Confirm demo reservation'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets(
    'quote and held checkout reflow at all reference widths and larger text',
    (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final width in [360.0, 390.0, 430.0]) {
        for (final scale in [1.0, 1.3]) {
          final api = CheckoutApi();
          await mount(
            tester,
            BookingCheckoutPage(api: api, quote: api.quote),
            width: width,
            scale: scale,
          );
          final button = find.widgetWithText(ActionButton, 'Hold this court');
          await reveal(tester, button);
          expect(tester.takeException(), isNull);
          await tester.tap(button);
          await tester.pumpAndSettle();
          await reveal(
            tester,
            find.widgetWithText(ActionButton, 'Confirm demo reservation'),
          );
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
          api.dispose();
        }
      }
    },
  );
  testWidgets(
    'exact terms gate confirmation and an ambiguous retry keeps its operation key',
    (tester) async {
      final api = CheckoutApi();
      addTearDown(api.dispose);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await mount(tester, BookingCheckoutPage(api: api, holdId: 'hold-1'));
      final confirm = find.widgetWithText(
        ActionButton,
        'Confirm demo reservation',
      );
      await reveal(tester, confirm);
      expect(tester.widget<ActionButton>(confirm).onTap, isNull);
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pumpAndSettle();
      api.failConfirmation = true;
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(
        find.text('Connection timed out. Retry this request.'),
        findsOneWidget,
      );
      api.failConfirmation = false;
      await reveal(tester, confirm);
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      expect(api.confirmationKeys.length, 2);
      expect(api.confirmationKeys.first, api.confirmationKeys.last);
      expect(api.submitted!['policy_version'], 'local-court-demo-v1');
      expect(api.submitted!['accepted'], true);
      expect(find.text('View my bookings'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'released or expired checkout cannot confirm and logout hides private selection',
    (tester) async {
      final api = CheckoutApi();
      addTearDown(api.dispose);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await mount(tester, BookingCheckoutPage(api: api, holdId: 'hold-1'));
      await reveal(tester, find.text('Release this court'));
      await tester.tap(find.text('Release this court'));
      await tester.pumpAndSettle();
      expect(find.text('Confirm demo reservation'), findsNothing);
      expect(find.text('Choose another time'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      api.hold['status'] = 'expired';
      api.hold['expires'] = api.time;
      await mount(tester, BookingCheckoutPage(api: api, holdId: 'hold-1'));
      await reveal(tester, find.text('Choose another time'));
      expect(find.text('Confirm demo reservation'), findsNothing);
      api.logout();
      await tester.pumpAndSettle();
      expect(find.text('Net Z Rajajinagar'), findsNothing);
      expect(api.confirmationKeys, isEmpty);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('held checkout design review', (tester) async {
    final api = CheckoutApi();
    addTearDown(api.dispose);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await mount(
      tester,
      RepaintBoundary(
        key: const ValueKey('checkout-review'),
        child: BookingCheckoutPage(api: api, holdId: 'hold-1'),
      ),
    );
    await expectLater(
      find.byKey(const ValueKey('checkout-review')),
      matchesGoldenFile('connected-goldens/checkout.png'),
    );
    await tester.pumpWidget(const SizedBox());
  });
}

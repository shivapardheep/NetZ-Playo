import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netz_mobile_prototype/api.dart';
import 'package:netz_mobile_prototype/connected.dart';
import 'package:netz_mobile_prototype/design.dart';

import 'academy_test.dart' show AcademyFixture;

class SwitchFixture extends AcademyFixture {
  SwitchFixture({this.remaining = 3, this.empty = false});
  final int remaining;
  final bool empty;
  bool failOnce = false;
  Completer<dynamic>? loading;
  final keys = <String?>[];
  Json get quota => {
    'month': '2026-11',
    'limit': 3,
    'used': 3 - remaining,
    'remaining': remaining,
    'rollover': false,
  };
  Json get target => {
    ...AcademyFixture.session,
    'id': 'evening',
    'batch': 'Flexible evening · Demo',
    'hour': 19,
    'available_seats': 3,
  };
  @override
  Future<dynamic> request(
    String path, {
    String method = 'GET',
    Json? body,
    String? key,
  }) async {
    if (path.endsWith('/switch-options')) {
      return loading == null
          ? {
              'source': AcademyFixture.session,
              'allowance': quota,
              'options': empty ? [] : [target],
            }
          : loading!.future;
    }
    if (path.endsWith('/switch')) {
      keys.add(key);
      if (failOnce) {
        failOnce = false;
        throw const ApiFailure(
          'Connection timed out. Retry the same switch.',
          0,
        );
      }
      return {'id': 'switch', 'allowance': quota};
    }
    return super.request(path, method: method, body: body, key: key);
  }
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
  Future<void> mount(
    WidgetTester t,
    SwitchFixture api, {
    double width = 390,
    double scale = 1,
  }) async {
    t.view.physicalSize = Size(width, 844);
    t.view.devicePixelRatio = 1;
    await t.pumpWidget(
      MaterialApp(
        theme: Z.theme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: RepaintBoundary(
          key: const ValueKey('switch-review'),
          child: AcademyClassSwitchPage(api: api, classId: 'class'),
        ),
      ),
    );
  }

  testWidgets(
    'class switching, exhausted and empty layouts fit phone widths and larger text',
    (t) async {
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final cases = {
        'switch-available': SwitchFixture(),
        'switch-exhausted': SwitchFixture(remaining: 0),
        'switch-empty': SwitchFixture(empty: true),
      };
      for (final api in cases.values) {
        addTearDown(api.dispose);
      }
      await mount(t, cases.values.first);
      await t.runAsync(() async {
        await precacheImage(
          const AssetImage('assets/academy-batches-3d.png'),
          t.element(find.byType(AcademyHero)),
        );
      });
      await t.pumpWidget(const SizedBox());
      for (final width in [360.0, 390.0, 430.0]) {
        for (final scale in [1.0, 1.3]) {
          for (final entry in cases.entries) {
            await mount(t, entry.value, width: width, scale: scale);
            await t.pumpAndSettle();
            expect(
              t.takeException(),
              isNull,
              reason: '${entry.key} $width $scale',
            );
            if (width == 390 && scale == 1) {
              final boundary = t.renderObject<RenderRepaintBoundary>(
                find.byKey(const ValueKey('switch-review')),
              );
              await t.runAsync(() async {
                final image = await boundary.toImage();
                final bytes = await image.toByteData(
                  format: ui.ImageByteFormat.png,
                );
                await Directory('test/academy-review').create(recursive: true);
                await File('test/academy-review/${entry.key}.png')
                    .writeAsBytes(bytes!.buffer.asUint8List());
                image.dispose();
              });
            }
            await t.drag(find.byType(Scrollable).first, const Offset(0, -1000));
            await t.pumpAndSettle();
            expect(
              t.takeException(),
              isNull,
              reason: 'scrolled ${entry.key} $width $scale',
            );
            if (entry.key != 'switch-available') {
              expect(
                t
                    .widget<ActionButton>(
                      find.widgetWithText(ActionButton, 'Review class switch'),
                    )
                    .onTap,
                isNull,
              );
            }
            await t.pumpWidget(const SizedBox());
          }
        }
      }
    },
  );
  testWidgets(
    'confirmation is required and retry uses the original switch key',
    (t) async {
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final api = SwitchFixture()..failOnce = true;
      addTearDown(api.dispose);
      await mount(t, api);
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text('Flexible evening · Demo'),
        350,
        scrollable: find.byType(Scrollable).first,
      );
      await t.tap(find.text('Flexible evening · Demo'));
      await t.pumpAndSettle();
      final review = find.widgetWithText(ActionButton, 'Review class switch');
      await t.ensureVisible(review);
      await t.tap(review);
      await t.pumpAndSettle();
      expect(api.keys, isEmpty);
      await t.tap(find.text('Keep my class'));
      await t.pumpAndSettle();
      expect(api.keys, isEmpty);
      await t.tap(review);
      await t.pumpAndSettle();
      await t.tap(find.text('Switch this class'));
      await t.pumpAndSettle();
      expect(api.keys.length, 1);
      expect(
        find.text('Connection timed out. Retry the same switch.'),
        findsOneWidget,
      );
      await t.ensureVisible(review);
      await t.tap(review);
      await t.pumpAndSettle();
      await t.tap(find.text('Switch this class'));
      await t.pumpAndSettle();
      expect(api.keys.length, 2);
      expect(api.keys[0], isNotNull);
      expect(api.keys[0], api.keys[1]);
    },
  );
  testWidgets('a late class-options response cannot reappear after sign-out', (
    t,
  ) async {
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final api = SwitchFixture()..loading = Completer<dynamic>();
    addTearDown(api.dispose);
    await mount(t, api);
    await t.pump(const Duration(seconds: 1));
    api.revoke();
    api.loading!.complete({
      'source': AcademyFixture.session,
      'allowance': api.quota,
      'options': [api.target],
    });
    await t.pumpAndSettle();
    expect(find.text('Flexible evening · Demo'), findsNothing);
    expect(find.text('Your account changed.'), findsOneWidget);
  });
}

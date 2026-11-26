import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netz_mobile_prototype/brand_opening.dart';
import 'package:netz_mobile_prototype/connected.dart';
import 'package:netz_mobile_prototype/design.dart';

import 'connected_test.dart' as fixtures;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/fonts/Manrope.ttf'))).load();
  });
  testWidgets(
    'traced logo opening reflows and renders complete animation frames',
    (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      await tester.runAsync(() async {
        await precacheImage(
          const AssetImage(BrandOpening.wordmark),
          tester.element(find.byType(SizedBox).first),
        );
      });
      Future<void> frame(double width, double scale, double progress) async {
        tester.view.physicalSize = Size(width, 844);
        await tester.pumpWidget(
          MaterialApp(
            theme: Z.theme,
            home: MediaQuery(
              data: MediaQueryData(
                size: Size(width, 844),
                textScaler: TextScaler.linear(scale),
              ),
              child: RepaintBoundary(
                key: const ValueKey('opening-frame'),
                child: Scaffold(
                  body: BrandOpening(progress: progress, onSkip: () {}),
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 80));
        expect(
          tester.takeException(),
          isNull,
          reason: '$width / $scale / $progress',
        );
      }

      for (final width in [360.0, 390.0, 430.0]) {
        for (final scale in [1.0, 1.3]) {
          for (final progress in [0.0, .2, .34, .50, .74, 1.0]) {
            await frame(width, scale, progress);
          }
        }
      }
      final dir = Directory('test/ui-review/opening-signature')
        ..createSync(recursive: true);
      for (var i = 0; i <= 40; i++) {
        await frame(390, 1, i / 40);
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('opening-frame')),
        );
        await tester.runAsync(() async {
          final image = await boundary.toImage();
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await File('${dir.path}/frame-${i.toString().padLeft(2, '0')}.png')
              .writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
    },
  );
  testWidgets(
    'connected opening completes, skips, and shortens reduced motion once',
    (tester) async {
      for (final mode in ['normal', 'skip', 'reduced']) {
        final api = fixtures.fixtureApi();
        addTearDown(api.dispose);
        await tester.pumpWidget(
          MaterialApp(
            theme: Z.theme,
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: mode == 'reduced'),
              child: AppShell(key: ValueKey(mode), api: api),
            ),
          ),
        );
        await tester.pump();
        expect(find.byType(BrandOpening), findsOneWidget);
        if (mode == 'skip') {
          await tester.tap(find.byKey(const ValueKey('skip-brand-opening')));
        } else {
          if (mode == 'reduced') {
            expect(
              tester
                  .widget<BrandOpening>(find.byType(BrandOpening))
                  .reducedMotion,
              isTrue,
            );
          }
          await tester.pump(
            mode == 'reduced'
                ? const Duration(milliseconds: 500)
                : BrandOpening.duration,
          );
        }
        await tester.pumpAndSettle();
        expect(find.byType(BrandOpening), findsNothing);
        expect(find.text('Find a court'), findsOneWidget);
        await tester.pump(BrandOpening.duration);
        expect(find.byType(BrandOpening), findsNothing);
        await tester.pumpWidget(const SizedBox());
      }
    },
  );
  testWidgets(
    'logo replay skip returns once without removing the parent route',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: Z.theme,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const LogoReplay()),
                ),
                child: const Text('Replay test'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Replay test'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const ValueKey('skip-brand-opening')));
      await tester.pumpAndSettle();
      await tester.pump(BrandOpening.duration);
      expect(find.text('Replay test'), findsOneWidget);
      expect(find.byType(LogoReplay), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}

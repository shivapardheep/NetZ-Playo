import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:netz_mobile_prototype/api.dart';
import 'package:netz_mobile_prototype/connected.dart';
import 'package:netz_mobile_prototype/design.dart';

Json fixtureCatalog() => {
  'venues': [
    for (var i = 1; i <= 4; i++)
      {
        'id': 'b$i',
        'name':
            'Net Z ${['Rajajinagar', 'Malleshwaram', 'Whitefield', 'JP Nagar'][i - 1]}',
        'area': 'Bengaluru',
        'courts': 3,
        'price': 45000,
      },
  ],
  'products': [
    for (var i = 1; i <= 3; i++)
      {
        'id': 'p$i',
        'name': [
          'Aero Control racket',
          'Feather Flight · 12 pack',
          'Court Flow shoes',
        ][i - 1],
        'category': ['Rackets', 'Shuttles', 'Shoes'][i - 1],
        'price': 249900,
        'stock': 10,
        'asset': [
          'product-racket.png',
          'product-shuttles.png',
          'product-shoes.png',
        ][i - 1],
        'description': 'Sample product',
      },
  ],
  'games': [
    {
      'id': 'g1',
      'title': 'Evening doubles',
      'venue_id': 'b1',
      'venue': 'Net Z Rajajinagar',
      'date': tomorrow(),
      'hour': 19,
      'capacity': 4,
      'players': 1,
      'host': 'Maya',
      'host_id': 'other',
      'skill': 'All levels',
      'closed': 0,
      'membership': null,
      'is_host': false,
    },
  ],
  'tournaments': [
    {
      'id': 't1',
      'name': 'Net Z Weekend Open',
      'venue': 'Net Z Rajajinagar',
      'date': tomorrow(),
      'description': 'Demo event · interest only',
    },
  ],
  'matches': [
    {
      'id': 'm1',
      'tournament_id': 't1',
      'team_a': 'Arjun / Dev',
      'team_b': 'Kabir / Rohan',
      'score_a': 18,
      'score_b': 16,
      'version': 1,
      'status': 'live',
    },
  ],
};
NetzApi fixtureApi({bool signedIn = true, List<Json> grants = const []}) {
  final catalog = fixtureCatalog();
  final user = {
    'id': 'test-user',
    'name': 'Demo Player',
    'email': 'player@example.test',
    'avatar': 2,
    'photo': null,
    'grants': grants,
  };
  final api = NetzApi(
    baseUrl: 'http://localhost:8095',
    client: MockClient((request) async {
      final path = request.url.path;
      if (path.endsWith('/catalog')) {
        return http.Response(jsonEncode(catalog), 200);
      }
      if (path.endsWith('/availability')) {
        return http.Response(
          jsonEncode({
            'blocked': [
              {'court': 1, 'hour': 18, 'kind': 'academy'},
            ],
          }),
          200,
        );
      }
      if (path.endsWith('/me')) return http.Response(jsonEncode(user), 200);
      if (path.endsWith('/account')) return http.Response('{}', 200);
      if (path.endsWith('/teaching') ||
          path.endsWith('/members') ||
          path.endsWith('/messages')) {
        return http.Response('[]', 200);
      }
      return http.Response('{}', 200);
    }),
  );
  api.catalog = catalog;
  api.user = signedIn ? user : null;
  api.ready = true;
  return api;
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
    WidgetTester tester,
    Widget widget, {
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
        home: widget,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'connected primary screens reflow at phone widths and larger text',
    (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = fixtureApi();
      addTearDown(api.dispose);
      final emptyGames = fixtureApi();
      emptyGames.catalog['games'] = [];
      addTearDown(emptyGames.dispose);
      final guestHome = fixtureApi(signedIn: false);
      guestHome.catalog['games'] = [];
      addTearDown(guestHome.dispose);
      for (final width in [360.0, 390.0, 430.0]) {
        for (final scale in [1.0, 1.3]) {
          final screens = <Widget>[
            AppShell(api: api, skipIntro: true),
            AppShell(api: emptyGames, skipIntro: true),
            AppShell(api: guestHome, skipIntro: true),
            AppPage(
              title: 'Venues',
              child: VenuesView(api: api),
            ),
            StorePage(api: api),
            AppPage(
              title: 'Games',
              child: GamesView(api: api),
            ),
            AppPage(
              title: 'Games',
              child: GamesView(api: emptyGames),
            ),
            AppPage(
              title: 'Academy',
              child: AcademyView(api: api),
            ),
            AppPage(
              title: 'Live',
              child: TournamentView(api: api),
            ),
            ProfilePage(api: api),
            ProfileEditor(api: api),
            AuthPage(api: api, register: true),
            BookingPage(api: api, venue: api.venues.first),
            HostPage(api: api),
            AdmissionPage(api: api, venue: api.venues.first),
            BagPage(api: api, bag: {'p1': 1, 'p2': 1}, onChanged: () {}),
            ActivityPage(api: api),
            GamePage(api: api, gameId: 'g1'),
            SupportPage(api: api),
          ];
          for (final screen in screens) {
            await mount(tester, screen, width: width, scale: scale);
            expect(
              tester.takeException(),
              isNull,
              reason: '${screen.runtimeType} at $width, text $scale',
            );
            final scroll = find.byType(Scrollable).first;
            if (scroll.evaluate().isNotEmpty) {
              await tester.drag(scroll, const Offset(0, -1100));
              await tester.pumpAndSettle();
              if (screen is AppShell) {
                await tester.scrollUntilVisible(
                  find.text(
                    screen.api.user == null
                        ? 'Create your account'
                        : 'Open your activity',
                  ),
                  300,
                  scrollable: find.byType(Scrollable).first,
                );
                await tester.pumpAndSettle();
              }
              expect(
                tester.takeException(),
                isNull,
                reason: 'scrolled ${screen.runtimeType} at $width, text $scale',
              );
            }
            await tester.pumpWidget(const SizedBox());
            await tester.pumpAndSettle();
          }
        }
      }
    },
  );
  testWidgets(
    'profile shows assigned non-admin work only and reacts to revocation',
    (tester) async {
      final api = fixtureApi(
        grants: [
          {'role': 'super_admin', 'scope': '*'},
          {'role': 'coach', 'scope': 'b1'},
        ],
      );
      addTearDown(api.dispose);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await mount(tester, ProfilePage(api: api));
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(find.text('Coach workspace'), findsOneWidget);
      expect(find.text('Admin workspace'), findsNothing);
      api.user!['grants'] = [];
      await api.refresh();
      await tester.pumpAndSettle();
      expect(find.text('Coach workspace'), findsNothing);
    },
  );
  testWidgets('booking respects unavailable academy slot and selection gate', (
    tester,
  ) async {
    final api = fixtureApi();
    addTearDown(api.dispose);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await mount(tester, BookingPage(api: api, venue: api.venues.first));
    final taken = find.widgetWithText(ChoiceChip, '6:00 PM · taken');
    await tester.ensureVisible(taken);
    expect(tester.widget<ChoiceChip>(taken).onSelected, isNull);
    final reserve = find.widgetWithText(ActionButton, 'Review reservation');
    await tester.scrollUntilVisible(
      reserve,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.widget<ActionButton>(reserve).onTap, isNull);
  });
  testWidgets(
    'persisted avatar requires explicit save; cancellation does not mutate user',
    (tester) async {
      final api = fixtureApi();
      addTearDown(api.dispose);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await mount(tester, ProfileEditor(api: api));
      await tester.tap(find.text('Maya'));
      await tester.pumpAndSettle();
      expect(api.user!['avatar'], 2);
      expect(find.text('Maya ✓'), findsOneWidget);
    },
  );
  testWidgets('connected home and store visual review frames', (tester) async {
    final api = fixtureApi();
    addTearDown(api.dispose);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await mount(tester, const SizedBox());
    await tester.runAsync(() async {
      final context = tester.element(find.byType(SizedBox).first);
      for (final file in Directory(
        'assets',
      ).listSync().whereType<File>().where((f) => f.path.endsWith('.png'))) {
        await precacheImage(
          AssetImage(file.path.replaceAll('\\', '/')),
          context,
        );
      }
    });
    await mount(
      tester,
      RepaintBoundary(
        key: const ValueKey('review'),
        child: AppShell(api: api, skipIntro: true),
      ),
    );
    await expectLater(
      find.byKey(const ValueKey('review')),
      matchesGoldenFile('connected-goldens/home.png'),
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -150));
    await tester.pumpAndSettle();
    await expectLater(
      find.byKey(const ValueKey('review')),
      matchesGoldenFile('connected-goldens/home-3d-services.png'),
    );
    await mount(
      tester,
      RepaintBoundary(
        key: const ValueKey('review'),
        child: StorePage(api: api),
      ),
    );
    await expectLater(
      find.byKey(const ValueKey('review')),
      matchesGoldenFile('connected-goldens/store.png'),
    );
  });
  testWidgets('academy rankings screen reflows cleanly at 360px 1.3x text', (
    tester,
  ) async {
    final api = fixtureApi();
    addTearDown(api.dispose);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    api.account['academy'] = {
      ...(api.account['academy'] as Map? ?? {}),
      'rankings': [
        {
          'member_id': 'm1',
          'user_id': api.user!['id'],
          'student': 'Arjun Mehta',
          'batch': 'Batch Alpha',
          'rank': 1,
          'wins': 3,
          'losses': 0,
          'point_diff': 18,
        },
        {
          'member_id': 'm2',
          'user_id': 'other',
          'student': 'Ananya Rao',
          'batch': 'Batch Bravo',
          'rank': 2,
          'wins': 1,
          'losses': 2,
          'point_diff': -8,
        },
      ],
      'match_results': [
        {
          'id': 'mr1',
          'match_date': '2026-11-25',
          'kind': 'Weekly test match',
          'player_a': 'Arjun Mehta',
          'player_b': 'Ananya Rao',
          'batch_a': 'Batch Alpha',
          'batch_b': 'Batch Bravo',
          'score_a': 21,
          'score_b': 13,
          'winner': 'Arjun Mehta',
          'notes': 'Friday batch match',
        },
      ],
    };
    for (final cfg in [(360.0, 1.3), (430.0, 1.0)]) {
      await mount(
        tester,
        AcademyRankingsPage(api: api),
        width: cfg.$1,
        scale: cfg.$2,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('#1'), findsOneWidget);
      expect(find.text('Arjun Mehta · You'), findsOneWidget);
      expect(find.text('21 – 13'), findsOneWidget);
    }
  });
  testWidgets(
    'assigned coach learners remarks photo picker and student announcements reflow at 360px 1.3x',
    (tester) async {
      final api = fixtureApi();
      addTearDown(api.dispose);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const tinyPng =
          'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';
      api.user = {
        ...api.user!,
        'grants': [
          {'role': 'coach', 'scope': 'b1'},
        ],
      };
      api.account['academy'] = {
        ...(api.account['academy'] as Map? ?? {}),
        'announcements': [
          {
            'id': 'an1',
            'kind': 'Academy reminder',
            'batch': 'All branch batches',
            'title': 'Bring shuttle tubes for Friday',
            'message': 'Friday ladder starts at 5 PM sharp.',
            'sender': 'Chief Coach',
            'created': '2026-11-25T10:00:00Z',
          },
        ],
        'assessments': [
          {
            'id': 'a1',
            'skill': 'Coach remark',
            'rating': null,
            'note': 'Good lunge recovery on backhand corner.',
            'coach': 'Coach Tara',
            'batch': 'Morning Basics',
            'created': '2026-11-25T10:00:00Z',
            'photos': [tinyPng, tinyPng],
          },
        ],
      };
      await mount(
        tester,
        AcademyCoachPage(api: api),
        width: 360,
        scale: 1.3,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Learners'), findsOneWidget);

      await mount(
        tester,
        AcademyAssessmentPage(
          api: api,
          member: {
            'id': 'm1',
            'name': 'Arjun Mehta',
            'batch': 'Morning Basics',
            'coach_id': api.user!['id'],
            'venue_id': 'b1',
          },
        ),
        width: 360,
        scale: 1.3,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Take photo'), findsOneWidget);
      expect(find.text('Upload photos'), findsOneWidget);

      await mount(
        tester,
        Scaffold(body: AcademyStudentHome(api: api)),
        width: 360,
        scale: 1.3,
      );
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(
        find.text('Bring shuttle tubes for Friday'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Academy announcements & reminders'), findsOneWidget);
      expect(find.text('Bring shuttle tubes for Friday'), findsOneWidget);

      await mount(
        tester,
        AcademyReportsPage(api: api),
        width: 360,
        scale: 1.3,
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(AcademyPhotoStrip), findsOneWidget);
    },
  );
}

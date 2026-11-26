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

class CompetitionFixture extends AcademyFixture {
  CompetitionFixture({super.coach, bool empty = false})
    : super(empty: empty) {
    if (has('coach')) user!['grants'] = [...grants, {'role': 'head_coach', 'scope': 'b1'}, {'role': 'head_matches', 'scope': 'b1'}];
    account['competition'] = {
      'matches': empty
          ? []
          : [
              {
                ...game,
                'state': 'final',
                'winner': 'a',
                'result': 'Won',
                'score': {
                  'games': [
                    [21, 15],
                  ],
                  'winner': 'a',
                },
              },
              {
                ...game,
                'id': 'trial',
                'kind': 'trial',
                'state': 'final',
                'winner': 'b',
                'result': 'Lost',
                'score': {
                  'games': [
                    [18, 21],
                  ],
                  'winner': 'b',
                },
              },
            ],
      'rankings': empty ? [] : [rank],
      'year': '2026',
    };
  }
  static const scoringToken = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
  Json get rank => {
    'player_id': 'student',
    'name': 'Demo Arjun 1',
    'rank': 1,
    'discipline': 'singles',
    'points': 100,
    'events': 1,
  };
  Json get game => {
    'id': 'match',
    'event_id': 'event',
    'event': 'Academy matchcraft · Demo',
    'venue': 'Net Z JP Nagar',
    'date': '2026-11-11',
    'kind': 'test',
    'discipline': 'singles',
    'round': 1,
    'position': 1,
    'state': 'ready',
    'version': 1,
    'updated': '2026-11-11T10:00:00Z',
    'team_a': 'Demo Arjun 1',
    'team_b': 'Demo Arjun 2',
    'score': {
      'games': [
        [0, 0],
      ],
      'winner': null,
    },
    'winner': null,
    'rules': {'best_of': 1, 'target': 21, 'cap': 30},
    'slot': null,
  };
  Json get event => {
    'id': 'event',
    'name': 'Academy matchcraft · Demo',
    'venue_id': 'b1',
    'venue': 'Net Z JP Nagar',
    'date': '2026-11-11',
    'kind': 'test',
    'discipline': 'singles',
    'status': 'active',
    'rules': {'best_of': 1, 'target': 21, 'cap': 30},
    'entries': [
      {
        'id': 'entry',
        'seed': 1,
        'players': [
          {'id': 'student', 'name': 'Demo Arjun 1'},
        ],
      },
    ],
    'matches': [game],
  };
  Json get feed => {
    'events': [event],
    'standings': {
      'year': '2026',
      'rows': [rank],
    },
    'venues': [
      {'id': 'b1', 'name': 'Net Z JP Nagar'},
    ],
    'players': [
      {'id': 'student', 'name': 'Demo Arjun 1', 'venue_id': 'b1'},
    ],
  };
  Completer<dynamic>? delayed;
  bool failPoint = false;
  final List<Json> points = [];
  @override
  Future<dynamic> request(
    String path, {
    String method = 'GET',
    Json? body,
    String? key,
  }) async {
    if (path == '/competition/teaching') {
      return delayed == null ? feed : delayed!.future;
    }
    if (path == '/competition/public') return feed;
    if (path.endsWith('/umpire/view')) return game;
    if (path.endsWith('/umpire/score')) {
      points.add(Json.from(body!));
      if (failPoint) {
        failPoint = false;
        throw const ApiFailure('Connection timed out', 0);
      }
      return {
        ...game,
        'state': 'live',
        'version': 2,
        'score': {
          'games': [
            [1, 0],
          ],
          'winner': null,
        },
      };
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
    WidgetTester tester,
    Widget screen, {
    double width = 390,
    double scale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 844);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      MaterialApp(
        theme: Z.theme,
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: RepaintBoundary(
          key: const ValueKey('competition-review'),
          child: screen,
        ),
      ),
    );
  }

  testWidgets(
    'competition screens reflow at phone widths and large text with 3D artwork',
    (tester) async {
      final api = CompetitionFixture(coach: true),
          empty = CompetitionFixture(empty: true);
      addTearDown(api.dispose);
      addTearDown(empty.dispose);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await mount(tester, const SizedBox());
      await tester.runAsync(() async {
        final context = tester.element(find.byType(SizedBox).first);
        for (final name in ['coach', 'batches', 'progress']) {
          await precacheImage(
            AssetImage('assets/academy-$name-3d.png'),
            context,
          );
        }
      });
      final screens = <String, Widget>{
        'student-matches': StudentMatchesPage(api: api),
        'student-matches-empty': StudentMatchesPage(api: empty),
        'season-rankings': CompetitionRankingsPage(api: api),
        'tournament-hub': CompetitionHub(api: api),
        'coach-match-studio': CompetitionHub(api: api, teaching: true),
        'match-draw': CompetitionEventPage(
          api: api,
          eventId: 'event',
          teaching: true,
        ),
        'create-training-match': CompetitionCreatePage(
          api: api,
          data: api.feed,
        ),
        'doubles-entry': CompetitionEntryPage(
          api: api,
          event: {...api.event, 'discipline': 'doubles', 'entries': []},
          players: api.list(api.feed, 'players'),
        ),
        'umpire-scoreboard': CompetitionUmpirePage(
          api: api,
          initial: CompetitionFixture.scoringToken,
        ),
      };
      for (final width in [360.0, 390.0, 430.0]) {
        for (final scale in [1.0, 1.3]) {
          for (final entry in screens.entries) {
            await mount(tester, entry.value, width: width, scale: scale);
            await tester.pumpAndSettle();
            expect(
              tester.takeException(),
              isNull,
              reason: '${entry.key} $width $scale',
            );
            if (width == 390 && scale == 1) {
              final boundary = tester.renderObject<RenderRepaintBoundary>(
                find.byKey(const ValueKey('competition-review')),
              );
              await tester.runAsync(() async {
                final im = await boundary.toImage();
                final bytes = await im.toByteData(
                  format: ui.ImageByteFormat.png,
                );
                await Directory('test/competition-review')
                    .create(recursive: true);
                await File('test/competition-review/${entry.key}.png')
                    .writeAsBytes(bytes!.buffer.asUint8List());
                im.dispose();
              });
            }
            await tester.drag(
              find.byType(Scrollable).first,
              const Offset(0, -1100),
            );
            await tester.pumpAndSettle();
            expect(
              tester.takeException(),
              isNull,
              reason: 'Scrolled ${entry.key} $width $scale',
            );
            await tester.pumpWidget(const SizedBox());
          }
        }
      }
    },
  );
  testWidgets(
    'student filters separate trial scores and private matches disappear on logout',
    (tester) async {
      final api = CompetitionFixture();
      addTearDown(api.dispose);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await mount(tester, StudentMatchesPage(api: api));
      await tester.pumpAndSettle();
      expect(find.text('2 played'), findsOneWidget);
      await tester.ensureVisible(find.text('Trial'));
      await tester.tap(find.text('Trial'));
      await tester.pumpAndSettle();
      expect(find.byType(CompetitionMatchCard), findsOneWidget);
      expect(
        tester
            .widget<CompetitionMatchCard>(find.byType(CompetitionMatchCard))
            .match['kind'],
        'trial',
      );
      api.revoke();
      await tester.pumpAndSettle();
      expect(find.byType(CompetitionMatchCard), findsNothing);
      expect(find.text('Your match record is personal.'), findsOneWidget);
    },
  );
  testWidgets(
    'late coach match response is discarded after role or account changes',
    (tester) async {
      final api = CompetitionFixture(coach: true);
      addTearDown(api.dispose);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      api.delayed = Completer<dynamic>();
      await mount(tester, CompetitionHub(api: api, teaching: true));
      await tester.pump();
      api.revoke();
      api.delayed!.complete(api.feed);
      await tester.pumpAndSettle();
      expect(find.text('Academy matchcraft · Demo'), findsNothing);
      expect(find.text('Coach access required'), findsOneWidget);
    },
  );
  testWidgets(
    'umpire retries preserve point identity and block new points until reconciled',
    (tester) async {
      final api = CompetitionFixture()..failPoint = true;
      addTearDown(api.dispose);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await mount(
        tester,
        CompetitionUmpirePage(
          api: api,
          initial: CompetitionFixture.scoringToken,
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('+1 · Side A'));
      await tester.tap(find.text('+1 · Side A'));
      await tester.pumpAndSettle();
      expect(api.points.length, 1);
      expect(
        tester
            .widget<ActionButton>(
              find.widgetWithText(ActionButton, '+1 · Side B'),
            )
            .onTap,
        isNull,
      );
      await tester.ensureVisible(find.text('Retry pending point'));
      await tester.tap(find.text('Retry pending point'));
      await tester.pumpAndSettle();
      expect(api.points.length, 2);
      expect(api.points[0], api.points[1]);
      expect(find.text('Retry pending point'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'coach entry form hides learner choices after access revocation',
    (tester) async {
      final api = CompetitionFixture(coach: true);
      addTearDown(api.dispose);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await mount(
        tester,
        CompetitionEntryPage(
          api: api,
          event: {...api.event, 'entries': []},
          players: api.list(api.feed, 'players'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add guest by name'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Demo Arjun 1').last);
      await tester.pumpAndSettle();
      expect(find.text('Demo Arjun 1'), findsOneWidget);
      api.revoke();
      await tester.pumpAndSettle();
      expect(find.text('Demo Arjun 1'), findsNothing);
      expect(find.text('Access changed'), findsOneWidget);
    },
  );
}

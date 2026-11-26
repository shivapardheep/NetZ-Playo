import 'dart:async';
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netz_mobile_prototype/api.dart';
import 'package:netz_mobile_prototype/connected.dart';
import 'package:netz_mobile_prototype/design.dart';

import 'connected_test.dart' as fixtures;

class _DocumentPicker extends FilePicker {
  String? savedName;
  Uint8List? savedBytes;

  @override
  Future<String?> saveFile({String? dialogTitle, String? fileName, String? initialDirectory, FileType type = FileType.any, List<String>? allowedExtensions, Uint8List? bytes, bool lockParentWindow = false}) async {
    savedName = fileName;
    savedBytes = bytes;
    return fileName;
  }
}

class AcademyFixture extends NetzApi {
  AcademyFixture({bool coach = false, bool empty = false}) {
    user = {
      'id': coach ? 'coach' : 'student',
      'name': 'Demo Player',
      'email': coach ? 'coach@academy.test' : 'student@academy.test',
      'avatar': 2,
      'grants': coach
          ? [
              {'role': 'coach', 'scope': 'b1'},
            ]
          : [],
    };
    catalog = fixtures.fixtureCatalog();
    catalog['academy'] = {
      'batches': [batch],
      'coaches': [
        {'id': 'coach', 'name': 'Coach Maya', 'venue_id': 'b1'},
      ],
      'classes': [session],
    };
    account = {
      'academy': {
        'memberships': empty ? [] : [member],
        'classes': empty
            ? []
            : [
                session,
                {
                  ...session,
                  'id': 'past',
                  'date': '2020-01-01',
                  'status': 'completed',
                  'attendance': 'present',
                },
              ],
        'leave': empty
            ? []
            : [
                {
                  'id': 'student-leave',
                  'class_id': 'class',
                  'member_id': 'member',
                  'reason': 'Family commitment',
                  'status': 'requested',
                  'created': '2026-11-11T10:00:00Z',
                },
              ],
        'assessments': empty
            ? []
            : [
                {
                  'id': 'note',
                  'skill': 'Footwork',
                  'rating': 4,
                  'note': 'A confident split step. Recover to centre after each shot.',
                  'coach': 'Coach Maya',
                  'batch': batch['name'],
                  'created': '2026-11-11T10:00:00Z',
                },
              ],
      },
    };
    ready = true;
  }
  static Json get batch => {
    'id': 'foundation',
    'name': 'First rally club',
    'venue_id': 'b1',
    'venue': 'Net Z Rajajinagar',
    'area': 'Rajajinagar',
    'coach_id': 'coach',
    'coach': 'Coach Maya',
    'level': 'Beginner',
    'capacity': 8,
    'enrolled': 3,
    'focus': 'Grip, ready position, footwork and a confident first rally.',
    'plan': 'Monthly programme',
  };
  static Json get member => {
    'id': 'member',
    'batch_id': 'foundation',
    'name': 'Demo Player',
    'batch': batch['name'],
    'user_id': 'student',
    'status': 'active',
    'venue_id': 'b1',
    'coach_id': 'coach',
  };
  static Json get session => {
    'id': 'class',
    'batch_id': 'foundation',
    'batch': batch['name'],
    'venue_id': 'b1',
    'venue': batch['venue'],
    'coach_id': 'coach',
    'coach': 'Coach Maya',
    'date': tomorrow(),
    'hour': 18,
    'court': 2,
    'topic': 'Footwork & recovery',
    'status': 'scheduled',
    'version': 1,
    'attendance': 'unmarked',
    'member_id': 'member',
    'roster': [
      {'member_id': 'member', 'name': 'Demo Player', 'status': 'unmarked'},
    ],
  };
  Json get studio => {
    'batches': [batch],
    'members': [member],
    'classes': [session],
    'leave': [
      {
        'id': 'leave',
        'class_id': 'class',
        'member_id': 'member',
        'reason': 'Family commitment',
        'status': 'requested',
      },
    ],
    'assessments': [],
  };
  Completer<dynamic>? pending;
  final List<String> writes = [];
  @override
  Future<dynamic> request(
    String path, {
    String method = 'GET',
    Json? body,
    String? key,
  }) async {
    if (method != 'GET') {
      writes.add(path);
      return {'ok': true};
    }
    if(path=='/academy/teaching/documents') return {'documents':[{'id':'issued','student':'Demo Player','title':'Payment receipt','batch':'Rally club','venue':'Rajajinagar','venue_id':'b1'}]};
    if (path == '/academy/documents/issued' || path == '/academy/teaching/documents/issued') {
      return {'filename':'Net-Z-identity-issued.pdf','base64':base64Encode(utf8.encode('%PDF-demo'))};
    }
    if (path == '/academy/teaching') {
      return pending == null ? studio : pending!.future;
    }
    return {};
  }

  @override
  Future<void> refresh() async {
    notifyListeners();
  }

  void revoke() {
    user = null;
    account = {};
    notifyListeners();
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
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: RepaintBoundary(
          key: const ValueKey('academy-review'),
          child: screen,
        ),
      ),
    );
  }

  testWidgets('academy screens reflow and render with actual PNG artwork', (
    tester,
  ) async {
    final learner = AcademyFixture(),
        coach = AcademyFixture(coach: true),
        empty = AcademyFixture(empty: true);
    addTearDown(learner.dispose);
    addTearDown(coach.dispose);
    addTearDown(empty.dispose);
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
    final screens = <String, Widget>{
      'academy-home': AppPage(
        title: 'Academy',
        child: AcademyView(api: learner),
      ),
      'academy-coaches': AppPage(
        title: 'Coaches',
        child: AcademyView(api: empty, initial: 'Coaches'),
      ),
      'academy-discovery': AppPage(
        title: 'Academy',
        child: AcademyView(api: empty),
      ),
      'academy-training': AppPage(
        title: 'My training',
        child: AcademyView(api: learner, initial: 'My training'),
      ),
      'academy-batch': AcademyBatchPage(api: learner, batchId: 'foundation'),
      'academy-timetable': AcademySchedulePage(api: learner),
      'academy-progress': AcademyProgressPage(api: learner),
      'academy-progress-empty': AcademyProgressPage(api: empty),
      'academy-reports': AcademyReportsPage(api: learner),
      'academy-reports-empty': AcademyReportsPage(api: empty),
      'academy-attendance-history': AcademySchedulePage(
        api: learner,
        initial: 'History',
      ),
      'academy-leave-history': AcademyStudentLeavePage(api: learner),
      'academy-leave': AcademyLeavePage(
        api: learner,
        session: AcademyFixture.session,
      ),
      'academy-studio': AcademyCoachPage(api: coach),
      'academy-attendance': AcademyAttendancePage(
        api: coach,
        session: AcademyFixture.session,
        leave: [],
      ),
      'academy-assessment': AcademyAssessmentPage(
        api: coach,
        member: AcademyFixture.member,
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
              find.byKey(const ValueKey('academy-review')),
            );
            await tester.runAsync(() async {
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
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -1100),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'scrolled ${entry.key} $width $scale',
          );
          await tester.pumpWidget(const SizedBox());
        }
      }
    }
  });
  testWidgets(
    'pending coach data cannot return after sign-out and attendance hides on revocation',
    (tester) async {
      final api = AcademyFixture(coach: true);
      addTearDown(api.dispose);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      api.pending = Completer<dynamic>();
      await mount(tester, AcademyCoachPage(api: api));
      await tester.pump(const Duration(seconds: 1));
      api.revoke();
      api.pending!.complete(api.studio);
      await tester.pumpAndSettle();
      expect(find.text('Footwork & recovery'), findsNothing);
      final second = AcademyFixture(coach: true);
      addTearDown(second.dispose);
      await mount(
        tester,
        AcademyAttendancePage(
          api: second,
          session: AcademyFixture.session,
          leave: [],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Demo Player'), findsOneWidget);
      second.revoke();
      await tester.pumpAndSettle();
      expect(find.text('Demo Player'), findsNothing);
      expect(find.text('Access changed'), findsOneWidget);
    },
  );
  testWidgets(
    'only active students skip discovery and enrollment updates without reopening',
    (tester) async {
      final api = AcademyFixture(empty: true);
      addTearDown(api.dispose);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await mount(
        tester,
        AppPage(
          title: 'Academy',
          child: AcademyView(api: api),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Explore'), findsOneWidget);
      for (final status in ['requested', 'declined', 'withdrawn', 'active']) {
        api.account['academy']['memberships'] = [
          {...AcademyFixture.member, 'status': status},
        ];
        await api.refresh();
        await tester.pumpAndSettle();
        expect(
          find.text('Explore'),
          status == 'active' ? findsNothing : findsOneWidget,
        );
        expect(
          find.byType(AcademyStudentHome),
          status == 'active' ? findsOneWidget : findsNothing,
        );
      }
      expect(find.text('Explore academies'), findsNothing);
      expect(find.text('Coach reports · 0'), findsOneWidget);
      api.revoke();
      await tester.pumpAndSettle();
      expect(find.byType(AcademyStudentHome), findsNothing);
      expect(find.text('Explore'), findsOneWidget);
    },
  );

  testWidgets(
    'student shortcuts open reports attendance and leave with saved records',
    (tester) async {
      final api = AcademyFixture();
      addTearDown(api.dispose);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await mount(
        tester,
        AppPage(
          title: 'Academy',
          child: AcademyView(api: api),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Coach reports · 1'));
      await tester.pumpAndSettle();
      expect(
        find.text('A confident split step. Recover to centre after each shot.'),
        findsOneWidget,
      );
      expect(find.text('Coach Maya'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      for (final item in [
        ('Attendance', 'Present · 1'),
        ('Leave requests', 'Family commitment'),
        ('My documents', 'No documents issued yet'),
      ]) {
        await tester.ensureVisible(find.text(item.$1));
        await tester.tap(find.text(item.$1));
        await tester.pumpAndSettle();
        expect(find.text(item.$2), findsOneWidget);
        if (item.$1 == 'Attendance') {
          expect(
            tester
                .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'History'))
                .selected,
            isTrue,
          );
        }
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
    },
  );

  testWidgets(
    'reports include older coach notes and clear on logout; leave history stays private',
    (tester) async {
      final api = AcademyFixture();
      addTearDown(api.dispose);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      api.account['feedback'] = [
        {
          'id': 'older',
          'text': 'Earlier personal advice',
          'created': '2026-10-10T10:00:00Z',
        },
      ];
      expect(academyReports(api).map((n) => n['id']).toList(), [
        'note',
        'older',
      ]);
      await mount(tester, AcademyReportsPage(api: api));
      await tester.pumpAndSettle();
      expect(find.text('Your reports · 2'), findsOneWidget);
      api.revoke();
      await tester.pumpAndSettle();
      expect(
        find.text('A confident split step. Recover to centre after each shot.'),
        findsNothing,
      );
      expect(find.text('Earlier personal advice'), findsNothing);
      expect(find.text('Your reports are personal.'), findsOneWidget);
      final other = AcademyFixture();
      addTearDown(other.dispose);
      await mount(tester, AcademyStudentLeavePage(api: other));
      await tester.pumpAndSettle();
      expect(find.text('Family commitment'), findsOneWidget);
      other.revoke();
      await tester.pumpAndSettle();
      expect(find.text('Family commitment'), findsNothing);
      expect(find.text('Your requests are personal.'), findsOneWidget);
    },
  );

  testWidgets('head coach can find a student receipt and loses access on logout', (tester) async {
    final api=AcademyFixture(coach:true);
    api.user!['grants']=[...api.grants,{'role':'head_coach','scope':'b1'}];
    final picker=_DocumentPicker();
    FilePicker.platform=picker;
    addTearDown(api.dispose);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await mount(tester,CoachDocumentsPage(api:api),width:360,scale:1.3);
    await tester.pumpAndSettle();
    expect(find.text('Payment receipt'),findsOneWidget);
    await tester.enterText(find.byType(TextField),'another learner');
    await tester.pumpAndSettle();
    expect(find.text('No matching documents'),findsOneWidget);
    await tester.enterText(find.byType(TextField),'Demo Player');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Payment receipt'));
    await tester.pumpAndSettle();
    expect(utf8.decode(picker.savedBytes!),'%PDF-demo');
    api.revoke();
    await tester.pumpAndSettle();
    expect(find.text('Payment receipt'),findsNothing);
    expect(find.text('Access changed'),findsOneWidget);
  });

  testWidgets('student can save their issued PDF and it clears on sign out', (tester) async {
    final api = AcademyFixture();
    final picker = _DocumentPicker();
    FilePicker.platform = picker;
    addTearDown(api.dispose);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    api.account['academy']['documents'] = [{'id':'issued','kind':'identity','title':'Student ID card','created':'2026-11-14T12:00:00Z'}];
    await mount(tester, ProfilePage(api: api), width:360,scale:1.3);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Student ID card'));
    await tester.tap(find.text('Student ID card'));
    await tester.pumpAndSettle();
    expect(picker.savedName, 'Net-Z-identity-issued.pdf');
    expect(utf8.decode(picker.savedBytes!), '%PDF-demo');
    api.revoke();
    await tester.pumpAndSettle();
    expect(find.text('Student ID card'),findsNothing);
  });

  testWidgets('unmarked or future attendance cannot be submitted', (
    tester,
  ) async {
    final api = AcademyFixture(coach: true);
    addTearDown(api.dispose);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await mount(
      tester,
      AcademyAttendancePage(
        api: api,
        session: AcademyFixture.session,
        leave: [],
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ActionButton>(
            find.widgetWithText(ActionButton, 'Finalise attendance'),
          )
          .onTap,
      isNull,
    );
    expect(api.writes, isEmpty);
  });
}

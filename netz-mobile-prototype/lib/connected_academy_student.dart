part of 'connected.dart';

List<Json> academyReports(NetzApi api) {
  if (api.user == null) return [];
  final reports = [
    ...academyList(api, 'assessments', personal: true),
    for (final note in api.list(api.account, 'feedback'))
      {
        ...note,
        'skill': 'Earlier coach note',
        'note': note['text'],
        'coach': 'Academy coach',
        'batch': 'Academy application record',
      },
  ];
  reports.sort((a, b) => '${b['created']}'.compareTo('${a['created']}'));
  return reports;
}

class AcademyStudentHome extends StatelessWidget {
  const AcademyStudentHome({super.key, required this.api});
  final NetzApi api;

  @override
  Widget build(BuildContext context) {
    final reports = academyReports(api);
    final classes = academyList(api, 'classes', personal: true);
    final upcoming =
        classes
            .where(
              (c) =>
                  c['status'] == 'scheduled' &&
                  classStart(c).isAfter(DateTime.now()),
            )
            .toList()
          ..sort((a, b) => classStart(a).compareTo(classStart(b)));
    final members = academyList(api, 'memberships', personal: true);
    final leaves = academyList(api, 'leave', personal: true);
    final pending = leaves.where((l) => l['status'] == 'requested').length;
    final allowance = academyAccount(api)['switch_allowance'];
    return PageBody(
      children: [
        const ClubHeading(
          eyebrow: 'Student workspace',
          title: 'My Academy',
          icon: Icons.school_rounded,
        ),
        AcademyHero(
          title: '${api.user?['name'] ?? 'Student'} · Training',
          copy: 'Your batch schedule, attendance record, and coach notes.',
          label: 'Active batch',
        ),
        Z.gap,
        Panel(
          color: const Color(0xfffdf8ec),
          onTap: () => push(context, AcademyReportsPage(api: api)),
          child: Row(
            children: [
              const AcademyArt('progress', size: 56),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Coach reports · ${reports.length}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      reports.isEmpty
                          ? 'Your coach’s feedback will appear here.'
                          : '${reports.first['coach']} · ${reports.first['skill']}\nTap to read your feedback',
                      style: const TextStyle(fontSize: 12, color: Z.muted),
                    ),
                  ],
                ),
              ),
              const NetzIcon(Icons.chevron_right_rounded, size: 22),
            ],
          ),
        ),
        const SectionTitle('Your training toolkit'),
        Panel(
          color: Colors.white,
          onTap: () => push(context, AcademyRankingsPage(api: api)),
          child: Row(
            children: [
              const AcademyArt('progress', size: 54),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Academy rankings',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      () {
                        final uid = api.user?['id'];
                        final myRank = academyList(api, 'rankings', personal: true)
                            .where((r) => r['user_id'] == uid);
                        return myRank.isEmpty
                            ? 'Branch standings · weekly batch scores'
                            : 'Rank #${myRank.first['rank']} · ${myRank.first['wins']}W–${myRank.first['losses']}L';
                      }(),
                      style: const TextStyle(fontSize: 11, color: Z.muted),
                    ),
                  ],
                ),
              ),
              const NetzIcon(Icons.chevron_right_rounded, size: 22),
            ],
          ),
        ),
        Z.gap,
        Panel(
          color: Colors.white,
          onTap: () => push(context, StudentMatchesPage(api: api)),
          child: Row(
            children: [
              const AcademyArt('batches', size: 54),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Matches & rankings',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Text(
                      'Tournament results · test & trial scores',
                      style: TextStyle(fontSize: 11, color: Z.muted),
                    ),
                  ],
                ),
              ),
              const NetzIcon(Icons.chevron_right_rounded, size: 22),
            ],
          ),
        ),
        Z.gap,
        LayoutBuilder(
          builder: (context, box) {
            final actions = <(String, String, IconData, Color, Widget)>[
              (
                'Timetable',
                '${upcoming.length} upcoming classes',
                Icons.calendar_month_rounded,
                const Color(0xffe5efff),
                AcademySchedulePage(api: api),
              ),
              (
                'Attendance',
                'Your class record',
                Icons.fact_check_outlined,
                const Color(0xffe2f7ee),
                AcademySchedulePage(api: api, initial: 'History'),
              ),
              (
                'My progress',
                'Skill assessments',
                Icons.insights_rounded,
                const Color(0xfffff3d7),
                AcademyProgressPage(api: api),
              ),
              (
                'Switch a class',
                'Choose another time',
                Icons.swap_horiz_rounded,
                const Color(0xffede7ff),
                AcademySchedulePage(api: api),
              ),
              (
                'Leave requests',
                '$pending awaiting review',
                Icons.event_busy_rounded,
                const Color(0xffffeae0),
                AcademyStudentLeavePage(api: api),
              ),
              (
                'My documents',
                'Receipts, ID & certificates',
                Icons.folder_open_rounded,
                const Color(0xffe2efff),
                AcademyDocumentsPage(api: api),
              ),
              (
                'Updates',
                'Academy & account news',
                Icons.notifications_none_rounded,
                const Color(0xffe4f5fa),
                ActivityPage(api: api, initial: 'Notifications'),
              ),
            ];
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final action in actions)
                  SizedBox(
                    width: (box.maxWidth - 10) / 2,
                    child: Panel(
                      padding: 12,
                      color: Colors.white,
                      onTap: () => push(context, action.$5),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FeatureIcon(action.$3, size: 36, color: Z.blue),
                          Z.small,
                          Text(
                            action.$1,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            action.$2,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Z.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SectionTitle('Next on court'),
        if (upcoming.isEmpty)
          const EmptyCard(
            title: 'Your next class is on its way.',
            copy: 'Your academy will publish your next session here.',
          )
        else
          AcademyClassCard(api: api, session: upcoming.first, personal: true),
        if (allowance != null) ...[
          AcademySwitchAllowance(value: Json.from(allowance)),
          Z.gap,
        ],
        if (academyList(api, 'fees', personal: true).isNotEmpty) ...[
          const SectionTitle('Monthly fee status'),
          for (final fee in academyList(api, 'fees', personal: true))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Panel(
                color: Colors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${fee['plan_name']} · ${fee['batch']}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Tag(
                          fee['paid'] == true ? 'Paid' : 'Unpaid',
                          color: fee['paid'] == true ? Z.green : Z.blue,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      fee['paid'] == true
                          ? '${rupees(fee['paid_total'] ?? fee['amount'])} paid · ${fee['frequency'] ?? 'Monthly'}'
                          : '${rupees(fee['balance'] ?? fee['amount'])} unpaid out of ${rupees(fee['amount'])} (${rupees(fee['paid_total'] ?? 0)} paid)',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Z.muted,
                        fontFeatures: [ui.FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
        if (academyList(api, 'announcements', personal: true).isNotEmpty) ...[
          const SectionTitle('Academy announcements & reminders'),
          for (final item in academyList(
            api,
            'announcements',
            personal: true,
          ).take(3))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Panel(
                color: Colors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Tag(item['kind'], color: Z.blue),
                        Tag(item['batch']),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item['title'],
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item['message'],
                      style: const TextStyle(fontSize: 13, height: 1.45),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${item['sender']} · ${item['created'].toString().split('T').first}',
                      style: const TextStyle(fontSize: 11, color: Z.muted),
                    ),
                  ],
                ),
              ),
            ),
        ],
        const SectionTitle('My batch & coach'),
        for (final member in members.where((m) => m['status'] == 'active'))
          Builder(
            builder: (context) {
              final matches = academyList(
                api,
                'batches',
              ).where((b) => b['id'] == member['batch_id']);
              final batch = matches.isEmpty ? null : matches.first;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Panel(
                  onTap: batch == null
                      ? null
                      : () => push(
                          context,
                          AcademyBatchPage(
                            api: api,
                            batchId: member['batch_id'],
                          ),
                        ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Tag('Active student', color: Z.green),
                      Z.small,
                      Text(
                        member['batch'],
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (batch != null) ...[
                        Z.small,
                        Text(
                          '${batch['coach']}\n${batch['venue']} · ${batch['level']}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Z.muted,
                            height: 1.5,
                          ),
                        ),
                        Z.small,
                        const Text(
                          'View programme & coach',
                          style: TextStyle(fontSize: 12, color: Z.blue),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        if (api.has('coach')) ...[
          ActionButton(
            'Open coach studio',
            icon: Icons.sports_rounded,
            onTap: () => push(context, AcademyCoachPage(api: api)),
          ),
          Z.gap,
        ],
        InfoRow(
          'Academy history',
          'Applications, earlier attendance & notes',
          icon: Icons.history_rounded,
          onTap: () =>
              push(context, ActivityPage(api: api, initial: 'Academy')),
        ),
        Z.gap,
        InfoRow(
          'Need a hand?',
          'Contact the support team',
          icon: Icons.help_outline_rounded,
          onTap: () => push(context, SupportPage(api: api)),
        ),
        const PreviewLabel(),
      ],
    );
  }
}

class AcademyReportCard extends StatelessWidget {
  const AcademyReportCard({super.key, required this.report});
  final Json report;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              Tag(report['skill']),
              if (report['rating'] != null)
                Tag('${report['rating']} / 5', color: Z.green),
            ],
          ),
          Z.gap,
          Text(
            report['note'],
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
          if ((report['photos'] as List?)?.isNotEmpty == true)
            AcademyPhotoStrip(
              photos: List<String>.from(report['photos'] as List),
            ),
          Z.gap,
          Text(
            report['coach'],
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
          Text(
            '${report['batch']}\n${report['created'].toString().split('T').first}',
            style: const TextStyle(fontSize: 11, height: 1.5, color: Z.muted),
          ),
        ],
      ),
    ),
  );
}

class AcademyReportsPage extends StatelessWidget {
  const AcademyReportsPage({super.key, required this.api});
  final NetzApi api;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: api,
    builder: (context, _) {
      final reports = academyReports(api);
      return AppPage(
        title: 'Coach reports',
        child: PageBody(
          children: [
            const AcademyHero(
              title: 'Feedback that\nmoves you forward.',
              copy: 'Your coach’s observations, skill ratings and practice advice.',
              art: 'progress',
              label: 'PRIVATE TO YOUR TRAINING',
            ),
            Z.gap,
            if (api.user == null)
              EmptyCard(
                title: 'Your reports are personal.',
                copy: 'Sign in to read your coach’s feedback.',
                action: 'Sign in',
                onTap: () => push(context, AuthPage(api: api)),
              )
            else ...[
              SectionTitle('Your reports · ${reports.length}'),
              if (reports.isEmpty)
                const EmptyCard(
                  title: 'No coach reports yet.',
                  copy: 'When your coach saves a report, it will appear here. No assessment has been recorded.',
                ),
              for (final report in reports) AcademyReportCard(report: report),
              const Text(
                'Latest first · Ratings are your coach’s training assessments, not official rankings.',
                style: TextStyle(fontSize: 11, color: Z.muted),
              ),
            ],
          ],
        ),
      );
    },
  );
}

class AcademyAttendanceSummary extends StatelessWidget {
  const AcademyAttendanceSummary({super.key, required this.classes});
  final List<Json> classes;
  @override
  Widget build(BuildContext context) {
    final completed = classes.where((c) => c['status'] == 'completed');
    return Panel(
      color: const Color(0xffe2f7ee),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Attendance at a glance',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Z.small,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in [
                ('present', 'Present'),
                ('late', 'Late'),
                ('absent', 'Absent'),
                ('approved_leave', 'Approved leave'),
                ('unmarked', 'Unmarked'),
              ])
                Tag(
                  '${entry.$2} · ${completed.where((c) => c['attendance'] == entry.$1).length}',
                ),
            ],
          ),
          Z.small,
          const Text(
            'Completed classes only. Late counts as attended; unmarked is not an absence.',
            style: TextStyle(fontSize: 11, color: Z.muted),
          ),
        ],
      ),
    );
  }
}

class AcademyStudentLeavePage extends StatelessWidget {
  const AcademyStudentLeavePage({super.key, required this.api});
  final NetzApi api;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: api,
    builder: (context, _) {
      final leaves =
          api.user == null
                ? <Json>[]
                : academyList(api, 'leave', personal: true)
            ..sort((a, b) => '${b['created']}'.compareTo('${a['created']}'));
      final classes = academyList(api, 'classes', personal: true);
      return AppPage(
        title: 'Leave requests',
        child: PageBody(
          children: [
            const AcademyHero(
              title: 'Plans change.\nStay connected.',
              copy: 'Request leave for an upcoming class and follow your coach’s decision.',
              art: 'batches',
            ),
            Z.gap,
            if (api.user == null)
              EmptyCard(
                title: 'Your requests are personal.',
                copy: 'Sign in to manage your class leave.',
                action: 'Sign in',
                onTap: () => push(context, AuthPage(api: api)),
              )
            else ...[
              ActionButton(
                'Choose a class for leave',
                icon: Icons.calendar_month_rounded,
                onTap: () => push(context, AcademySchedulePage(api: api)),
              ),
              const SectionTitle('Request history'),
              if (leaves.isEmpty)
                const EmptyCard(
                  title: 'No leave requests yet.',
                  copy: 'Open an upcoming class and tap Request leave. You can also switch one class to an available time.',
                ),
              for (final leave in leaves)
                Builder(
                  builder: (context) {
                    final matches = classes.where(
                      (c) => c['id'] == leave['class_id'],
                    );
                    final session = matches.isEmpty ? null : matches.first;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Panel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Tag('Leave ${leave['status']}'),
                            Z.small,
                            if (session != null) ...[
                              Text(
                                session['batch'],
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                '${session['date']} · ${timeLabel(session['hour'])} IST',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Z.muted,
                                ),
                              ),
                              Z.small,
                            ],
                            Text(
                              leave['reason'],
                              style: const TextStyle(fontSize: 13),
                            ),
                            if (leave['status'] == 'superseded') ...[
                              Z.small,
                              const Text(
                                'This request was replaced when you switched the class.',
                                style: TextStyle(fontSize: 11, color: Z.muted),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          ],
        ),
      );
    },
  );
}

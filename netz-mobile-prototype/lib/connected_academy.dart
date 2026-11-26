part of 'connected.dart';

Json academyCatalog(NetzApi api) =>
    Json.from(api.catalog['academy'] as Map? ?? {});
Json academyAccount(NetzApi api) =>
    Json.from(api.account['academy'] as Map? ?? {});
List<Json> academyList(NetzApi api, String key, {bool personal = false}) =>
    api.list(personal ? academyAccount(api) : academyCatalog(api), key);
DateTime classStart(Json c) => DateTime.parse(
  '${c['date']}T${c['hour'].toString().padLeft(2, '0')}:00:00+05:30',
);

class AcademyArt extends StatelessWidget {
  const AcademyArt(this.name, {super.key, this.size = 80});
  final String name;
  final double size;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Image.asset(
      'assets/academy-$name-3d.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
    ),
  );
}

class AcademyHero extends StatelessWidget {
  const AcademyHero({
    super.key,
    required this.title,
    required this.copy,
    this.art = 'coach',
    this.label = 'Net Z Academy',
  });
  final String title, copy, art, label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(MobileSize.gutter),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(MobileSize.cardRadius),
      border: Border.all(color: Z.line),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(width: 16, height: 2, color: Z.blue),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Z.blue,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 24,
                  height: 1.12,
                  letterSpacing: -.4,
                  fontWeight: FontWeight.w600,
                  color: Z.ink,
                ),
              ),
              Z.small,
              Text(
                copy,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.45,
                  color: Z.muted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: NetzMotion.reduced(context) ? 1 : .85, end: 1),
          duration: NetzMotion.duration(context, 650),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) =>
              Transform.scale(scale: value, child: child),
          child: AcademyArt(
            art,
            size: MediaQuery.sizeOf(context).width < 370 ? 100 : 126,
          ),
        ),
      ],
    ),
  );
}

class AcademyView extends StatefulWidget {
  const AcademyView({super.key, required this.api, this.initial = 'Explore'});
  final NetzApi api;
  final String initial;
  @override
  State<AcademyView> createState() => _AcademyViewState();
}

class _AcademyViewState extends State<AcademyView> {
  late String tab = widget.initial;
  String level = 'All levels';
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.api,
    builder: (context, _) {
      final api = widget.api;
      final enrolled =
          api.user != null &&
          academyList(
            api,
            'memberships',
            personal: true,
          ).any((m) => m['status'] == 'active');
      if (enrolled) return AcademyStudentHome(api: api);
      final batches = academyList(
        api,
        'batches',
      ).where((b) => level == 'All levels' || b['level'] == level).toList();
      return PageBody(
        children: [
          const ClubHeading(
            eyebrow: 'Academy',
            title: 'Coaching and\ntraining batches',
            icon: Icons.sports_rounded,
          ),
          const AcademyHero(
            title: 'Structured\nbadminton training',
            copy: 'Meet branch coaches, join batches, and track attendance.',
          ),
          Z.gap,
          LayoutBuilder(
            builder: (context, box) => Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final entry in [
                  ('Batches', 'batches', Colors.white),
                  ('Coaches', 'coach', Colors.white),
                  ('Progress', 'progress', Colors.white),
                ])
                  SizedBox(
                    width: (box.maxWidth - 20) / 3,
                    child: Panel(
                      color: entry.$3,
                      padding: 8,
                      onTap: () {
                        if (entry.$1 == 'Progress') {
                          push(context, AcademyProgressPage(api: api));
                        } else {
                          setState(
                            () => tab = entry.$1 == 'Batches'
                                ? 'Explore'
                                : 'Coaches',
                          );
                        }
                      },
                      child: Column(
                        children: [
                          AcademyArt(entry.$2, size: 62),
                          const SizedBox(height: 4),
                          Text(
                            entry.$1,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (api.has('coach')) ...[
            Z.gap,
            ActionButton(
              'Open coach studio',
              icon: Icons.sports_rounded,
              onTap: () => push(context, AcademyCoachPage(api: api)),
            ),
          ],
          Z.gap,
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final label in ['Explore', 'My training', 'Coaches'])
                ChoiceChip(
                  label: Text(label),
                  selected: tab == label,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => tab = label),
                ),
            ],
          ),
          if (tab == 'Explore') ...[
            const SectionTitle('Find your training rhythm'),
            DropdownButtonFormField<String>(
              initialValue: level,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Playing level'),
              items: [
                'All levels',
                'Beginner',
                'Intermediate',
                'Advanced',
              ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (s) => setState(() => level = s!),
            ),
            Z.gap,
            for (final batch in batches)
              AcademyBatchCard(api: api, batch: batch),
            if (batches.isEmpty)
              const EmptyCard(
                title: 'No batches match this level',
                copy: 'Try another level or send a branch enquiry below.',
              ),
            const SectionTitle('Explore academies'),
            for (final v in api.venues)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InfoRow(
                  v['name'],
                  v['area'],
                  icon: Icons.school_outlined,
                  onTap: () => push(context, AdmissionPage(api: api, venue: v)),
                ),
              ),
            const Text(
              'Local demo programmes · monthly and session-package options. Fees and paid enrolment terms are not published yet.',
              style: TextStyle(fontSize: 11, color: Z.muted),
            ),
          ],
          if (tab == 'My training') ...[
            const SectionTitle('Your training, together'),
            if (api.user == null)
              EmptyCard(
                title: 'Sign in for your training',
                copy: 'Sign in to see your batches, timetable, and coach feedback.',
                action: 'Sign in',
                onTap: () => push(context, AuthPage(api: api)),
              )
            else ...[
              ActionButton(
                'Timetable & attendance',
                icon: Icons.calendar_month_rounded,
                onTap: () => push(context, AcademySchedulePage(api: api)),
              ),
              Z.gap,
              ActionButton(
                'Academy rankings',
                secondary: true,
                icon: Icons.emoji_events_outlined,
                onTap: () => push(context, AcademyRankingsPage(api: api)),
              ),
              Z.gap,
              ActionButton(
                'My progress',
                secondary: true,
                icon: Icons.insights_rounded,
                onTap: () => push(context, AcademyProgressPage(api: api)),
              ),
              Z.gap,
              ActionButton(
                'Coach reports',
                secondary: true,
                icon: Icons.assignment_outlined,
                onTap: () => push(context, AcademyReportsPage(api: api)),
              ),
              if (academyAccount(api)['switch_allowance'] != null) ...[
                Z.gap,
                AcademySwitchAllowance(
                  value: Json.from(academyAccount(api)['switch_allowance']),
                ),
              ],
              const SectionTitle('My batches'),
              for (final m in academyList(api, 'memberships', personal: true))
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Panel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Tag(
                          m['status'] == 'active'
                              ? 'Demo seat approved'
                              : m['status'],
                        ),
                        Z.small,
                        Text(
                          m['batch'],
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Z.small,
                        const Text(
                          'Your academy manages class dates and seat approval.',
                          style: TextStyle(fontSize: 12, color: Z.muted),
                        ),
                      ],
                    ),
                  ),
                ),
              if (academyList(api, 'memberships', personal: true).isEmpty)
                const EmptyCard(
                  title: 'Find your training circle.',
                  copy: 'Explore batches and request a place. Your academy will review your request.',
                ),
              Z.gap,
              InfoRow(
                'Enquiries & earlier notes',
                'View your academy application history',
                icon: Icons.history_rounded,
                onTap: () =>
                    push(context, ActivityPage(api: api, initial: 'Academy')),
              ),
            ],
          ],
          if (tab == 'Coaches') ...[
            const SectionTitle('Guidance for your next level'),
            for (final coach in academyList(api, 'coaches'))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const AcademyArt('coach', size: 76),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Tag('Badminton coach'),
                                Z.small,
                                Text(
                                  coach['name'],
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const Text(
                                  'Illustrated avatar · local demo',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Z.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Z.gap,
                      for (final batch in academyList(api, 'batches').where(
                        (b) =>
                            b['coach_id'] == coach['id'] &&
                            (coach['venue_id'] == '*' ||
                                b['venue_id'] == coach['venue_id']),
                      ))
                        InfoRow(
                          batch['name'],
                          '${batch['level']} · ${batch['venue']}',
                          icon: Icons.sports_tennis_rounded,
                          onTap: () => push(
                            context,
                            AcademyBatchPage(api: api, batchId: batch['id']),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            if (academyList(api, 'coaches').isEmpty)
              const EmptyCard(
                title: 'Meet your coach soon.',
                copy: 'Published coach assignments will appear here.',
              ),
          ],
          const PreviewLabel(),
        ],
      );
    },
  );
}

class AcademyBatchCard extends StatelessWidget {
  const AcademyBatchCard({super.key, required this.api, required this.batch});
  final NetzApi api;
  final Json batch;
  @override
  Widget build(BuildContext context) {
    final colour = batch['level'] == 'Beginner'
        ? const Color(0xffe2f7ee)
        : batch['level'] == 'Advanced'
        ? const Color(0xffffeddd)
        : const Color(0xffeee8ff);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: colour,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const AcademyArt('batches', size: 72),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        batch['level'].toString(),
                        style: const TextStyle(
                          fontSize: 11,
                          color: Z.blue,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        batch['name'],
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${batch['venue']}\n${batch['coach']}',
                        style: const TextStyle(fontSize: 11, color: Z.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Z.gap,
            Text(
              batch['focus'],
              style: const TextStyle(fontSize: 12, color: Z.muted),
            ),
            Z.gap,
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                Tag(batch['plan']),
                Tag(
                  '${batch['capacity'] - batch['enrolled']} seats available',
                  color: Z.green,
                ),
              ],
            ),
            Z.gap,
            ActionButton(
              'Explore batch',
              onTap: () => push(
                context,
                AcademyBatchPage(api: api, batchId: batch['id']),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AcademyBatchPage extends StatefulWidget {
  const AcademyBatchPage({super.key, required this.api, required this.batchId});
  final NetzApi api;
  final String batchId;
  @override
  State<AcademyBatchPage> createState() => _AcademyBatchPageState();
}

class _AcademyBatchPageState extends State<AcademyBatchPage>
    with SafeOperation<AcademyBatchPage> {
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.api,
    builder: (context, _) {
      final matches = academyList(
        widget.api,
        'batches',
      ).where((b) => b['id'] == widget.batchId);
      if (matches.isEmpty) {
        return const AppPage(
          title: 'Batch',
          child: EmptyCard(
            title: 'Batch unavailable',
            copy: 'Return to the academy and refresh.',
          ),
        );
      }
      final b = matches.first;
      final own = academyList(
        widget.api,
        'memberships',
        personal: true,
      ).where((m) => m['batch_id'] == b['id']);
      final status = own.isEmpty ? null : own.first['status'];
      final classes = academyList(
        widget.api,
        'classes',
      ).where((c) => c['batch_id'] == b['id']).toList();
      return AppPage(
        title: 'Your next chapter',
        child: PageBody(
          children: [
            AcademyHero(
              title: b['name'],
              copy: '${b['level']} · ${b['plan']}',
              art: 'batches',
              label: 'TRAIN TOGETHER',
            ),
            Z.gap,
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    b['focus'],
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Z.gap,
                  InfoRow(
                    b['coach'],
                    'Assigned badminton coach',
                    icon: Icons.sports_rounded,
                  ),
                  Z.small,
                  InfoRow(
                    b['venue'],
                    '${b['enrolled']}/${b['capacity']} demo seats assigned',
                    icon: Icons.location_on_outlined,
                  ),
                ],
              ),
            ),
            const SectionTitle('Upcoming sessions'),
            for (final c in classes)
              AcademyClassCard(api: widget.api, session: c),
            if (classes.isEmpty)
              const EmptyCard(
                title: 'A good routine starts with a plan.',
                copy: 'Class dates have not been scheduled yet. Your academy will publish the timetable here.',
              ),
            const SectionTitle('A clear next step'),
            const Text(
              'Request a demo place for academy review. Approval reserves a demo batch seat, not a paid training entitlement. No fee is collected. Monthly fees, package credits and break terms require published plans.',
              style: TextStyle(fontSize: 12, color: Z.muted),
            ),
            Z.gap,
            ActionButton(
              busy
                  ? 'Sending…'
                  : status == null
                  ? 'Request a place'
                  : status == 'active'
                  ? 'Demo seat approved'
                  : 'Request $status',
              onTap: busy || status != null
                  ? null
                  : () => perform(() async {
                      if (!await signedIn(context, widget.api)) return;
                      await widget.api.request(
                        '/academy/batches/${b['id']}/request',
                        method: 'POST',
                        body: {},
                      );
                      await widget.api.refresh();
                      if (context.mounted) {
                        message(
                          context,
                          'Request sent. Your academy will review your place.',
                        );
                      }
                    }),
            ),
            operationError(),
          ],
        ),
      );
    },
  );
}

class AcademyClassCard extends StatelessWidget {
  const AcademyClassCard({
    super.key,
    required this.api,
    required this.session,
    this.personal = false,
  });
  final NetzApi api;
  final Json session;
  final bool personal;
  @override
  Widget build(BuildContext context) {
    final c = session;
    final leaves = academyList(
      api,
      'leave',
      personal: true,
    ).where((l) => l['class_id'] == c['id']);
    final canLeave =
        personal &&
        c['status'] == 'scheduled' &&
        classStart(c).isAfter(DateTime.now()) &&
        leaves.isEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EventDate(c['date']),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c['topic'],
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Z.small,
                      Text(
                        '${c['batch']}\n${timeLabel(c['hour'])} IST · 60 min\n${c['venue']} · Court ${c['court']}',
                        style: const TextStyle(fontSize: 11, color: Z.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Z.gap,
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                Tag(c['status']),
                if (personal)
                  Tag(
                    c['attendance'].toString().replaceAll('_', ' '),
                    color: Z.green,
                  ),
                if (leaves.isNotEmpty) Tag('Leave ${leaves.first['status']}'),
              ],
            ),
            if (personal &&
                c['status'] == 'scheduled' &&
                c['attendance'] == 'unmarked' &&
                classStart(c).isAfter(DateTime.now()))
              TextButton.icon(
                onPressed: () => push(
                  context,
                  AcademyClassSwitchPage(api: api, classId: c['id']),
                ),
                icon: const NetzIcon(Icons.swap_horiz_rounded, size: 20),
                label: const Text('Switch this class'),
              ),
            if (canLeave)
              TextButton(
                onPressed: () =>
                    push(context, AcademyLeavePage(api: api, session: c)),
                child: const Text('Request leave'),
              ),
          ],
        ),
      ),
    );
  }
}

class AcademySchedulePage extends StatefulWidget {
  const AcademySchedulePage({
    super.key,
    required this.api,
    this.initial = 'Upcoming',
  });
  final NetzApi api;
  final String initial;
  @override
  State<AcademySchedulePage> createState() => _AcademySchedulePageState();
}

class _AcademySchedulePageState extends State<AcademySchedulePage> {
  late String filter = widget.initial;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.api,
    builder: (context, _) {
      final all = academyList(widget.api, 'classes', personal: true);
      final classes = all
          .where(
            (c) => filter == 'Upcoming'
                ? c['status'] == 'scheduled' &&
                      classStart(c).isAfter(DateTime.now())
                : c['status'] != 'scheduled' ||
                      !classStart(c).isAfter(DateTime.now()),
          )
          .toList();
      return AppPage(
        title: 'My timetable',
        child: PageBody(
          children: [
            const AcademyHero(
              title: 'Make practice\na habit.',
              copy: 'Your classes, attendance and leave in one place.',
              art: 'batches',
              label: 'MY TRAINING',
            ),
            Z.gap,
            Wrap(
              spacing: 8,
              children: [
                for (final f in ['Upcoming', 'History'])
                  ChoiceChip(
                    label: Text(f),
                    selected: filter == f,
                    onSelected: (_) => setState(() => filter = f),
                  ),
              ],
            ),
            Z.gap,
            if (widget.api.user != null && filter == 'History') ...[
              AcademyAttendanceSummary(classes: all),
              Z.gap,
            ],
            if (widget.api.user == null)
              EmptyCard(
                title: 'Your timetable is personal.',
                copy: 'Sign in to view your classes.',
                action: 'Sign in',
                onTap: () => push(context, AuthPage(api: widget.api)),
              )
            else if (classes.isEmpty)
              const EmptyCard(
                title: 'Room for your next rally.',
                copy: 'Approved batch classes will appear when your academy schedules them.',
              ),
            if (academyAccount(widget.api)['switch_allowance'] != null) ...[
              AcademySwitchAllowance(
                value: Json.from(
                  academyAccount(widget.api)['switch_allowance'],
                ),
              ),
              Z.gap,
            ],
            for (final c in classes)
              AcademyClassCard(api: widget.api, session: c, personal: true),
            if (filter == 'History') ...[
              if (academyList(
                widget.api,
                'switches',
                personal: true,
              ).isNotEmpty)
                const SectionTitle('Class switch history'),
              for (final move in academyList(
                widget.api,
                'switches',
                personal: true,
              ))
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Panel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${move['from_batch']} → ${move['to_batch']}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Z.small,
                        Text(
                          '${move['from_date']} · ${timeLabel(move['from_hour'])} → ${move['to_date']} · ${timeLabel(move['to_hour'])} IST',
                          style: const TextStyle(fontSize: 12, color: Z.muted),
                        ),
                        Text(
                          'Used in ${move['month']} · regular batch unchanged',
                          style: const TextStyle(fontSize: 11, color: Z.muted),
                        ),
                      ],
                    ),
                  ),
                ),
            ],

            const Text(
              'Attendance is finalised by your assigned coach after class. Unmarked is not an absence. Leave approval does not freeze fees or training credits.',
              style: TextStyle(fontSize: 11, color: Z.muted),
            ),
          ],
        ),
      );
    },
  );
}

class AcademyLeavePage extends StatefulWidget {
  const AcademyLeavePage({super.key, required this.api, required this.session});
  final NetzApi api;
  final Json session;
  @override
  State<AcademyLeavePage> createState() => _AcademyLeavePageState();
}

class _AcademyLeavePageState extends State<AcademyLeavePage>
    with SafeOperation<AcademyLeavePage> {
  final reason = TextEditingController();
  @override
  void dispose() {
    reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Request class leave',
    child: PageBody(
      children: [
        AcademyClassCard(api: widget.api, session: widget.session),
        Z.gap,
        const Text(
          'Send a short note to your assigned coach. Avoid sharing medical documents or sensitive details here.',
          style: TextStyle(fontSize: 12, color: Z.muted),
        ),
        Z.gap,
        TextField(
          controller: reason,
          maxLength: 500,
          maxLines: 4,
          decoration: const InputDecoration(labelText: 'Reason for leave'),
        ),
        Z.gap,
        ActionButton(
          busy ? 'Sending…' : 'Send request',
          onTap: busy
              ? null
              : () => perform(() async {
                  await widget.api.request(
                    '/academy/classes/${widget.session['id']}/leave',
                    method: 'POST',
                    body: {'reason': reason.text},
                  );
                  await widget.api.refresh();
                  if (context.mounted) Navigator.pop(context);
                }),
        ),
        operationError(),
      ],
    ),
  );
}

class AcademyProgressPage extends StatelessWidget {
  const AcademyProgressPage({super.key, required this.api});
  final NetzApi api;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: api,
    builder: (context, _) {
      final classes = academyList(
        api,
        'classes',
        personal: true,
      ).where((c) => c['status'] == 'completed').toList();
      final attended = classes
          .where((c) => ['present', 'late'].contains(c['attendance']))
          .length;
      final notes = academyList(api, 'assessments', personal: true);
      return AppPage(
        title: 'My progress',
        child: PageBody(
          children: [
            const AcademyHero(
              title: 'Your effort.\nYour story.',
              copy: 'Celebrate consistency. Build on your coach’s feedback.',
              art: 'progress',
              label: 'GROW WITH EVERY RALLY',
            ),
            Z.gap,
            if (api.user == null)
              EmptyCard(
                title: 'Progress belongs to you.',
                copy: 'Sign in to see your private training record.',
                action: 'Sign in',
                onTap: () => push(context, AuthPage(api: api)),
              )
            else ...[
              Row(
                children: [
                  Expanded(
                    child: Panel(
                      color: const Color(0xffe2f7ee),
                      child: Column(
                        children: [
                          Text(
                            '$attended',
                            style: Theme.of(context).textTheme.headlineLarge,
                          ),
                          const Text(
                            'Classes attended',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Panel(
                      color: const Color(0xfffff3d7),
                      child: Column(
                        children: [
                          Text(
                            '${notes.length}',
                            style: Theme.of(context).textTheme.headlineLarge,
                          ),
                          const Text(
                            'Coach assessments',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SectionTitle('Your skill journal'),
              if (notes.isEmpty)
                const EmptyCard(
                  title: 'Every player starts somewhere.',
                  copy: 'Your assigned coach’s assessments will appear here. No scores have been recorded yet.',
                ),
              for (final n in notes)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Panel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            Tag(n['skill']),
                            Tag(
                              n['rating'] == null ? 'Coach remark' : '${n['rating']} / 5 · Coach assessment',
                              color: Z.green,
                            ),
                          ],
                        ),
                        Z.gap,
                        Text(
                          n['note'],
                          style: const TextStyle(fontSize: 14, height: 1.5),
                        ),
                        if ((n['photos'] as List?)?.isNotEmpty == true)
                          AcademyPhotoStrip(
                            photos: List<String>.from(n['photos'] as List),
                          ),
                        Z.small,
                        Text(
                          '${n['coach']} · ${n['batch']}\n${n['created'].toString().substring(0, 10)}',
                          style: const TextStyle(fontSize: 11, color: Z.muted),
                        ),
                      ],
                    ),
                  ),
                ),
              const Text(
                'Private training feedback, not tournament rankings or a certified level. Present and late classes count as attended; cancelled classes do not.',
                style: TextStyle(fontSize: 11, color: Z.muted),
              ),
            ],
          ],
        ),
      );
    },
  );
}

class AcademyCoachPage extends StatefulWidget {
  const AcademyCoachPage({super.key, required this.api});
  final NetzApi api;
  @override
  State<AcademyCoachPage> createState() => _AcademyCoachPageState();
}

class _AcademyCoachPageState extends State<AcademyCoachPage>
    with SafeOperation<AcademyCoachPage> {
  Json? data;
  String tab = 'Classes';
  int generation = 0;
  String? actor;
  String grantsStamp = "";
  @override
  void initState() {
    super.initState();
    actor = widget.api.user?['id'];
    grantsStamp = jsonEncode(widget.api.grants);
    widget.api.addListener(identityChanged);
    load();
  }

  void identityChanged() {
    if (actor != widget.api.user?['id'] ||
        grantsStamp != jsonEncode(widget.api.grants) ||
        !widget.api.has('coach')) {
      generation++;
      data = null;
      actor = widget.api.user?['id'];
      grantsStamp = jsonEncode(widget.api.grants);
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    generation++;
    widget.api.removeListener(identityChanged);
    super.dispose();
  }

  Future<void> load() async {
    final ticket = ++generation;
    await perform(() async {
      final result = Json.from(await widget.api.request('/academy/teaching'));
      if (mounted && ticket == generation) setState(() => data = result);
    });
  }

  @override
  Widget build(BuildContext context) {
    final api = widget.api;
    return AppPage(
      title: 'Coach studio',
      actions: [
        IconButton(
          tooltip: 'Refresh studio',
          onPressed: busy ? null : load,
          icon: const NetzIcon(Icons.refresh),
        ),
      ],
      child: PageBody(
        children: [
          const AcademyHero(
            title: 'Bring out\ntheir best.',
            copy: 'Plan the session. Notice the effort. Guide the next step.',
            label: 'COACH STUDIO',
          ),
          Z.gap,
          if (!api.has('coach'))
            const EmptyCard(
              title: 'Coach workspace',
              copy: 'Assigned batches, schedules, and learners will appear here.',
            )
          else ...[
            if (api.has('head_coach') || api.has('chief_coach'))
              ActionButton('Student documents',icon:Icons.folder_open_rounded,onTap:()=>push(context,CoachDocumentsPage(api:api))),
            if (api.coachPrivilege('head_matches')) ActionButton(
              'Test & trial matches',
              icon: Icons.emoji_events_outlined,
              onTap: () =>
                  push(context, CompetitionHub(api: api, teaching: true)),
            ),
            Z.gap,
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final t in [
                  'Classes',
                  'Learners',
                  if ((api.has('head_coach') || api.has('chief_coach')) &&
                      api.coachPrivilege('head_leave'))
                    'Leave',
                  if (api.has('head_coach') || api.has('chief_coach'))
                    'Rankings',
                ])
                  ChoiceChip(
                    label: Text(t),
                    selected: tab == t,
                    onSelected: (_) => setState(() => tab = t),
                  ),
              ],
            ),
            Z.gap,
            if (busy && data == null)
              const Center(child: CircularProgressIndicator()),
            if (data != null) ...[
              if (tab == 'Classes') ...[
                for (final c in api.list(data!, 'classes').reversed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      children: [
                        AcademyClassCard(api: api, session: c),
                        if (c['status'] != 'cancelled')
                          ActionButton(
                            c['status'] == 'completed'
                                ? 'Review attendance'
                                : 'Take attendance',
                            secondary: true,
                            onTap: () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => AcademyAttendancePage(
                                    api: api,
                                    session: c,
                                    leave: api.list(data!, 'leave'),
                                  ),
                                ),
                              );
                              if (mounted) await load();
                            },
                          ),
                      ],
                    ),
                  ),
                if (api.list(data!, 'classes').isEmpty)
                  const EmptyCard(
                    title: 'Ready for your next session.',
                    copy: 'Your academy administrator publishes dated classes and reserves courts in the web portal.',
                  ),
              ],
              if (tab == 'Learners') ...[
                for (final m
                    in api
                        .list(data!, 'members')
                        .where(
                          (m) =>
                              m['status'] == 'active' && m['is_guest'] != true,
                        ))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InfoRow(
                      m['name'],
                      m['batch'],
                      icon: Icons.person_outline_rounded,
                      onTap: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                AcademyAssessmentPage(api: api, member: m),
                          ),
                        );
                        if (mounted) await load();
                      },
                    ),
                  ),
                if (!api
                    .list(data!, 'members')
                    .any(
                      (m) => m['status'] == 'active' && m['is_guest'] != true,
                    ))
                  const EmptyCard(
                    title: 'Your playing circle is growing.',
                    copy: 'Approved learners in your assigned batches appear here.',
                  ),
              ],
              if (tab == 'Leave' && api.coachPrivilege('head_leave')) ...[
                for (final l in api.list(data!, 'leave').where((l) => api.list(data!, 'classes').any((c) => c['id'] == l['class_id'] && api.coachPrivilege('head_leave', c['venue_id']))))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Panel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            api
                                .list(data!, 'members')
                                .where((m) => m['id'] == l['member_id'])
                                .first['name'],
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Z.small,
                          Text(
                            api
                                .list(data!, 'classes')
                                .where((c) => c['id'] == l['class_id'])
                                .map(
                                  (c) =>
                                      '${c['date']} · ${timeLabel(c['hour'])} · ${c['batch']}',
                                )
                                .join(),
                            style: const TextStyle(
                              fontSize: 11,
                              color: Z.muted,
                            ),
                          ),
                          Z.small,
                          Text(l['reason']),
                          Z.small,
                          Tag(l['status']),
                          if (l['status'] == 'requested')
                            Wrap(
                              spacing: 8,
                              children: [
                                for (final d in ['approved', 'declined'])
                                  TextButton(
                                    onPressed: busy
                                        ? null
                                        : () => perform(() async {
                                            final ticket = ++generation;
                                            await api.request(
                                              '/academy/teaching/leave/${l['id']}',
                                              method: 'POST',
                                              body: {'status': d},
                                            );
                                            final updated = Json.from(
                                              await api.request(
                                                '/academy/teaching',
                                              ),
                                            );
                                            if (mounted &&
                                                ticket == generation &&
                                                api.has('coach')) {
                                              setState(() => data = updated);
                                            }
                                          }),
                                    child: Text(
                                      d == 'approved'
                                          ? 'Approve leave'
                                          : 'Decline',
                                    ),
                                  ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                if (api.list(data!, 'leave').isEmpty)
                  const EmptyCard(
                    title: 'All clear for now.',
                    copy: 'Class leave requests from your learners will appear here.',
                  ),
              ],
              if (tab == 'Rankings') ...[
                if (api.coachPrivilege('head_matches') || api.has('chief_coach')) ...[
                  ActionButton(
                    'Record batch match score',
                    icon: Icons.scoreboard_outlined,
                    onTap: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => AcademyRecordMatchPage(
                            api: api,
                            members: api.list(data!, 'branch_members'),
                          ),
                        ),
                      );
                      if (mounted) await load();
                    },
                  ),
                  Z.gap,
                ],
                AcademyRankingBoard(
                  api: api,
                  rankings: api.list(data!, 'rankings'),
                  matches: api.list(data!, 'match_results'),
                ),
              ],
            ],
            operationError(),
          ],
        ],
      ),
    );
  }
}

class AcademyAttendancePage extends StatefulWidget {
  const AcademyAttendancePage({
    super.key,
    required this.api,
    required this.session,
    required this.leave,
  });
  final NetzApi api;
  final Json session;
  final List<Json> leave;
  @override
  State<AcademyAttendancePage> createState() => _AcademyAttendancePageState();
}

class _AcademyAttendancePageState extends State<AcademyAttendancePage>
    with SafeOperation<AcademyAttendancePage> {
  final Map<String, String> marks = {};
  @override
  void initState() {
    super.initState();
    for (final r in widget.api.list(widget.session, 'roster')) {
      marks[r['member_id']] =
          widget.leave.any(
            (l) =>
                l['class_id'] == widget.session['id'] &&
                l['member_id'] == r['member_id'] &&
                l['status'] == 'approved',
          )
          ? 'approved_leave'
          : r['status'];
    }
  }

  @override
  Widget build(BuildContext context) {
    final start = classStart(widget.session);
    final end = start.add(const Duration(hours: 1));
    final now = DateTime.now();
    final venueId = widget.session['venue_id']?.toString() ?? '';
    final isLeader =
        widget.api.has('chief_coach', venueId) ||
        widget.api.has('head_coach', venueId);
    final inWindow =
        !now.isBefore(start) && (isLeader || !now.isAfter(end));
    return AcademyCoachAccess(
    api: widget.api,
    coachId: widget.session['coach_id'],
    venueId: widget.session['venue_id'],
    child: AppPage(
      title: 'Class attendance',
      child: PageBody(
        children: [
          AcademyClassCard(api: widget.api, session: widget.session),
          const Text(
            'Attendance can be marked and updated during the scheduled class window. For changes after a session concludes, reach out to your Head Coach or Chief Coach.',
            style: TextStyle(fontSize: 12, color: Z.muted),
          ),
          Z.gap,
          for (final r in widget.api.list(widget.session, 'roster'))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DropdownButtonFormField<String>(
                initialValue: marks[r['member_id']],
                isExpanded: true,
                decoration: InputDecoration(
                  labelText:
                      '${r['name']}${r['is_guest'] == 1 ? ' · Guest' : ''}',
                ),
                items:
                    ['unmarked', 'present', 'late', 'absent', 'approved_leave']
                        .map(
                          (s) => DropdownMenuItem(
                            value: s,
                            child: Text(s.replaceAll('_', ' ')),
                          ),
                        )
                        .toList(),
                onChanged: (s) => setState(() => marks[r['member_id']] = s!),
              ),
            ),
          ActionButton(
            busy ? 'Saving…' : 'Finalise attendance',
            onTap:
                busy || marks.values.contains('unmarked') || !inWindow
                ? null
                : () => perform(() async {
                    await widget.api.request(
                      '/academy/teaching/classes/${widget.session['id']}/attendance',
                      method: 'POST',
                      body: {
                        'version': widget.session['version'],
                        'entries': [
                          for (final e in marks.entries)
                            {'member_id': e.key, 'status': e.value},
                        ],
                      },
                    );
                    if (context.mounted) Navigator.pop(context);
                  }),
          ),
          operationError(),
        ],
      ),
    ),
  );
  }
}

class AcademyAssessmentPage extends StatefulWidget {
  const AcademyAssessmentPage({
    super.key,
    required this.api,
    required this.member,
  });
  final NetzApi api;
  final Json member;
  @override
  State<AcademyAssessmentPage> createState() => _AcademyAssessmentPageState();
}

class _AcademyAssessmentPageState extends State<AcademyAssessmentPage>
    with SafeOperation<AcademyAssessmentPage> {
  String skill = 'Coach remark';
  int rating = 3;
  final note = TextEditingController();
  final List<String> photos = [];
  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  Future<String?> _encodePhoto(XFile file) async {
    if (await file.length() > 5 * 1024 * 1024) {
      throw const FormatException('Choose photos smaller than 5 MB each.');
    }
    final bytes = await file.readAsBytes();
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    ui.ImageDescriptor? descriptor;
    ui.Codec? codec;
    try {
      descriptor = await ui.ImageDescriptor.encoded(buffer);
      if (descriptor.width * descriptor.height > 16000000) {
        throw const FormatException('Choose photos up to 16 megapixels.');
      }
      final longest = descriptor.width > descriptor.height
          ? descriptor.width
          : descriptor.height;
      final factor = longest > 960 ? 960 / longest : 1.0;
      codec = await descriptor.instantiateCodec(
        targetWidth: (descriptor.width * factor).round(),
        targetHeight: (descriptor.height * factor).round(),
      );
      final frame = await codec.getNextFrame();
      final png = await frame.image.toByteData(format: ui.ImageByteFormat.png);
      frame.image.dispose();
      if (png == null) return null;
      return 'data:image/png;base64,${base64Encode(png.buffer.asUint8List())}';
    } finally {
      codec?.dispose();
      descriptor?.dispose();
      buffer.dispose();
    }
  }

  Future<void> _capturePhoto() => perform(() async {
    if (photos.length >= 5) {
      throw const FormatException('Attach up to 5 photos per remark.');
    }
    final file = await ImagePicker().pickImage(
      source: ImageSource.camera,
      requestFullMetadata: false,
    );
    if (file == null) return;
    final encoded = await _encodePhoto(file);
    if (mounted && encoded != null) setState(() => photos.add(encoded));
  });

  Future<void> _uploadPhotos() => perform(() async {
    if (photos.length >= 5) {
      throw const FormatException('Attach up to 5 photos per remark.');
    }
    final picked = await ImagePicker().pickMultiImage(
      requestFullMetadata: false,
    );
    if (picked.isEmpty) return;
    final room = 5 - photos.length;
    final added = <String>[];
    for (final file in picked.take(room)) {
      final encoded = await _encodePhoto(file);
      if (encoded != null) added.add(encoded);
    }
    if (mounted && added.isNotEmpty) setState(() => photos.addAll(added));
  });

  @override
  Widget build(BuildContext context) => AcademyCoachAccess(
    api: widget.api,
    coachId: widget.member['coach_id'],
    venueId: widget.member['venue_id'],
    child: AppPage(
      title: 'Guide their progress',
      child: PageBody(
        children: [
          AcademyHero(
            title: widget.member['name'],
            copy: widget.member['batch'],
            art: 'progress',
            label: 'COACH FEEDBACK & PHOTOS',
          ),
          Z.gap,
          DropdownButtonFormField<String>(
            initialValue: skill,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Type of feedback'),
            items: [
              'Coach remark',
              'Footwork',
              'Serve',
              'Control',
              'Tactics',
              'Teamwork',
            ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (s) => setState(() => skill = s!),
          ),
          Z.gap,
          if (skill != 'Coach remark') DropdownButtonFormField<int>(
            initialValue: rating,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Coach assessment · 1 to 5',
            ),
            items: [
              for (var i = 1; i <= 5; i++)
                DropdownMenuItem(value: i, child: Text('$i / 5')),
            ],
            onChanged: (n) => setState(() => rating = n!),
          ),
          Z.gap,
          TextField(
            controller: note,
            maxLines: 5,
            maxLength: 2000,
            decoration: const InputDecoration(
              labelText: 'Evidence and next practice focus',
            ),
          ),
          Z.gap,
          Panel(
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Remark photos (${photos.length}/5)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Capture on court or upload up to 5 PNG/JPEG photos showing grip, footwork, or rally posture.',
                  style: TextStyle(fontSize: 12, color: Z.muted),
                ),
                Z.gap,
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: busy || photos.length >= 5
                          ? null
                          : _capturePhoto,
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: const Text('Take photo'),
                    ),
                    OutlinedButton.icon(
                      onPressed: busy || photos.length >= 5
                          ? null
                          : _uploadPhotos,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Upload photos'),
                    ),
                  ],
                ),
                if (photos.isNotEmpty)
                  AcademyPhotoStrip(
                    photos: photos,
                    onRemove: (i) => setState(() => photos.removeAt(i)),
                  ),
              ],
            ),
          ),
          Z.gap,
          ActionButton(
            busy ? 'Saving…' : 'Share with learner',
            onTap: busy
                ? null
                : () => perform(() async {
                    await widget.api.request(
                      '/academy/teaching/assessments',
                      method: 'POST',
                      body: {
                        'member_id': widget.member['id'],
                        'skill': skill,
                        if (skill != 'Coach remark') 'rating': rating,
                        'note': note.text,
                        if (photos.isNotEmpty) 'photos': photos,
                      },
                    );
                    if (context.mounted) Navigator.pop(context);
                  }),
          ),
          operationError(),
        ],
      ),
    ),
  );
}

class AcademyPhotoStrip extends StatelessWidget {
  const AcademyPhotoStrip({super.key, required this.photos, this.onRemove});
  final List<String> photos;
  final void Function(int index)? onRemove;

  Uint8List? _bytes(String dataUrl) {
    final i = dataUrl.indexOf(',');
    if (i < 0) return null;
    try {
      return base64Decode(dataUrl.substring(i + 1));
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (photos.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var i = 0; i < photos.length; i++)
            Builder(
              builder: (context) {
                final bytes = _bytes(photos[i]);
                if (bytes == null) return const SizedBox.shrink();
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    GestureDetector(
                      onTap: () => showDialog<void>(
                        context: context,
                        builder: (ctx) => Dialog(
                          child: InteractiveViewer(
                            child: Image.memory(bytes, fit: BoxFit.contain),
                          ),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.memory(
                          bytes,
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    if (onRemove != null)
                      Positioned(
                        top: -6,
                        right: -6,
                        child: InkWell(
                          onTap: () => onRemove!(i),
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: const BoxDecoration(
                              color: Z.ink,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

class AcademyCoachAccess extends StatelessWidget {
  const AcademyCoachAccess({
    super.key,
    required this.api,
    required this.coachId,
    required this.venueId,
    this.privilege,
    required this.child,
  });
  final NetzApi api;
  final String coachId, venueId;
  final String? privilege;
  final Widget child;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: api,
    builder: (context, _) =>
        api.has('coach', venueId) &&
            (api.user?['id'] == coachId ||
                api.has('chief_coach', venueId) ||
                api.has('head_coach', venueId)) &&
            (privilege == null || api.coachPrivilege(privilege!, venueId))
        ? child
        : const AppPage(
            title: 'Coach studio',
            child: PageBody(
              children: [
                EmptyCard(
                  title: 'Access changed',
                  copy: 'Return to your studio and refresh your assignments.',
                ),
              ],
            ),
          ),
  );
}

class AcademyRankingsPage extends StatelessWidget {
  const AcademyRankingsPage({super.key, required this.api});
  final NetzApi api;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: api,
    builder: (context, _) {
      final rankings = academyList(api, 'rankings', personal: true);
      final matches = academyList(api, 'match_results', personal: true);
      return AppPage(
        title: 'Academy rankings',
        child: PageBody(
          children: [
            const AcademyHero(
              title: 'Branch standings\nand match scores',
              copy: 'Counted from completed batch matches recorded by your coaches.',
              art: 'progress',
              label: 'Net Z Academy leaderboard',
            ),
            Z.gap,
            if (api.user == null)
              EmptyCard(
                title: 'Sign in for branch rankings',
                copy: 'View your academy rank and recorded weekly batch matches.',
                action: 'Sign in',
                onTap: () => push(context, AuthPage(api: api)),
              )
            else
              AcademyRankingBoard(
                api: api,
                rankings: rankings,
                matches: matches,
              ),
          ],
        ),
      );
    },
  );
}

class AcademyRankingBoard extends StatelessWidget {
  const AcademyRankingBoard({
    super.key,
    required this.api,
    required this.rankings,
    required this.matches,
  });
  final NetzApi api;
  final List<Json> rankings;
  final List<Json> matches;

  static const _tabular = TextStyle(
    fontFeatures: [ui.FontFeature.tabularFigures()],
  );

  @override
  Widget build(BuildContext context) {
    final uid = api.user?['id'];
    Json? selfRank;
    for (final r in rankings) {
      if (r['user_id'] == uid) {
        selfRank = r;
        break;
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (selfRank != null) ...[
          Row(
            children: [
              Expanded(
                child: Panel(
                  padding: 12,
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your rank',
                        style: TextStyle(fontSize: 12, color: Z.muted),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '#${selfRank['rank']}',
                        style: _tabular.copyWith(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: Z.blue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Panel(
                  padding: 12,
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Record',
                        style: TextStyle(fontSize: 12, color: Z.muted),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${selfRank['wins']}W – ${selfRank['losses']}L',
                        style: _tabular.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          color: Z.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Panel(
                  padding: 12,
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Point diff',
                        style: TextStyle(fontSize: 12, color: Z.muted),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${(selfRank['point_diff'] as num) >= 0 ? '+' : ''}${selfRank['point_diff']}',
                        style: _tabular.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          color: (selfRank['point_diff'] as num) >= 0
                              ? Z.green
                              : Z.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Z.gap,
        ],
        const SectionTitle('Student standings'),
        if (rankings.isEmpty)
          const EmptyCard(
            title: 'No branch standings yet',
            copy: 'Coaches record scores after batch matches end to update student standings here.',
          )
        else
          Panel(
            padding: 12,
            color: Colors.white,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 40,
                        child: Text(
                          'Rank',
                          style: TextStyle(fontSize: 12, color: Z.muted),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Student',
                          style: TextStyle(fontSize: 12, color: Z.muted),
                        ),
                      ),
                      SizedBox(
                        width: 56,
                        child: Text(
                          'W – L',
                          textAlign: TextAlign.right,
                          style: TextStyle(fontSize: 12, color: Z.muted),
                        ),
                      ),
                      SizedBox(
                        width: 48,
                        child: Text(
                          'Diff',
                          textAlign: TextAlign.right,
                          style: TextStyle(fontSize: 12, color: Z.muted),
                        ),
                      ),
                    ],
                  ),
                ),
                for (var i = 0; i < rankings.length; i++) ...[
                  if (i > 0) const Divider(height: 1, color: Z.line),
                  Builder(
                    builder: (context) {
                      final r = rankings[i];
                      final isMe = r['user_id'] == uid;
                      final diff = (r['point_diff'] as num?) ?? 0;
                      return Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: isMe
                            ? BoxDecoration(
                                color: Z.lavender.withValues(alpha: .55),
                                borderRadius: BorderRadius.circular(8),
                              )
                            : null,
                        child: Row(
                          children: [
                            SizedBox(
                              width: 40,
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: (r['rank'] as num) <= 3
                                        ? Z.lavender
                                        : Z.background,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: (r['rank'] as num) <= 3
                                          ? Z.blue.withValues(alpha: .3)
                                          : Z.line,
                                    ),
                                  ),
                                  child: Text(
                                    '${r['rank']}',
                                    style: _tabular.copyWith(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: (r['rank'] as num) <= 3
                                          ? Z.blue
                                          : Z.ink,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${r['student']}${isMe ? ' · You' : ''}',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: isMe
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                      color: Z.ink,
                                    ),
                                  ),
                                  Text(
                                    '${r['batch']}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Z.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 56,
                              child: Text(
                                '${r['wins']}–${r['losses']}',
                                textAlign: TextAlign.right,
                                style: _tabular.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Z.ink,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 48,
                              child: Text(
                                '${diff >= 0 ? '+' : ''}$diff',
                                textAlign: TextAlign.right,
                                style: _tabular.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: diff > 0 ? Z.green : Z.muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        const SectionTitle('Weekly batch matches'),
        if (matches.isEmpty)
          const EmptyCard(
            title: 'No batch matches logged yet',
            copy: 'Post-match scores entered by your coach appear here automatically.',
          )
        else
          for (final m in matches)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Panel(
                padding: 12,
                color: Colors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${m['match_date']} · ${m['kind'] ?? 'Batch match'}',
                            style: const TextStyle(fontSize: 11, color: Z.muted),
                          ),
                        ),
                        Tag('Winner: ${m['winner']}', color: Z.green),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${m['player_a']}${m['batch_a'] != null ? '\n${m['batch_a']}' : ''}',
                            style: const TextStyle(fontSize: 13, color: Z.ink),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Z.background,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Z.line),
                          ),
                          child: Text(
                            '${m['score_a']} – ${m['score_b']}',
                            style: _tabular.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Z.ink,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            '${m['player_b']}${m['batch_b'] != null ? '\n${m['batch_b']}' : ''}',
                            textAlign: TextAlign.right,
                            style: const TextStyle(fontSize: 13, color: Z.ink),
                          ),
                        ),
                      ],
                    ),
                    if ('${m['notes'] ?? ''}'.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        '${m['notes']}',
                        style: const TextStyle(fontSize: 12, color: Z.muted),
                      ),
                    ],
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

class AcademyRecordMatchPage extends StatefulWidget {
  const AcademyRecordMatchPage({
    super.key,
    required this.api,
    required this.members,
  });
  final NetzApi api;
  final List<Json> members;
  @override
  State<AcademyRecordMatchPage> createState() => _AcademyRecordMatchPageState();
}

class _AcademyRecordMatchPageState extends State<AcademyRecordMatchPage>
    with SafeOperation<AcademyRecordMatchPage> {
  String? playerA;
  String? playerB;
  String kind = 'Weekly test match';
  final scoreA = TextEditingController(text: '21');
  final scoreB = TextEditingController(text: '15');
  final matchDate = TextEditingController(
    text: DateTime.now().toIso8601String().substring(0, 10),
  );
  final notes = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.members.isNotEmpty) {
      playerA = widget.members.first['id'] as String?;
      if (widget.members.length > 1) {
        playerB = widget.members[1]['id'] as String?;
      }
    }
  }

  @override
  void dispose() {
    scoreA.dispose();
    scoreB.dispose();
    matchDate.dispose();
    notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Record batch match',
    child: PageBody(
      children: [
        const AcademyHero(
          title: 'Post-match\nscore entry',
          copy: 'Save final scores after weekly or batch-vs-batch matches end to update student standings.',
          art: 'progress',
          label: 'Coach scorecard',
        ),
        Z.gap,
        if (widget.members.length < 2)
          const EmptyCard(
            title: 'Need at least two active students',
            copy: 'Admit students into branch batches before recording a match result.',
          )
        else ...[
          DropdownButtonFormField<String>(
            initialValue: playerA,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Student A'),
            items: [
              for (final m in widget.members)
                DropdownMenuItem(
                  value: m['id'] as String,
                  child: Text('${m['name']} · ${m['batch']}'),
                ),
            ],
            onChanged: (v) => setState(() => playerA = v),
          ),
          Z.gap,
          TextField(
            controller: scoreA,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Student A final score'),
          ),
          Z.gap,
          DropdownButtonFormField<String>(
            initialValue: playerB,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Student B'),
            items: [
              for (final m in widget.members)
                DropdownMenuItem(
                  value: m['id'] as String,
                  child: Text('${m['name']} · ${m['batch']}'),
                ),
            ],
            onChanged: (v) => setState(() => playerB = v),
          ),
          Z.gap,
          TextField(
            controller: scoreB,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Student B final score'),
          ),
          Z.gap,
          TextField(
            controller: matchDate,
            decoration: const InputDecoration(labelText: 'Match date (YYYY-MM-DD)'),
          ),
          Z.gap,
          DropdownButtonFormField<String>(
            initialValue: kind,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Match category'),
            items: ['Batch match', 'Weekly test match', 'Assessment match']
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (v) => setState(() => kind = v!),
          ),
          Z.gap,
          TextField(
            controller: notes,
            maxLength: 240,
            decoration: const InputDecoration(labelText: 'Coach note (optional)'),
          ),
          Z.gap,
          ActionButton(
            busy ? 'Saving score…' : 'Save match score',
            onTap: busy || playerA == null || playerB == null
                ? null
                : () => perform(() async {
                    await widget.api.request(
                      '/academy/teaching/match-result',
                      method: 'POST',
                      body: {
                        'player_a_member_id': playerA,
                        'player_b_member_id': playerB,
                        'score_a': int.tryParse(scoreA.text.trim()) ?? -1,
                        'score_b': int.tryParse(scoreB.text.trim()) ?? -1,
                        'match_date': matchDate.text.trim(),
                        'kind': kind,
                        'notes': notes.text.trim(),
                      },
                    );
                    if (context.mounted) Navigator.pop(context);
                  }),
          ),
          operationError(),
        ],
      ],
    ),
  );
}

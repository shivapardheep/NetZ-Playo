part of 'connected.dart';

String competitionPath(bool teaching) =>
    teaching ? '/competition/teaching' : '/competition/public';

class CompetitionLoader extends StatefulWidget {
  const CompetitionLoader({
    super.key,
    required this.api,
    required this.teaching,
    required this.builder,
  });
  final NetzApi api;
  final bool teaching;
  final Widget Function(BuildContext, Json, Future<void> Function()) builder;
  @override
  State<CompetitionLoader> createState() => _CompetitionLoaderState();
}

class _CompetitionLoaderState extends State<CompetitionLoader> {
  Json? data;
  String? error;
  bool loading = false;
  int generation = 0;
  late String identity;
  String get current =>
      '${widget.api.user?['id']}:${jsonEncode(widget.api.grants)}';
  @override
  void initState() {
    super.initState();
    identity = current;
    widget.api.addListener(changed);
    load();
  }

  void changed() {
    if (identity != current) {
      identity = current;
      generation++;
      data = null;
      error = null;
      if (mounted) setState(() {});
    }
    load();
  }

  Future<void> load() async {
    if (loading) return;
    if (widget.teaching && !widget.api.coachPrivilege('head_matches')) {
      if (mounted) setState(() => data = null);
      return;
    }
    loading = true;
    final stamp = generation;
    try {
      final value = Json.from(
        await widget.api.request(competitionPath(widget.teaching)),
      );
      if (mounted && stamp == generation) {
        setState(() {
          data = value;
          error = null;
        });
      }
    } catch (e) {
      if (mounted && stamp == generation) {
        setState(() {
          error = e.toString();
          if (e is ApiFailure && [401, 403].contains(e.status)) data = null;
        });
      }
    } finally {
      loading = false;
      if (mounted && stamp != generation) load();
    }
  }

  @override
  void dispose() {
    widget.api.removeListener(changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.teaching && !widget.api.coachPrivilege('head_matches')) {
      return const EmptyCard(
        title: 'Coach access required',
        copy: 'Open this workspace with your assigned coach account.',
      );
    }
    if (data == null) {
      return error == null
          ? const Center(child: CircularProgressIndicator())
          : EmptyCard(
              title: 'Could not load matches',
              copy: error!,
              action: 'Retry',
              onTap: load,
            );
    }
    return Column(
      children: [
        if (error != null)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'Last saved view · $error',
              style: const TextStyle(color: Z.muted),
            ),
          ),
        Expanded(child: widget.builder(context, data!, load)),
      ],
    );
  }
}

class CompetitionHub extends StatelessWidget {
  const CompetitionHub({super.key, required this.api, this.teaching = false});
  final NetzApi api;
  final bool teaching;
  @override
  Widget build(BuildContext context) => AppPage(
    title: teaching ? 'Test & trial matches' : 'Tournaments & rankings',
    child: CompetitionLoader(
      api: api,
      teaching: teaching,
      builder: (context, data, reload) => PageBody(
        children: [
          AcademyHero(
            title: teaching
                ? 'Practice matches'
                : 'Tournaments\nand standings',
            copy: teaching
                ? 'Create a match, share an umpire link, and review the result.'
                : 'Follow draws, approved results, and yearly rankings.',
            art: teaching ? 'coach' : 'progress',
            label: teaching ? 'Coach match studio' : 'Match centre',
          ),
          Z.gap,
          if (teaching)
            ActionButton(
              'Create test or trial match',
              icon: Icons.add_rounded,
              onTap: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CompetitionCreatePage(api: api, data: data),
                  ),
                );
                await reload();
              },
            )
          else ...[
            ActionButton(
              'Season rankings',
              icon: Icons.emoji_events_outlined,
              onTap: () => push(context, CompetitionRankingsPage(api: api)),
            ),
            Z.gap,
            ActionButton(
              'My matches & scores',
              secondary: true,
              onTap: () => push(context, StudentMatchesPage(api: api)),
            ),
          ],
          Z.gap,
          ActionButton(
            'Open umpire link',
            secondary: true,
            icon: Icons.link_rounded,
            onTap: () => push(context, CompetitionUmpirePage(api: api)),
          ),
          const SectionTitle('Events & matches'),
          if (api.list(data, 'events').isEmpty)
            const EmptyCard(
              title: 'The next rally starts here.',
              copy: 'Published tournaments or your own training matches will appear here.',
            ),
          for (final e in api.list(data, 'events'))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Panel(
                onTap: () => push(
                  context,
                  CompetitionEventPage(
                    api: api,
                    eventId: e['id'],
                    teaching: teaching,
                  ),
                ),
                child: Row(
                  children: [
                    const AcademyArt('batches', size: 58),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e['name'],
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Z.small,
                          Text(
                            '${e['kind']} · ${e['discipline']} · ${e['status']}\n${e['date']} · ${e['venue']}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Z.muted,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const NetzIcon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ),
          const Text(
            'Local demo competitions. Training results stay separate from tournament points. Court reservations are shown on individual matches.',
            style: TextStyle(fontSize: 11, color: Z.muted),
          ),
        ],
      ),
    ),
  );
}

class CompetitionMatchCard extends StatelessWidget {
  const CompetitionMatchCard({super.key, required this.match, this.footer});
  final Json match;
  final Widget? footer;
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
              Tag(match['kind']),
              Tag(match['discipline']),
              Tag(match['state'].toString().replaceAll('_', ' ')),
              if (match['result'] != null) Tag(match['result'], color: Z.green),
            ],
          ),
          Z.gap,
          Text(
            '${match['team_a']}\nvs ${match['team_b']}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Z.small,
          Text(
            '${match['event']} · Round ${match['round']}\n${match['date']} · ${match['venue']}',
            style: const TextStyle(fontSize: 11, color: Z.muted, height: 1.5),
          ),
          Z.gap,
          if (match['state'] == 'bye')
            const Text(
              'Bye · advances without a played match',
              style: TextStyle(fontSize: 12),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (i, g) in (match['score']['games'] as List).indexed)
                  Tag('G${i + 1}  ${g[0]} – ${g[1]}', color: Z.blue),
              ],
            ),
          if (match['state'] == 'final')
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Winner: ${match['team_${match['winner']}']}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          Z.small,
          Text(
            match['slot'] == null
                ? 'No court reserved'
                : '${match['slot']['date']} · ${timeLabel(match['slot']['hour'])} IST · Court ${match['slot']['court']}',
            style: const TextStyle(fontSize: 11, color: Z.muted),
          ),
          if (footer != null) ...[Z.gap, footer!],
        ],
      ),
    ),
  );
}

class StudentMatchesPage extends StatefulWidget {
  const StudentMatchesPage({super.key, required this.api});
  final NetzApi api;
  @override
  State<StudentMatchesPage> createState() => _StudentMatchesPageState();
}

class _StudentMatchesPageState extends State<StudentMatchesPage> {
  String filter = 'All';
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.api,
    builder: (context, _) {
      final api = widget.api,
          c = Json.from(api.account['competition'] as Map? ?? {}),
          all = api.list(c, 'matches'),
          played = all.where((m) => m['state'] == 'final').toList();
      return AppPage(
        title: 'Matches & rankings',
        child: PageBody(
          children: [
            const AcademyHero(
              title: 'Every match.\nPart of your story.',
              copy: 'Your tournament results and academy test or trial scores.',
              art: 'progress',
              label: 'MY MATCH RECORD',
            ),
            Z.gap,
            if (api.user == null)
              EmptyCard(
                title: 'Your match record is personal.',
                copy: 'Sign in to view your matches and season ranking.',
                action: 'Sign in',
                onTap: () => push(context, AuthPage(api: api)),
              )
            else ...[
              ActionButton(
                'Academy branch rankings',
                icon: Icons.leaderboard_outlined,
                onTap: () => push(context, AcademyRankingsPage(api: api)),
              ),
              Z.gap,
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Tag('${played.length} played'),
                  Tag(
                    '${played.where((m) => m['result'] == 'Won').length} won',
                    color: Z.green,
                  ),
                  Tag(
                    '${played.where((m) => m['result'] == 'Lost').length} lost',
                  ),
                ],
              ),
              const Text(
                'Approved played results only. Byes and pending results are excluded.',
                style: TextStyle(fontSize: 11, color: Z.muted),
              ),
              const SectionTitle('My tournament ranking'),
              if (api.list(c, 'rankings').isEmpty)
                const EmptyCard(
                  title: 'No tournament ranking yet.',
                  copy: 'Complete an eligible ranked tournament. Test and trial matches do not award ranking points.',
                ),
              for (final r in api.list(c, 'rankings'))
                InfoRow(
                  '#${r['rank']} · ${r['discipline']}',
                  '${r['points']} demo points · ${c['year']} · ${r['events']} events',
                  icon: Icons.emoji_events_outlined,
                  onTap: () => push(context, CompetitionRankingsPage(api: api)),
                ),
              Z.gap,
              ActionButton(
                'View season rankings',
                secondary: true,
                onTap: () => push(context, CompetitionRankingsPage(api: api)),
              ),
              const SectionTitle('Match history & scores'),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final f in ['All', 'Tournament', 'Test', 'Trial'])
                    ChoiceChip(
                      label: Text(f),
                      selected: filter == f,
                      onSelected: (_) => setState(() => filter = f),
                    ),
                ],
              ),
              Z.gap,
              if (!all.any(
                (m) => filter == 'All' || m['kind'] == filter.toLowerCase(),
              ))
                const EmptyCard(
                  title: 'No matches in this category.',
                  copy: 'Your coach or organiser can select your student account when creating an entry. Guest names are not linked automatically.',
                ),
              for (final m in all.where(
                (m) => filter == 'All' || m['kind'] == filter.toLowerCase(),
              ))
                CompetitionMatchCard(match: m),
            ],
          ],
        ),
      );
    },
  );
}

class CompetitionRankingsPage extends StatefulWidget {
  const CompetitionRankingsPage({super.key, required this.api});
  final NetzApi api;
  @override
  State<CompetitionRankingsPage> createState() =>
      _CompetitionRankingsPageState();
}

class _CompetitionRankingsPageState extends State<CompetitionRankingsPage> {
  String discipline = 'singles';
  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Season rankings',
    child: CompetitionLoader(
      api: widget.api,
      teaching: false,
      builder: (context, data, reload) {
        final standings = Json.from(data['standings'] as Map? ?? {}),
            rows = widget.api
                .list(standings, 'rows')
                .where((r) => r['discipline'] == discipline)
                .toList();
        return PageBody(
          children: [
            const AcademyHero(
              title: 'Earn your\nplace on court.',
              copy: 'Approved tournament finishes. A season of progress.',
              art: 'progress',
              label: 'LOCAL DEMO RANKINGS',
            ),
            Z.gap,
            Text(
              '${standings['year'] ?? ''} season · not an official ranking',
              style: const TextStyle(fontSize: 12, color: Z.muted),
            ),
            Z.gap,
            Wrap(
              spacing: 8,
              children: [
                for (final d in ['singles', 'doubles'])
                  ChoiceChip(
                    label: Text(d == 'singles' ? 'Singles' : 'Doubles'),
                    selected: discipline == d,
                    onSelected: (_) => setState(() => discipline = d),
                  ),
              ],
            ),
            Z.gap,
            if (rows.isEmpty)
              const EmptyCard(
                title: 'The leaderboard is waiting.',
                copy: 'Rankings appear after an eligible tournament final is approved.',
              ),
            for (final r in rows)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Panel(
                  color: r['player_id'] == widget.api.user?['id']
                      ? const Color(0xffe2f7ee)
                      : Colors.white,
                  child: Row(
                    children: [
                      Text(
                        '#${r['rank']}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          r['name'],
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${r['points']} pts',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontFeatures: [FontFeature.tabularFigures()],
                          color: Z.blue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SectionTitle('How demo points work'),
            const Text(
              'Winner 100 · finalist 60 · semifinalist 30 · other participants 10. All eligible completed events in the event-date calendar year count equally. Equal totals share a rank. Both registered doubles partners receive the full finish award.\n\nTraining matches, guest-only identities and unfinished events do not earn season points. These are demo rules, separate from academy skill levels.',
              style: TextStyle(fontSize: 12, height: 1.5, color: Z.muted),
            ),
          ],
        );
      },
    ),
  );
}

Future<bool> competitionConfirm(BuildContext context, String text) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Review before continuing'),
        content: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    ) ??
    false;

class CompetitionEventPage extends StatelessWidget {
  const CompetitionEventPage({
    super.key,
    required this.api,
    required this.eventId,
    this.teaching = false,
  });
  final NetzApi api;
  final String eventId;
  final bool teaching;
  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Draw & match scores',
    child: CompetitionLoader(
      api: api,
      teaching: teaching,
      builder: (context, data, reload) {
        final events = api
            .list(data, 'events')
            .where((e) => e['id'] == eventId);
        if (events.isEmpty) {
          return const EmptyCard(
            title: 'Event unavailable',
            copy: 'This event is no longer available to this account.',
          );
        }
        final e = events.first, ms = api.list(e, 'matches');
        Future<void> action(String name, Json body) async {
          try {
            await api.request(
              '/competition/teaching/events/$eventId/$name',
              method: 'POST',
              body: body,
            );
            await reload();
          } catch (error) {
            if (context.mounted) message(context, error.toString());
          }
        }

        return PageBody(
          children: [
            AcademyHero(
              title: e['name'],
              copy:
                  '${e['venue']} · ${e['date']}\n${e['discipline']} · Best of ${e['rules']['best_of']} games',
              art: 'batches',
              label: e['kind'].toString(),
            ),
            Z.gap,
            Tag(e['status']),
            if (teaching && e['status'] == 'draft') ...[
              Z.gap,
              ActionButton(
                'Add player or pair',
                onTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CompetitionEntryPage(
                        api: api,
                        event: e,
                        players: api.list(data, 'players'),
                      ),
                    ),
                  );
                  await reload();
                },
              ),
              Z.gap,
              ActionButton(
                'Start match draw',
                secondary: true,
                onTap: () async {
                  if (await competitionConfirm(
                    context,
                    'Lock these entries and create the match? Each side must be complete.',
                  )) {
                    await action('draw', {});
                  }
                },
              ),
            ],
            const SectionTitle('Players'),
            for (final entry in api.list(e, 'entries'))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Seed ${entry['seed']} · ${api.list(entry, 'players').map((p) => p['name']).join(' / ')}',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                    if (teaching && e['status'] == 'draft')
                      IconButton(
                        tooltip: 'Remove entry',
                        icon: const NetzIcon(Icons.close_rounded),
                        onPressed: () async {
                          if (await competitionConfirm(
                            context,
                            'Remove this entry before starting the match?',
                          )) {
                            await action('remove-entry', {
                              'entry_id': entry['id'],
                            });
                          }
                        },
                      ),
                  ],
                ),
              ),
            if (ms.isEmpty)
              const EmptyCard(
                title: 'The draw is being prepared.',
                copy: 'Add both sides, then start the draw to create a match-specific umpire link.',
              ),
            for (final round in ms.map((m) => m['round']).toSet()) ...[
              SectionTitle(
                round == ms.last['round'] ? 'Final' : 'Round $round',
              ),
              for (final m in ms.where((m) => m['round'] == round))
                CompetitionMatchCard(
                  match: m,
                  footer: teaching
                      ? Column(
                          children: [
                            if (!['final', 'bye'].contains(m['state'])) ...[
                              ActionButton(
                                'Share umpire link',
                                icon: Icons.link_rounded,
                                onTap: () async {
                                  if (!await competitionConfirm(
                                    context,
                                    'Create a link for this match? Any previous link will stop working. Anyone with the new link can score this match.',
                                  )) {
                                    return;
                                  }
                                  try {
                                    final result = Json.from(
                                      await api.request(
                                        '/competition/teaching/events/$eventId/link',
                                        method: 'POST',
                                        body: {'match_id': m['id']},
                                      ),
                                    );
                                    if (!context.mounted) return;
                                    final web =
                                            '${api.baseUrl}${result['web_path']}',
                                        app =
                                            '${api.baseUrl}${result['app_path']}';
                                    await showDialog<void>(
                                      context: context,
                                      builder: (c) => AlertDialog(
                                        title: const Text('Umpire link ready'),
                                        content: SingleChildScrollView(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const AcademyArt(
                                                'coach',
                                                size: 70,
                                              ),
                                              const Text(
                                                'Open in a browser without installing the app. Share only with your chosen umpire.',
                                              ),
                                              Z.gap,
                                              SelectableText(
                                                web,
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                ),
                                              ),
                                              Z.gap,
                                              const Text(
                                                'Localhost links need a reachable HTTPS deployment to work on other devices.',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: Z.muted,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () {
                                              Clipboard.setData(
                                                ClipboardData(text: web),
                                              );
                                              message(
                                                context,
                                                'Browser link copied',
                                              );
                                            },
                                            child: const Text('Copy web link'),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              Clipboard.setData(
                                                ClipboardData(text: app),
                                              );
                                              message(
                                                context,
                                                'App link copied',
                                              );
                                            },
                                            child: const Text('Copy app link'),
                                          ),
                                          TextButton(
                                            onPressed: () => Navigator.pop(c),
                                            child: const Text('Done'),
                                          ),
                                        ],
                                      ),
                                    );
                                  } catch (error) {
                                    if (context.mounted) {
                                      message(context, error.toString());
                                    }
                                  }
                                },
                              ),
                              TextButton(
                                onPressed: () async {
                                  if (await competitionConfirm(
                                    context,
                                    'Revoke the current umpire link?',
                                  )) {
                                    await action('revoke', {
                                      'match_id': m['id'],
                                    });
                                  }
                                },
                                child: const Text('Revoke umpire link'),
                              ),
                            ],
                            if (m['state'] == 'submitted')
                              ActionButton(
                                'Approve result',
                                onTap: () async {
                                  if (await competitionConfirm(
                                    context,
                                    'Approve ${m['team_${m['score']['winner']}']} as the winner? This locks scoring and saves the student result.',
                                  )) {
                                    await action('approve', {
                                      'match_id': m['id'],
                                      'version': m['version'],
                                    });
                                  }
                                },
                              ),
                          ],
                        )
                      : null,
                ),
            ],
          ],
        );
      },
    ),
  );
}

class CompetitionCreatePage extends StatefulWidget {
  const CompetitionCreatePage({
    super.key,
    required this.api,
    required this.data,
  });
  final NetzApi api;
  final Json data;
  @override
  State<CompetitionCreatePage> createState() => _CompetitionCreatePageState();
}

class _CompetitionCreatePageState extends State<CompetitionCreatePage>
    with SafeOperation<CompetitionCreatePage> {
  final name = TextEditingController(),
      day = TextEditingController(text: dateKey(DateTime.now()));
  String? venue;
  String kind = 'test', discipline = 'singles';
  int bestOf = 1;
  late final coachId = widget.api.user?['id'];
  @override
  void dispose() {
    name.dispose();
    day.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.api,
    builder: (context, _) =>
        widget.api.user?['id'] == coachId && widget.api.coachPrivilege('head_matches')
        ? buildForm(context)
        : const AppPage(
            title: 'Coach studio',
            child: EmptyCard(
              title: 'Access changed',
              copy: 'Return to your studio and refresh your assignments.',
            ),
          ),
  );
  Widget buildForm(BuildContext context) => AppPage(
    title: 'Create training match',
    child: PageBody(
      children: [
        const AcademyHero(
          title: 'Put practice\ninto play.',
          copy: 'Select a branch and format. Add your players next.',
          art: 'batches',
        ),
        Z.gap,
        TextField(
          controller: name,
          maxLength: 100,
          decoration: const InputDecoration(labelText: 'Match name'),
        ),
        Z.gap,
        DropdownButtonFormField<String>(
          initialValue: venue,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Academy branch'),
          items: widget.api
              .list(widget.data, 'venues')
              .map(
                (v) => DropdownMenuItem<String>(
                  value: v['id'],
                  child: Text(v['name']),
                ),
              )
              .toList(),
          onChanged: (v) => setState(() => venue = v),
        ),
        Z.gap,
        TextField(
          controller: day,
          decoration: const InputDecoration(
            labelText: 'Match date · YYYY-MM-DD',
          ),
        ),
        Z.gap,
        DropdownButtonFormField<String>(
          initialValue: kind,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Purpose'),
          items: const [
            DropdownMenuItem(value: 'test', child: Text('Academy test match')),
            DropdownMenuItem(
              value: 'trial',
              child: Text('Academy trial match'),
            ),
          ],
          onChanged: (v) => setState(() => kind = v!),
        ),
        Z.gap,
        DropdownButtonFormField<String>(
          initialValue: discipline,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Format'),
          items: const [
            DropdownMenuItem(
              value: 'singles',
              child: Text('Singles · 1 per side'),
            ),
            DropdownMenuItem(
              value: 'doubles',
              child: Text('Doubles · 2 per side'),
            ),
          ],
          onChanged: (v) => setState(() => discipline = v!),
        ),
        Z.gap,
        DropdownButtonFormField<int>(
          initialValue: bestOf,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Match length'),
          items: const [
            DropdownMenuItem(value: 1, child: Text('One game')),
            DropdownMenuItem(value: 3, child: Text('Best of three games')),
          ],
          onChanged: (v) => setState(() => bestOf = v!),
        ),
        Z.gap,
        const Text(
          '21 points · win by two · cap 30. Demo rules. Training matches do not award tournament ranking points. No court is reserved by creating an event.',
          style: TextStyle(fontSize: 11, color: Z.muted),
        ),
        Z.gap,
        ActionButton(
          busy ? 'Creating…' : 'Create match',
          onTap: busy
              ? null
              : () => perform(() async {
                  await widget.api.request(
                    '/competition/teaching/events',
                    method: 'POST',
                    body: {
                      'name': name.text,
                      'venue_id': venue,
                      'date': day.text,
                      'kind': kind,
                      'discipline': discipline,
                      'best_of': bestOf,
                      'ranked': false,
                    },
                  );
                  if (context.mounted) Navigator.pop(context);
                }),
        ),
        operationError(),
      ],
    ),
  );
}

class CompetitionEntryPage extends StatefulWidget {
  const CompetitionEntryPage({
    super.key,
    required this.api,
    required this.event,
    required this.players,
  });
  final NetzApi api;
  final Json event;
  final List<Json> players;
  @override
  State<CompetitionEntryPage> createState() => _CompetitionEntryPageState();
}

class _CompetitionEntryPageState extends State<CompetitionEntryPage>
    with SafeOperation<CompetitionEntryPage> {
  late final coachId = widget.api.user?['id'];
  final choices = <int, String>{},
      names = [TextEditingController(), TextEditingController()];
  @override
  void dispose() {
    for (final c in names) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AcademyCoachAccess(
    api: widget.api,
    coachId: coachId ?? '',
    venueId: widget.event['venue_id'],
    privilege: 'head_matches',
    child: buildForm(context),
  );
  Widget buildForm(BuildContext context) {
    final count = widget.event['discipline'] == 'singles' ? 1 : 2;
    final used = widget.api
        .list(widget.event, 'entries')
        .expand((e) => widget.api.list(e, 'players'))
        .map((p) => p['id'])
        .toSet();
    final eligible = {
      for (final p in widget.players.where(
        (p) =>
            p['venue_id'] == widget.event['venue_id'] &&
            !used.contains(p['id']),
      ))
        p['id']: p,
    }.values;
    return AppPage(
      title: count == 1 ? 'Add player' : 'Add doubles pair',
      child: PageBody(
        children: [
          const AcademyHero(
            title: 'Build your\nside of the court.',
            copy:
                'Choose registered students to link scores to their accounts.',
            art: 'batches',
          ),
          Z.gap,
          for (var i = 0; i < count; i++) ...[
            DropdownButtonFormField<String>(
              initialValue: choices[i] ?? 'guest',
              isExpanded: true,
              decoration: InputDecoration(labelText: 'Player ${i + 1}'),
              items: [
                const DropdownMenuItem(
                  value: 'guest',
                  child: Text('Add guest by name'),
                ),
                for (final p in eligible)
                  DropdownMenuItem<String>(
                    value: p['id'],
                    child: Text(p['name']),
                  ),
              ],
              onChanged: (v) => setState(() => choices[i] = v!),
            ),
            Z.gap,
            if ((choices[i] ?? 'guest') == 'guest') ...[
              TextField(
                controller: names[i],
                maxLength: 60,
                decoration: InputDecoration(
                  labelText: 'Guest ${i + 1} display name',
                ),
              ),
              Z.gap,
            ],
          ],
          const Text(
            'Guests keep event records only. Names do not automatically link to student accounts or season rankings.',
            style: TextStyle(fontSize: 11, color: Z.muted),
          ),
          Z.gap,
          ActionButton(
            busy ? 'Adding…' : 'Add entry',
            onTap: busy
                ? null
                : () => perform(() async {
                    await widget.api.request(
                      '/competition/teaching/events/${widget.event['id']}/entries',
                      method: 'POST',
                      body: {
                        'players': [
                          for (var i = 0; i < count; i++)
                            (choices[i] ?? 'guest') == 'guest'
                                ? {'name': names[i].text}
                                : {'user_id': choices[i]},
                        ],
                      },
                    );
                    if (context.mounted) Navigator.pop(context);
                  }),
          ),
          operationError(),
        ],
      ),
    );
  }
}

class CompetitionUmpirePage extends StatefulWidget {
  const CompetitionUmpirePage({
    super.key,
    required this.api,
    this.initial = '',
  });
  final NetzApi api;
  final String initial;
  @override
  State<CompetitionUmpirePage> createState() => _CompetitionUmpirePageState();
}

class _CompetitionUmpirePageState extends State<CompetitionUmpirePage> {
  final input = TextEditingController();
  String token = '', error = '';
  Json? data, pending;
  bool busy = false;
  Timer? poll;
  @override
  void initState() {
    super.initState();
    input.text = widget.initial;
    if (widget.initial.isNotEmpty) open();
    poll = Timer.periodic(const Duration(seconds: 5), (_) {
      if (token.isNotEmpty && !busy && pending == null) load();
    });
  }

  @override
  void dispose() {
    input.dispose();
    poll?.cancel();
    super.dispose();
  }

  void open() {
    if (busy) return;
    final raw = input.text.trim();
    final fragment = Uri.tryParse(raw)?.fragment ?? '';
    final candidate = fragment.isNotEmpty
        ? fragment.replaceFirst(RegExp(r'^umpire='), '')
        : raw;
    if (!RegExp(r'^[A-Za-z0-9_-]{43}$').hasMatch(candidate)) {
      setState(
        () =>
            error = 'Paste the complete umpire link shared by your organiser.',
      );
      return;
    }
    token = candidate;
    data = null;
    pending = null;
    load();
  }

  Future<void> load() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final value = Json.from(
        await widget.api.request(
          '/competition/umpire/view',
          method: 'POST',
          body: {'token': token},
        ),
      );
      if (mounted) {
        setState(() {
          data = value;
          error = '';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e.toString();
          if (e is ApiFailure && e.status == 403) data = null;
        });
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> score(String action) async {
    if (busy || data == null) return;
    pending ??= {
      'token': token,
      'version': data!['version'],
      'action': action,
      'request_id': widget.api.requestKey(),
    };
    setState(() => busy = true);
    try {
      final value = Json.from(
        await widget.api.request(
          '/competition/umpire/score',
          method: 'POST',
          body: pending,
        ),
      );
      if (mounted) {
        setState(() {
          data = value;
          pending = null;
          error = '';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e.toString();
          if (e is ApiFailure && e.status != 0) {
            pending = null;
            if (e.status == 403) data = null;
          }
        });
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Umpire scoreboard',
    child: PageBody(
      children: [
        const AcademyHero(
          title: 'Every point.\nIn your hands.',
          copy: 'Match-specific scoring. No sign-in needed.',
          art: 'coach',
          label: 'SHARED UMPIRE ACCESS',
        ),
        Z.gap,
        if (data == null) ...[
          TextField(
            controller: input,
            decoration: const InputDecoration(labelText: 'Paste umpire link'),
            maxLines: 2,
          ),
          Z.gap,
          ActionButton(
            busy ? 'Opening…' : 'Open match',
            onTap: busy ? null : open,
          ),
        ],
        if (error.isNotEmpty) ...[
          Z.gap,
          Text(error, style: const TextStyle(color: Z.muted)),
          Z.gap,
        ],
        if (data != null) ...[
          CompetitionScoreboard(match: data!),
          Text(
            'Best of ${data!['rules']['best_of']} · ${data!['rules']['target']} points · win by two · cap ${data!['rules']['cap']}',
            style: const TextStyle(fontSize: 12, color: Z.muted),
          ),
          Z.gap,
          Row(
            children: [
              for (final side in ['a', 'b'])
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: side == 'a' ? 6 : 0,
                      left: side == 'b' ? 6 : 0,
                    ),
                    child: ActionButton(
                      '+1 · Side ${side.toUpperCase()}',
                      onTap:
                          busy ||
                              pending != null ||
                              !['ready', 'live'].contains(data!['state'])
                          ? null
                          : () => score(side),
                    ),
                  ),
                ),
            ],
          ),
          Z.gap,
          ActionButton(
            'Undo last point',
            secondary: true,
            onTap:
                busy ||
                    pending != null ||
                    !['live', 'submitted'].contains(data!['state'])
                ? null
                : () => score('undo'),
          ),
          Z.gap,
          if (data!['state'] == 'submitted')
            const Text(
              'Match complete · awaiting organiser approval. Undo is available until approval.',
              style: TextStyle(fontSize: 12, color: Z.muted),
            ),
          if (pending != null)
            ActionButton(
              'Retry pending point',
              onTap: busy ? null : () => score(pending!['action']),
            ),
          Z.gap,
          ActionButton(
            'Refresh saved score',
            secondary: true,
            onTap: busy
                ? null
                : () {
                    pending = null;
                    load();
                  },
          ),
          Z.gap,
          Text(
            'Server version ${data!['version']} · online scoring only. Wait for each point to save. The organiser can revoke this link.',
            style: const TextStyle(fontSize: 11, color: Z.muted),
          ),
        ],
      ],
    ),
  );
}

class CompetitionScoreboard extends StatelessWidget {
  const CompetitionScoreboard({super.key, required this.match});
  final Json match;
  @override
  Widget build(BuildContext context) {
    final games = match['score']['games'] as List, current = games.last as List;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(match['event'], style: Theme.of(context).textTheme.titleMedium),
        Z.small,
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [Tag(match['state']), Tag(match['discipline'])],
        ),
        Z.gap,
        Container(
          padding: const EdgeInsets.all(MobileSize.panelPadding),
          decoration: BoxDecoration(
            color: const Color(0xff111827),
            borderRadius: BorderRadius.circular(MobileSize.cardRadius),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, side) in ['a', 'b'].indexed)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Column(
                      children: [
                        Text(
                          'Side ${side.toUpperCase()}',
                          style: const TextStyle(
                            color: Color(0xffbac8df),
                            fontSize: 11,
                          ),
                        ),
                        Z.small,
                        Text(
                          match['team_$side'],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Z.small,
                        Text(
                          '${current[i]}',
                          style: const TextStyle(
                            color: Color(0xffd5fa7b),
                            fontSize: 48,
                            height: 1.1,
                            fontWeight: FontWeight.w600,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        Z.gap,
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final (i, g) in games.indexed)
              Tag('G${i + 1}  ${g[0]} – ${g[1]}'),
          ],
        ),
        Z.small,
        Text(
          match['slot'] == null
              ? '${match['venue']} · no court reserved'
              : '${match['slot']['date']} · ${timeLabel(match['slot']['hour'])} IST · Court ${match['slot']['court']}',
          style: const TextStyle(fontSize: 11, color: Z.muted),
        ),
        Z.gap,
      ],
    );
  }
}

part of 'connected.dart';

class GamesView extends StatefulWidget {
  const GamesView({super.key, required this.api});
  final NetzApi api;
  @override
  State<GamesView> createState() => _GamesViewState();
}

class _GamesViewState extends State<GamesView> {
  String filter = 'Nearby', skill = 'All levels';
  @override
  Widget build(BuildContext viewContext) {
    final games = widget.api.games
        .where(
          (g) =>
              (skill == 'All levels' || g['skill'] == skill) &&
              (filter == 'Nearby' ||
                  filter == 'Hosted' && g['is_host'] == true ||
                  filter == 'My games' && g['membership'] != null),
        )
        .toList();
    return PageBody(
      children: [
        const GamesArtHeader(),
        Z.gap,
        GamesHostAction(onTap: () => push(context, HostPage(api: widget.api))),
        Z.gap,
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final f in ['Nearby', 'My games', 'Hosted'])
              ChoiceChip(
                label: Text(f),
                selected: filter == f,
                onSelected: (_) => setState(() => filter = f),
              ),
          ],
        ),
        Z.gap,
        DropdownButtonFormField<String>(
          initialValue: skill,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Playing level · Bengaluru demo',
          ),
          items: [
            'All levels',
            'Beginner',
            'Intermediate',
            'Advanced',
          ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
          onChanged: (s) => setState(() => skill = s!),
        ),
        Z.gap,
        for (final game in games) GameCard(api: widget.api, game: game),
        if (games.isEmpty) const GamesEmptyState(),
        const PreviewLabel(),
      ],
    );
  }
}

class GameCard extends StatelessWidget {
  const GameCard({super.key, required this.api, required this.game});
  final NetzApi api;
  final Json game;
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
              Tag(game['skill']),
              Tag(
                game['closed'] == 1
                    ? 'Closed'
                    : '${game['capacity'] - game['players']} places left',
              ),
            ],
          ),
          Z.gap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EventDate(game['date'].toString()),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      game['title'],
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Z.small,
                    Text(
                      game['venue'],
                      style: const TextStyle(fontSize: 12, color: Z.muted),
                    ),
                    Text(
                      timeLabel(game['hour']),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Z.blue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Z.small,
          Text(
            'Hosted by ${game['host']} · ${game['players']}/${game['capacity']} players',
            style: const TextStyle(fontSize: 11),
          ),
          Z.gap,
          ActionButton(
            game['is_host'] == true
                ? 'Manage your game'
                : game['membership'] == 'accepted'
                ? 'Open your game'
                : game['membership'] == 'pending'
                ? 'Request pending'
                : 'View game',
            onTap: () => push(context, GamePage(api: api, gameId: game['id'])),
          ),
        ],
      ),
    ),
  );
}

class HostPage extends StatefulWidget {
  const HostPage({super.key, required this.api});
  final NetzApi api;
  @override
  State<HostPage> createState() => _HostPageState();
}

class _HostPageState extends State<HostPage> with SafeOperation<HostPage> {
  final title = TextEditingController(text: 'Evening doubles');
  late String venue = widget.api.venues.isEmpty
      ? ''
      : widget.api.venues.first['id'];
  String day = tomorrow(), skill = 'All levels';
  int hour = 19, capacity = 4;
  late String key = widget.api.requestKey();
  @override
  void dispose() {
    title.dispose();
    super.dispose();
  }

  void changed() => key = widget.api.requestKey();
  @override
  Widget build(BuildContext viewContext) => AppPage(
    title: 'Bring a game together',
    child: PageBody(
      children: [
        const GamesArtHeader(hosting: true),
        Z.gap,
        TextField(
          controller: title,
          maxLength: 80,
          decoration: const InputDecoration(labelText: 'Game title'),
          onChanged: (_) => changed(),
        ),
        Z.gap,
        DropdownButtonFormField<String>(
          initialValue: venue.isEmpty ? null : venue,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Proposed venue'),
          items: widget.api.venues
              .map(
                (v) => DropdownMenuItem<String>(
                  value: v['id'],
                  child: Text(v['name'], style: const TextStyle(fontSize: 12)),
                ),
              )
              .toList(),
          onChanged: busy
              ? null
              : (v) => setState(() {
                  venue = v!;
                  changed();
                }),
        ),
        Z.gap,
        OutlinedButton.icon(
          onPressed: busy
              ? null
              : () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.parse(day),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 89)),
                  );
                  if (date != null) {
                    setState(() {
                      day = dateKey(date);
                      changed();
                    });
                  }
                },
          icon: const NetzIcon(Icons.calendar_month),
          label: Text(day),
        ),
        Z.gap,
        DropdownButtonFormField<int>(
          initialValue: hour,
          decoration: const InputDecoration(labelText: 'Start time'),
          items: [
            for (var h = 6; h <= 21; h++)
              DropdownMenuItem(value: h, child: Text(timeLabel(h))),
          ],
          onChanged: busy
              ? null
              : (h) => setState(() {
                  hour = h!;
                  changed();
                }),
        ),
        Z.gap,
        DropdownButtonFormField<int>(
          initialValue: capacity,
          decoration: const InputDecoration(
            labelText: 'Total players, including you',
          ),
          items: [
            for (var n = 2; n <= 12; n++)
              DropdownMenuItem(value: n, child: Text('$n players')),
          ],
          onChanged: busy
              ? null
              : (n) => setState(() {
                  capacity = n!;
                  changed();
                }),
        ),
        Z.gap,
        DropdownButtonFormField<String>(
          initialValue: skill,
          decoration: const InputDecoration(labelText: 'Playing level'),
          items: [
            'All levels',
            'Beginner',
            'Intermediate',
            'Advanced',
          ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
          onChanged: busy
              ? null
              : (s) => setState(() {
                  skill = s!;
                  changed();
                }),
        ),
        Z.gap,
        const EmptyCard(
          title: 'A game is not a court reservation.',
          copy: 'This creates a public game. You approve join requests. Book the court separately; there are no participant payments in this edition.',
        ),
        operationError(),
        Z.gap,
        ActionButton(
          busy ? 'Creating game…' : 'Create public game',
          onTap: busy || venue.isEmpty
              ? null
              : () => perform(() async {
                  if (!await signedIn(context, widget.api) || !mounted) return;
                  final result = await widget.api.request(
                    '/games',
                    method: 'POST',
                    key: key,
                    body: {
                      'title': title.text,
                      'venue_id': venue,
                      'date': day,
                      'hour': hour,
                      'capacity': capacity,
                      'skill': skill,
                    },
                  );
                  await widget.api.refresh();
                  if (mounted) {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            GamePage(api: widget.api, gameId: result['id']),
                      ),
                    );
                  }
                }),
        ),
      ],
    ),
  );
}

class GamePage extends StatefulWidget {
  const GamePage({super.key, required this.api, required this.gameId});
  final NetzApi api;
  final String gameId;
  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> with SafeOperation<GamePage> {
  List<Json> members = [], messages = [];
  final text = TextEditingController();
  Timer? timer;
  bool loading = false;
  String? viewer;
  Json? get game =>
      widget.api.games.where((g) => g['id'] == widget.gameId).firstOrNull;
  bool get accepted =>
      widget.api.user != null && game?['membership'] == 'accepted';
  @override
  void initState() {
    super.initState();
    load();
    timer = Timer.periodic(const Duration(seconds: 5), (_) => load());
  }

  @override
  void dispose() {
    timer?.cancel();
    text.dispose();
    super.dispose();
  }

  Future<void> load() async {
    if (loading) return;
    final actor = widget.api.user?['id'] as String?;
    if (!accepted) {
      if (mounted) {
        setState(() {
          members = [];
          messages = [];
          viewer = null;
        });
      }
      return;
    }
    loading = true;
    try {
      final people = await widget.api.request(
        '/games/${widget.gameId}/members',
      );
      final conversation = await widget.api.request(
        '/games/${widget.gameId}/messages',
      );
      if (mounted && widget.api.user?['id'] == actor && accepted) {
        setState(() {
          members = (people as List).map((p) => Json.from(p)).toList();
          messages = (conversation as List).map((m) => Json.from(m)).toList();
          viewer = actor;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          members = [];
          messages = [];
          viewer = null;
          error = e.toString();
        });
      }
    } finally {
      loading = false;
    }
  }

  Future<void> command(String action, [Json? body]) => perform(() async {
    if (!await signedIn(context, widget.api) || !mounted) return;
    await widget.api.request(
      '/games/${widget.gameId}/$action',
      method: 'POST',
      body: body ?? {},
    );
    await widget.api.refresh();
    await load();
  });
  @override
  Widget build(BuildContext viewContext) => ListenableBuilder(
    listenable: widget.api,
    builder: (viewContext, _) {
      final g = game;
      if (g == null) {
        return const AppPage(
          title: 'Game unavailable',
          child: PageBody(
            children: [
              EmptyCard(
                title: 'This game could not be found.',
                copy: 'Return to Games and refresh.',
              ),
            ],
          ),
        );
      }
      final host = g['is_host'] == true && widget.api.user != null;
      final canRead = accepted && viewer == widget.api.user?['id'];
      return AppPage(
        title: host ? 'Your hosted game' : 'Play together',
        actions: [
          IconButton(
            tooltip: 'Refresh conversation',
            onPressed: load,
            icon: const NetzIcon(Icons.refresh),
          ),
        ],
        child: PageBody(
          children: [
            Wrap(
              spacing: 8,
              children: [
                Tag(g['skill']),
                Tag(
                  g['closed'] == 1
                      ? 'Closed'
                      : '${g['capacity'] - g['players']} places left',
                ),
              ],
            ),
            Z.gap,
            Text(g['title'], style: Theme.of(context).textTheme.headlineMedium),
            Z.small,
            Text(
              '${g['venue']}\n${g['date']} · ${timeLabel(g['hour'])}',
              style: const TextStyle(color: Z.muted),
            ),
            Z.gap,
            const EmptyCard(
              title: 'Court not linked',
              copy: 'The host must arrange a court separately. Creating or joining this game does not reserve a court.',
            ),
            Z.gap,
            if (!accepted)
              ActionButton(
                g['membership'] == 'pending'
                    ? 'Waiting for host approval'
                    : 'Request to join',
                onTap:
                    busy ||
                        g['closed'] == 1 ||
                        g['membership'] == 'pending' ||
                        g['players'] >= g['capacity']
                    ? null
                    : () => command('join'),
              ),
            if (host) ...[
              ActionButton(
                g['closed'] == 1 ? 'Reopen game' : 'Close joining',
                secondary: true,
                onTap: busy
                    ? null
                    : () => command('close', {'closed': g['closed'] != 1}),
              ),
              const SectionTitle('Join requests'),
              if (canRead && members.every((m) => m['status'] != 'pending'))
                const Text(
                  'No pending requests.',
                  style: TextStyle(color: Z.muted),
                ),
              if (canRead)
                for (final m in members.where((m) => m['status'] == 'pending'))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(m['name']),
                    trailing: TextButton(
                      onPressed: busy
                          ? null
                          : () => command('accept', {'user_id': m['id']}),
                      child: const Text('Accept'),
                    ),
                  ),
            ],
            if (accepted) ...[
              const SectionTitle('Your playing circle'),
              if (canRead)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final m in members.where(
                      (m) => m['status'] == 'accepted',
                    ))
                      Tag(m['name']),
                  ],
                ),
              const SectionTitle('Participant conversation'),
              const Text(
                'Only accepted players can read and post here. Please keep personal contact details private.',
                style: TextStyle(fontSize: 11, color: Z.muted),
              ),
              Z.gap,
              if (canRead)
                for (final m in messages)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Panel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m['name'],
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Z.blue,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(m['text'], style: const TextStyle(fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
              TextField(
                controller: text,
                maxLength: 1000,
                minLines: 1,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Say hello to your playing circle…',
                ),
              ),
              ActionButton(
                busy ? 'Sending…' : 'Send message',
                icon: Icons.send_rounded,
                onTap: busy
                    ? null
                    : () => perform(() async {
                        await widget.api.request(
                          '/games/${widget.gameId}/messages',
                          method: 'POST',
                          body: {'text': text.text},
                        );
                        text.clear();
                        await load();
                      }),
              ),
              if (!host)
                TextButton(
                  onPressed: busy ? null : () => command('leave'),
                  child: const Text('Leave game'),
                ),
            ],
            operationError(),
            const PreviewLabel(),
          ],
        ),
      );
    },
  );
}

class TournamentView extends StatelessWidget {
  const TournamentView({super.key, required this.api});
  final NetzApi api;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: api,
    builder: (context, _) => PageBody(
      children: [
        const MatchCentreHeader(),
        Z.gap,
        MatchCentreAction(
          title: 'Tournaments & rankings',
          copy: 'Draws, match scores and your season',
          asset: 'assets/match-trophy-3d.png',
          color: const Color(0xfffff3d7),
          onTap: () => push(context, CompetitionHub(api: api)),
        ),
        Z.gap,
        MatchCentreAction(
          title: 'Open umpire link',
          copy: 'Have a match link? Open it here.',
          asset: 'assets/match-umpire-3d.png',
          color: const Color(0xffeeeaff),
          onTap: () => push(context, CompetitionUmpirePage(api: api)),
        ),
        Z.gap,
        for (final m in api.matches) ScoreCard(api: api, match: m),
        const SectionTitle('Next on court'),
        for (final t in api.tournaments)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          const SizedBox(
                            width: 62,
                            height: 62,
                            child: HomeArt('assets/match-trophy-3d.png'),
                          ),
                          const SizedBox(height: 6),
                          EventDate(t['date'].toString()),
                        ],
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'UPCOMING · DEMO EVENT',
                              style: TextStyle(
                                fontSize: 9,
                                color: Z.blue,
                                letterSpacing: 1,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Z.small,
                            Text(
                              t['name'],
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 5),
                            Text(
                              t['venue'],
                              style: const TextStyle(
                                fontSize: 12,
                                color: Z.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Z.small,
                  Text(t['description'], style: const TextStyle(fontSize: 11)),
                  Z.gap,
                  ActionButton(
                    'Register interest',
                    onTap: () async {
                      if (!await signedIn(context, api) || !context.mounted) {
                        return;
                      }
                      try {
                        await api.request(
                          '/tournaments/${t['id']}/entries',
                          method: 'POST',
                          body: {},
                        );
                        if (context.mounted) {
                          message(
                            context,
                            'Interest registered. No fee or tournament entry confirmed.',
                          );
                        }
                      } catch (e) {
                        if (context.mounted) message(context, e.toString());
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        const Text(
          'This showcase uses single-game demo scores. Open Tournaments & rankings for connected brackets, approved results and demo season points.',
          style: TextStyle(fontSize: 11, color: Z.muted),
        ),
        const PreviewLabel(),
      ],
    ),
  );
}

class ScoreCard extends StatefulWidget {
  const ScoreCard({super.key, required this.api, required this.match});
  final NetzApi api;
  final Json match;
  @override
  State<ScoreCard> createState() => _ScoreCardState();
}

class _ScoreCardState extends State<ScoreCard> with SafeOperation<ScoreCard> {
  Future<void> score(String action) => perform(() async {
    await widget.api.request(
      '/matches/${widget.match['id']}/score',
      method: 'POST',
      body: {'action': action, 'version': widget.match['version']},
    );
    await widget.api.refresh();
  });
  Widget team(String side) {
    final m = widget.match;
    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'Side ${side.toUpperCase()}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(height: 8),
        AnimatedSwitcher(
          duration: NetzMotion.duration(context, 240),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: .88, end: 1).animate(animation),
              child: child,
            ),
          ),
          child: Text(
            '${m['score_$side']}',
            key: ValueKey('$side-${m['score_$side']}'),
            style: const TextStyle(
              fontSize: 52,
              height: 1.12,
              letterSpacing: -1,
              fontWeight: FontWeight.w600,
              fontFeatures: [FontFeature.tabularFigures()],
              color: Color(0xffb9f287),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          m['team_$side'],
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext viewContext) {
    final m = widget.match;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xff111827),
          borderRadius: BorderRadius.circular(MobileSize.cardRadius),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xffb9f287),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    m['status'] == 'live'
                        ? 'Live score · demo'
                        : 'Demo game completed',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(
                  width: 42,
                  height: 42,
                  child: HomeArt('assets/match-live-3d.png'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: team('a')),
                const Padding(
                  padding: EdgeInsets.only(top: 55, left: 8, right: 8),
                  child: Text(
                    ':',
                    style: TextStyle(fontSize: 28, color: Color(0xff91a9cb)),
                  ),
                ),
                Expanded(child: team('b')),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(color: Color(0xff375475), height: 1),
            const SizedBox(height: 12),
            const Row(
              children: [
                NetzIcon(
                  Icons.sensors_rounded,
                  size: 16,
                  color: Color(0xffb9f287),
                ),
                SizedBox(width: 7),
                Expanded(
                  child: Text(
                    'Courtside scoring',
                    style: TextStyle(fontSize: 11, color: Color(0xffc7d3e6)),
                  ),
                ),
                Text(
                  'Single game',
                  style: TextStyle(fontSize: 10, color: Color(0xffc7d3e6)),
                ),
              ],
            ),
            if (widget.api.has('umpire', m['id'])) ...[
              Z.gap,
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final side in ['a', 'b'])
                    FilledButton(
                      onPressed: busy ? null : () => score(side),
                      child: Text('+1 ${side.toUpperCase()}'),
                    ),
                  OutlinedButton(
                    onPressed: busy ? null : () => score('undo'),
                    child: const Text(
                      'Undo',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
              const Text(
                'Assigned umpire controls · server checks each update',
                style: TextStyle(fontSize: 10, color: Color(0xffc2b5ff)),
              ),
            ],
            operationError(),
          ],
        ),
      ),
    );
  }
}

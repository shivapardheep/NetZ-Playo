part of 'prototype.dart';

class HostedGame {
  const HostedGame({
    required this.id,
    required this.title,
    required this.venue,
    required this.area,
    required this.host,
    required this.time,
    required this.skill,
    required this.players,
    required this.capacity,
    required this.courtConfirmed,
    required this.distance,
    this.owned = false,
  });
  final String id, title, venue, area, host, time, skill;
  final int players, capacity;
  final bool courtConfirmed, owned;
  final double distance;
  double distanceFrom(String location) => location == 'HSR Layout'
      ? distance
      : area == location
      ? .8
      : location == 'Whitefield'
      ? 8.5
      : 3.8;
}

const sampleGames = [
  HostedGame(
    id: 'g1',
    title: 'After-work doubles',
    venue: 'Smash Arena',
    area: 'HSR Layout',
    host: 'Alex',
    time: 'Tomorrow · 7:00–8:00 PM',
    skill: 'Intermediate',
    players: 3,
    capacity: 4,
    courtConfirmed: true,
    distance: 1.2,
  ),
  HostedGame(
    id: 'g2',
    title: 'Easy Sunday rallies',
    venue: 'Net Z Sports Hub',
    area: 'Koramangala',
    host: 'Meera',
    time: 'Sunday · 8:00–10:00 AM',
    skill: 'Beginner',
    players: 2,
    capacity: 6,
    courtConfirmed: true,
    distance: 3.4,
  ),
  HostedGame(
    id: 'g3',
    title: 'Morning smash club',
    venue: 'PlayPoint Badminton',
    area: 'Whitefield',
    host: 'Dev',
    time: 'Friday · 6:00–7:00 AM',
    skill: 'Advanced',
    players: 3,
    capacity: 4,
    courtConfirmed: false,
    distance: 8.2,
  ),
  HostedGame(
    id: 'g4',
    title: 'Friendly evening rally',
    venue: 'Smash Arena',
    area: 'HSR Layout',
    host: 'Priya',
    time: 'Tomorrow · 6:00–7:00 PM',
    skill: 'Beginner',
    players: 4,
    capacity: 4,
    courtConfirmed: true,
    distance: 1.2,
  ),
];

extension _GameDiscovery on _PrototypeState {
  Widget suggestedVenues() => SizedBox(
    height: 234 + (MediaQuery.textScalerOf(context).scale(14) - 14) * 9,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: venueFixtures.length,
      separatorBuilder: (_, _) => const SizedBox(width: 12),
      itemBuilder: (context, i) {
        final venue = venueFixtures[i];
        return SizedBox(
          width: 222,
          child: Panel(
            padding: 10,
            onTap: () {
              update(() => selectedVenue = venue[0]);
              go('venue');
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(17),
                  child: Stack(
                    children: [
                      Image.asset(
                        'assets/court.png',
                        height: 96,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                      Positioned(
                        left: 8,
                        bottom: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Z.ink.withValues(alpha: .75),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${[1.2, 3.4, 8.2][i]} km · sample',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Z.small,
                Text(venue[0], style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(venue[1], style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const NetzIcon(
                      Icons.star_rounded,
                      color: Color(0xffec9b1b),
                      size: 17,
                    ),
                    Text(
                      ' ${venue[3]}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'From ₹${venue[4]}/hr',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Z.violet,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'View courts & book →',
                  style: TextStyle(
                    color: Z.blue,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );

  Widget games() {
    final list = gameView == 'Nearby'
        ? nearbyGames
        : allGames
              .where(
                (g) => gameView == 'Hosted'
                    ? g.owned
                    : acceptedGames.contains(g.id) ||
                          requestedGames.contains(g.id),
              )
              .toList();
    return body([
      pageTitle(
        'Find your game',
        'Nearby courts. New playmates. More badminton.',
        backButton: false,
      ),
      Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              initialValue: gameArea,
              decoration: const InputDecoration(
                prefixIcon: NetzIcon(
                  Icons.location_on_outlined,
                  color: Z.violet,
                ),
                labelText: 'Search around · sample location',
              ),
              items: [
                'HSR Layout',
                'Koramangala',
                'Whitefield',
              ].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
              onChanged: (v) => update(() => gameArea = v!),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filledTonal(
            tooltip: 'Host a game',
            onPressed: () => go('host'),
            icon: const NetzIcon(Icons.add),
          ),
        ],
      ),
      Z.gap,
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: ['Nearby', 'My games', 'Hosted']
              .map(
                (v) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(v),
                    selected: gameView == v,
                    onSelected: (_) => update(() => gameView = v),
                  ),
                ),
              )
              .toList(),
        ),
      ),
      if (gameView == 'Nearby') ...[
        Z.small,
        Wrap(
          spacing: 8,
          children: [
            for (final km in [2.0, 5.0, 10.0])
              ChoiceChip(
                label: Text('${km.toInt()} km'),
                selected: gameRadius == km,
                onSelected: (_) => update(() => gameRadius = km),
              ),
          ],
        ),
        Z.small,
        DropdownButtonFormField<String>(
          initialValue: gameSkill,
          decoration: const InputDecoration(
            labelText: 'Playing level',
            prefixIcon: NetzIcon(Icons.bar_chart_rounded),
          ),
          items: [
            'All levels',
            'Beginner',
            'Intermediate',
            'Advanced',
          ].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
          onChanged: (v) => update(() => gameSkill = v!),
        ),
      ],
      SectionTitle(
        gameView == 'Nearby'
            ? 'Hosted games near you'
            : gameView == 'Hosted'
            ? 'Games you host'
            : 'Your game circle',
      ),
      if (list.isEmpty)
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FeatureIcon(Icons.groups_outlined),
              Z.gap,
              Text(
                gameView == 'Nearby'
                    ? 'No games match these filters.'
                    : 'No games here yet.',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Z.small,
              const Text(
                'Explore nearby games or bring players together by hosting your own.',
                style: TextStyle(color: Z.muted),
              ),
              Z.gap,
              ActionButton(
                gameView == 'Nearby' ? 'Reset filters' : 'Explore nearby games',
                onTap: () => update(() {
                  gameView = 'Nearby';
                  gameRadius = 10;
                  gameSkill = 'All levels';
                }),
              ),
            ],
          ),
        ),
      ...list.map(gameCard),
      Z.gap,
      ActionButton(
        'Host a game',
        onTap: () => go('host'),
        icon: Icons.add_rounded,
      ),
      previewNote(
        'Sample games and approximate demo distances, not your GPS location. Requests need host approval; seats are confirmed participants, not pending requests.',
      ),
    ]);
  }

  Widget gameCard(HostedGame game) {
    final left = seatsLeft(game);
    final accepted = acceptedGames.contains(game.id);
    final pending = requestedGames.contains(game.id);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Panel(
        onTap: () => openGame(game),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: Image.asset(
                    'assets/court.png',
                    width: 68,
                    height: 68,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        game.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${game.venue}\n${game.area} · ${game.distanceFrom(gameArea).toStringAsFixed(1)} km',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Z.gap,
            Row(
              children: [
                const NetzIcon(
                  Icons.groups_outlined,
                  color: Z.violet,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${game.capacity - left}/${game.capacity} players',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        'Hosted by ${game.host}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Tag(
                  accepted
                      ? 'You’re in'
                      : pending
                      ? 'Request pending'
                      : left == 0
                      ? 'Full'
                      : left == 1
                      ? '1 seat left'
                      : '$left seats left',
                  color: accepted
                      ? Z.green
                      : pending
                      ? Z.violet
                      : left == 0
                      ? Z.muted
                      : Z.green,
                ),
              ],
            ),
            Z.small,
            Text(
              game.time,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
            ),
            Z.small,
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                Tag(game.skill),
                const Tag('Doubles', color: Z.blue),
                Tag(
                  game.courtConfirmed
                      ? 'Court confirmed · demo'
                      : 'Court unconfirmed',
                  color: game.courtConfirmed
                      ? Z.green
                      : const Color(0xff946400),
                ),
              ],
            ),
            Z.gap,
            ActionButton(
              accepted
                  ? 'View your game'
                  : pending
                  ? 'View request'
                  : left == 0
                  ? 'View full game'
                  : 'View game & join',
              secondary: left == 0,
              onTap: () => openGame(game),
            ),
          ],
        ),
      ),
    );
  }

  Widget game() {
    final g = selectedGame;
    final left = seatsLeft(g);
    final pending = requestedGames.contains(g.id);
    return body([
      pageTitle(g.title, '${g.skill} · Doubles · ${g.time}'),
      ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Image.asset(
          'assets/court.png',
          height: 185,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      ),
      Z.gap,
      Text(g.venue, style: Theme.of(context).textTheme.titleLarge),
      Z.small,
      Text(
        '${g.area} · ${g.distanceFrom(gameArea).toStringAsFixed(1)} km from $gameArea (demo)',
        style: const TextStyle(color: Z.muted),
      ),
      Z.gap,
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          Tag('${g.capacity - left}/${g.capacity} players'),
          Tag(
            left == 0
                ? 'Full'
                : left == 1
                ? '1 seat left'
                : '$left seats left',
            color: left == 0 ? Z.muted : Z.green,
          ),
          Tag(
            g.courtConfirmed
                ? 'Court confirmed · demo'
                : 'Court not yet confirmed',
            color: g.courtConfirmed ? Z.green : const Color(0xff946400),
          ),
        ],
      ),
      const SectionTitle('A good game, without the pressure'),
      const Text(
        'Bring non-marking shoes and a friendly spirit. We’ll rotate partners and keep it fun.',
      ),
      Z.gap,
      InfoRow(
        'Hosted by ${g.host}',
        'Display names only · no contact details shared',
        icon: Icons.person_outline,
      ),
      if (pending) ...[
        const InfoRow(
          'Waiting for host approval',
          'Your request does not reserve a seat. Private game chat unlocks after acceptance.',
          icon: Icons.schedule,
          color: Z.violet,
        ),
        ActionButton(
          'Withdraw request',
          secondary: true,
          onTap: () => update(() => requestedGames.remove(g.id)),
        ),
        Z.gap,
        TextButton(
          onPressed: acceptDemoRequest,
          child: const Text('Prototype only: simulate host acceptance'),
        ),
      ] else
        ActionButton(
          joined
              ? 'Open private game chat'
              : left == 0
              ? 'Game full'
              : 'Request to join',
          onTap: joined
              ? () => go('chat')
              : left == 0
              ? null
              : requestGame,
        ),
      if (joined && !g.owned) ...[
        Z.gap,
        ActionButton(
          'Leave sample game',
          secondary: true,
          onTap: () {
            update(() => joined = false);
            go('games');
          },
        ),
      ],
      previewNote(
        'Local design simulation. No request is transmitted. Production must enforce host approval and capacity atomically; joining never books a court.',
      ),
    ]);
  }
}

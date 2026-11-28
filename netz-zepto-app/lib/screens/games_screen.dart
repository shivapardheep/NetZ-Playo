import 'package:flutter/material.dart';
import '../data/fixtures.dart';
import '../theme/nz_theme.dart';
import '../widgets/game_card.dart';

class GamesScreen extends StatefulWidget {
  const GamesScreen({super.key});

  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen>
    with SingleTickerProviderStateMixin {
  late final _tabController = TabController(length: 3, vsync: this);

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NZ.bg,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          _buildAppBar(),
          _buildTabBar(),
        ],
        body: TabBarView(
          controller: _tabController,
          children: const [
            _NearbyTab(),
            _MyGamesTab(),
            _HostedTab(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        backgroundColor: NZ.blue,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Host a game',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  SliverAppBar _buildAppBar() {
    return const SliverAppBar(
      floating: true,
      snap: true,
      backgroundColor: NZ.bg,
      surfaceTintColor: Colors.transparent,
      title: Text(
        'Games',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: NZ.text,
        ),
      ),
      actions: [
        Padding(
          padding: EdgeInsets.only(right: NZ.base),
          child: Row(
            children: [
              Icon(Icons.location_on_rounded, size: 14, color: NZ.sub),
              SizedBox(width: 3),
              Text(
                'Rajaji Nagar',
                style: TextStyle(fontSize: 13, color: NZ.sub),
              ),
            ],
          ),
        ),
      ],
    );
  }

  SliverPersistentHeader _buildTabBar() {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _TabBarDelegate(
        TabBar(
          controller: _tabController,
          labelColor: NZ.blue,
          unselectedLabelColor: NZ.sub,
          labelStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
          indicatorColor: NZ.blue,
          indicatorWeight: 2,
          indicatorSize: TabBarIndicatorSize.label,
          dividerColor: NZ.border,
          tabs: const [
            Tab(text: 'Nearby'),
            Tab(text: 'My games'),
            Tab(text: 'Hosted'),
          ],
        ),
      ),
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  const _TabBarDelegate(this.tabBar);

  final TabBar tabBar;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(color: NZ.bg, child: tabBar);
  }

  @override
  bool shouldRebuild(_TabBarDelegate old) => false;
}

class _NearbyTab extends StatelessWidget {
  const _NearbyTab();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.only(top: NZ.sm, bottom: NZ.x2l),
      itemCount: games.length,
      itemBuilder: (_, i) => GameCard(game: games[i]),
    );
  }
}

class _MyGamesTab extends StatelessWidget {
  const _MyGamesTab();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.only(top: NZ.sm, bottom: NZ.x2l),
      itemCount: games.where((g) => g.isJoined).length,
      itemBuilder: (_, i) {
        final joined = games.where((g) => g.isJoined).toList();
        return joined.isEmpty
            ? _EmptyState(
                icon: Icons.group_outlined,
                title: 'No games joined yet',
                body: 'Find a nearby game and join to see it here.',
                ctaLabel: 'Find games',
              )
            : GameCard(game: joined[i]);
      },
    );
  }
}

class _HostedTab extends StatelessWidget {
  const _HostedTab();

  @override
  Widget build(BuildContext context) {
    final hosted = games.where((g) => g.isHosted).toList();
    if (hosted.isEmpty) {
      return _EmptyState(
        icon: Icons.sports_tennis_rounded,
        title: 'No hosted games',
        body: 'Host a game and invite others to join you.',
        ctaLabel: 'Host a game',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: NZ.sm, bottom: NZ.x2l),
      itemCount: hosted.length,
      itemBuilder: (_, i) => GameCard(game: hosted[i]),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.body,
    required this.ctaLabel,
  });

  final IconData icon;
  final String title;
  final String body;
  final String ctaLabel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(NZ.x2l),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: NZ.blueTint,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: NZ.blue, size: 36),
            ),
            const SizedBox(height: NZ.base),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: NZ.text,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              style: const TextStyle(fontSize: 14, color: NZ.sub),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: NZ.lg),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: NZ.blue,
                borderRadius: NZ.button,
              ),
              child: Text(
                ctaLabel,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

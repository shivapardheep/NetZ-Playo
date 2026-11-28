import 'package:flutter/material.dart';
import '../data/fixtures.dart';
import '../theme/nz_theme.dart';
import '../widgets/academy_card.dart';
import '../widgets/banner_carousel.dart';
import '../widgets/category_chips.dart';
import '../widgets/game_card.dart';
import '../widgets/section_header.dart';
import '../widgets/venue_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NZ.bg,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          _buildSearchBar(),
          const SliverToBoxAdapter(child: SizedBox(height: NZ.md)),
          const SliverToBoxAdapter(child: CategoryChips()),
          const SliverToBoxAdapter(child: SizedBox(height: NZ.base)),
          const SliverToBoxAdapter(child: BannerCarousel()),
          const SliverToBoxAdapter(child: SizedBox(height: NZ.sm)),
          const SliverToBoxAdapter(child: _QuickActions()),
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'Courts near you',
              onSeeAll: () {},
            ),
          ),
          const SliverToBoxAdapter(child: _VenueHorizontalList()),
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'Popular academies',
              onSeeAll: () {},
            ),
          ),
          const SliverToBoxAdapter(child: _AcademyHorizontalList()),
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'Nearby games',
              onSeeAll: () {},
            ),
          ),
          SliverList.builder(
            itemCount: games.length,
            itemBuilder: (_, i) => GameCard(game: games[i]),
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: NZ.x2l)),
        ],
      ),
    );
  }

  SliverAppBar _buildAppBar() {
    return SliverAppBar(
      floating: true,
      snap: true,
      backgroundColor: NZ.bg,
      surfaceTintColor: Colors.transparent,
      toolbarHeight: 60,
      title: Row(
        children: [
          _NZLogotype(),
          const SizedBox(width: NZ.sm),
          _LocationPill(locality: 'Rajaji Nagar'),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.notifications_outlined, size: 24),
            color: NZ.text,
            onPressed: () {},
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: NZ.sm),
          _AvatarBadge(initials: 'A'),
        ],
      ),
    );
  }

  SliverToBoxAdapter _buildSearchBar() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
            NZ.base, NZ.xs, NZ.base, NZ.xs),
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: NZ.surface,
            borderRadius: NZ.input,
            border: Border.all(color: NZ.border),
          ),
          child: Row(
            children: [
              const SizedBox(width: 14),
              const Icon(Icons.search_rounded, color: NZ.sub, size: 20),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Search courts, coaches, games…',
                  style: TextStyle(fontSize: 14, color: NZ.sub),
                ),
              ),
              Container(
                margin: const EdgeInsets.all(6),
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: NZ.blue,
                  borderRadius: NZ.cardSm,
                ),
                child: const Icon(
                  Icons.tune_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NZLogotype extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return RichText(
      text: const TextSpan(
        style: TextStyle(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w700,
          fontSize: 22,
          letterSpacing: -0.5,
          height: 1,
        ),
        children: [
          TextSpan(text: 'Net ', style: TextStyle(color: NZ.text)),
          TextSpan(text: 'Z', style: TextStyle(color: NZ.blue)),
        ],
      ),
    );
  }
}

class _LocationPill extends StatelessWidget {
  const _LocationPill({required this.locality});

  final String locality;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: NZ.surface,
          borderRadius: NZ.chip,
          border: Border.all(color: NZ.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_on_rounded,
                size: 13, color: NZ.blue),
            const SizedBox(width: 3),
            Text(
              locality,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: NZ.text,
              ),
            ),
            const SizedBox(width: 2),
            const Icon(Icons.keyboard_arrow_down_rounded,
                size: 15, color: NZ.sub),
          ],
        ),
      ),
    );
  }
}

class _AvatarBadge extends StatelessWidget {
  const _AvatarBadge({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: CircleAvatar(
        radius: 18,
        backgroundColor: NZ.blueTint,
        child: Text(
          initials,
          style: const TextStyle(
            color: NZ.blue,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  static const _actions = [
    _Action(
      label: 'Book Court',
      icon: Icons.sports_tennis_rounded,
      bgColor: Color(0xFFEEF3FF),
      iconColor: NZ.blue,
    ),
    _Action(
      label: 'Find Coach',
      icon: Icons.school_rounded,
      bgColor: Color(0xFFE6F5F1),
      iconColor: Color(0xFF087C63),
    ),
    _Action(
      label: 'Host Game',
      icon: Icons.group_add_rounded,
      bgColor: Color(0xFFF3EEFF),
      iconColor: Color(0xFF6C3CE1),
    ),
    _Action(
      label: 'Tournament',
      icon: Icons.emoji_events_rounded,
      bgColor: Color(0xFFFFF4ED),
      iconColor: Color(0xFFF97316),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: NZ.base, vertical: NZ.sm),
      child: Row(
        children: _actions
            .map((a) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _ActionTile(action: a),
                  ),
                ))
            .toList(),
      ),
    );
  }
}

class _Action {
  const _Action({
    required this.label,
    required this.icon,
    required this.bgColor,
    required this.iconColor,
  });

  final String label;
  final IconData icon;
  final Color bgColor;
  final Color iconColor;
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({required this.action});

  final _Action action;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: NZ.md),
        decoration: BoxDecoration(
          color: action.bgColor,
          borderRadius: NZ.card,
        ),
        child: Column(
          children: [
            Icon(action.icon, color: action.iconColor, size: 26),
            const SizedBox(height: 6),
            Text(
              action.label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: NZ.text,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _VenueHorizontalList extends StatelessWidget {
  const _VenueHorizontalList();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 290,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: NZ.base),
        itemCount: venues.length,
        separatorBuilder: (_, __) => const SizedBox(width: NZ.md),
        itemBuilder: (_, i) => VenueCard(
          venue: venues[i],
          compact: true,
          onTap: () {},
        ),
      ),
    );
  }
}

class _AcademyHorizontalList extends StatelessWidget {
  const _AcademyHorizontalList();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: NZ.base),
        itemCount: academies.length,
        separatorBuilder: (_, __) => const SizedBox(width: NZ.md),
        itemBuilder: (_, i) => AcademyCard(
          academy: academies[i],
          compact: true,
          onTap: () {},
        ),
      ),
    );
  }
}

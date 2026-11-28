import 'package:flutter/material.dart';
import '../data/fixtures.dart';
import '../theme/nz_theme.dart';
import '../widgets/academy_card.dart';
import '../widgets/section_header.dart';

class AcademyScreen extends StatefulWidget {
  const AcademyScreen({super.key});

  @override
  State<AcademyScreen> createState() => _AcademyScreenState();
}

class _AcademyScreenState extends State<AcademyScreen> {
  int _levelFilter = 0;

  static const _levels = [
    'All levels',
    'Beginner',
    'Intermediate',
    'Advanced',
    'Competition',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NZ.bg,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          _buildSearchBar(),
          const SliverToBoxAdapter(child: SizedBox(height: NZ.md)),
          _buildFeaturedBanner(),
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'Coaches near you',
              onSeeAll: () {},
            ),
          ),
          const SliverToBoxAdapter(child: _CoachHorizontalList()),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                  NZ.base, NZ.lg, NZ.base, NZ.md),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Academies',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: NZ.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _buildLevelChips(),
          const SliverPadding(padding: EdgeInsets.only(top: NZ.sm)),
          SliverList.builder(
            itemCount: academies.length,
            itemBuilder: (_, i) => AcademyCard(
              academy: academies[i],
              compact: false,
              onTap: () {},
            ),
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: NZ.x2l)),
        ],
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
        'Academy',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: NZ.text,
        ),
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
          child: const Row(
            children: [
              SizedBox(width: 14),
              Icon(Icons.search_rounded, color: NZ.sub, size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Search academies, coaches…',
                  style: TextStyle(fontSize: 14, color: NZ.sub),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  SliverToBoxAdapter _buildFeaturedBanner() {
    return const SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: NZ.base),
        child: _FeaturedAcademyBanner(),
      ),
    );
  }

  SliverToBoxAdapter _buildLevelChips() {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 36,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: NZ.base),
          itemCount: _levels.length,
          separatorBuilder: (_, __) => const SizedBox(width: NZ.sm),
          itemBuilder: (_, i) => GestureDetector(
            onTap: () => setState(() => _levelFilter = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: _levelFilter == i ? NZ.blue : NZ.surface,
                borderRadius: NZ.chip,
                border: Border.all(
                  color: _levelFilter == i ? NZ.blue : NZ.border,
                ),
              ),
              child: Text(
                _levels[i],
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _levelFilter == i ? Colors.white : NZ.sub,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeaturedAcademyBanner extends StatelessWidget {
  const _FeaturedAcademyBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1456D8), Color(0xFF6C3CE1)],
        ),
        borderRadius: NZ.card,
      ),
      padding: const EdgeInsets.all(NZ.base),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: NZ.chip,
                  ),
                  child: const Text(
                    'Net Z Official',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Enrol in Net Z Academy',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '4 branches · Certified coaches · All levels',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: NZ.base),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: NZ.button,
            ),
            child: const Text(
              'View batches',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: NZ.blue,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CoachHorizontalList extends StatelessWidget {
  const _CoachHorizontalList();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 148,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: NZ.base),
        itemCount: coaches.length,
        separatorBuilder: (_, __) => const SizedBox(width: NZ.md),
        itemBuilder: (_, i) => _CoachCard(coach: coaches[i]),
      ),
    );
  }
}

class _CoachCard extends StatelessWidget {
  const _CoachCard({required this.coach});

  final coach;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        width: 120,
        decoration: BoxDecoration(
          color: NZ.bg,
          borderRadius: NZ.card,
          border: Border.all(color: NZ.border),
          boxShadow: NZ.softShadow,
        ),
        child: Column(
          children: [
            Container(
              height: 70,
              decoration: BoxDecoration(
                color: coach.accentColor,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Center(
                child: CircleAvatar(
                  radius: 24,
                  backgroundColor:
                      Colors.white.withValues(alpha: 0.2),
                  child: Text(
                    coach.name.split(' ').last[0],
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(NZ.sm),
              child: Column(
                children: [
                  Text(
                    coach.name,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: NZ.text,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    coach.specialisation,
                    style: const TextStyle(fontSize: 11, color: NZ.sub),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 12, color: Color(0xFFFBBF24)),
                      const SizedBox(width: 2),
                      Text(
                        coach.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: NZ.text,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

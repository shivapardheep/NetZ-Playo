import 'package:flutter/material.dart';
import '../data/fixtures.dart';
import '../models/venue.dart';
import '../theme/nz_theme.dart';
import '../widgets/venue_card.dart';

class VenuesScreen extends StatefulWidget {
  const VenuesScreen({super.key});

  @override
  State<VenuesScreen> createState() => _VenuesScreenState();
}

class _VenuesScreenState extends State<VenuesScreen> {
  int _sportFilter = 0;
  String _sortBy = 'distance';

  static const _sports = ['All', 'Badminton', 'Squash', 'Multi-sport'];

  List<Venue> get _filtered {
    if (_sportFilter == 0) return venues;
    final sport = _sports[_sportFilter];
    return venues
        .where((v) =>
            v.sports.any((s) => s.toLowerCase() == sport.toLowerCase()) ||
            (sport == 'Multi-sport' && v.sports.length >= 2))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NZ.bg,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          _buildSearchAndFilter(),
          _buildSportChips(),
          const SliverPadding(padding: EdgeInsets.only(top: NZ.sm)),
          SliverList.builder(
            itemCount: _filtered.length,
            itemBuilder: (_, i) => VenueCard(
              venue: _filtered[i],
              compact: false,
              onTap: () {},
            ),
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: NZ.x2l)),
        ],
      ),
    );
  }

  SliverAppBar _buildAppBar(BuildContext context) {
    return SliverAppBar(
      floating: true,
      snap: true,
      backgroundColor: NZ.bg,
      surfaceTintColor: Colors.transparent,
      title: const Text(
        'Venues',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: NZ.text,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.tune_rounded, color: NZ.text),
          onPressed: () => _showSortSheet(context),
        ),
      ],
    );
  }

  SliverToBoxAdapter _buildSearchAndFilter() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
            NZ.base, NZ.xs, NZ.base, NZ.md),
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
                  'Search venues…',
                  style: TextStyle(fontSize: 14, color: NZ.sub),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  SliverToBoxAdapter _buildSportChips() {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 36,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: NZ.base),
          itemCount: _sports.length,
          separatorBuilder: (_, __) => const SizedBox(width: NZ.sm),
          itemBuilder: (_, i) => GestureDetector(
            onTap: () => setState(() => _sportFilter = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: _sportFilter == i ? NZ.blue : NZ.surface,
                borderRadius: NZ.chip,
                border: Border.all(
                  color: _sportFilter == i ? NZ.blue : NZ.border,
                ),
              ),
              child: Text(
                _sports[i],
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _sportFilter == i ? Colors.white : NZ.sub,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showSortSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: NZ.bg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(NZ.base),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sort by',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: NZ.text,
              ),
            ),
            const SizedBox(height: NZ.base),
            ...[
              ('distance', 'Distance', Icons.near_me_rounded),
              ('price', 'Price: Low to high', Icons.payments_outlined),
              ('rating', 'Rating', Icons.star_rounded),
            ].map(
              (opt) => ListTile(
                leading: Icon(opt.$3,
                    color: _sortBy == opt.$1 ? NZ.blue : NZ.sub),
                title: Text(opt.$2,
                    style: TextStyle(
                      fontWeight: _sortBy == opt.$1
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: _sortBy == opt.$1 ? NZ.blue : NZ.text,
                    )),
                trailing: _sortBy == opt.$1
                    ? const Icon(Icons.check_rounded, color: NZ.blue)
                    : null,
                onTap: () {
                  setState(() => _sortBy = opt.$1);
                  Navigator.pop(context);
                },
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const SizedBox(height: NZ.base),
          ],
        ),
      ),
    );
  }
}

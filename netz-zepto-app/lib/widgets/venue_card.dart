import 'package:flutter/material.dart';
import '../models/venue.dart';
import '../theme/nz_theme.dart';

class VenueCard extends StatelessWidget {
  const VenueCard({
    super.key,
    required this.venue,
    this.compact = false,
    this.onTap,
  });

  final Venue venue;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return compact ? _CompactCard(venue: venue, onTap: onTap) : _FullCard(venue: venue, onTap: onTap);
  }
}

class _CompactCard extends StatelessWidget {
  const _CompactCard({required this.venue, this.onTap});

  final Venue venue;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 180,
        decoration: BoxDecoration(
          color: NZ.bg,
          borderRadius: NZ.card,
          border: Border.all(color: NZ.border),
          boxShadow: NZ.softShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PhotoPlaceholder(
              color: venue.accentColor,
              height: 110,
              isOpen: venue.isOpen,
              courts: venue.courts,
            ),
            Padding(
              padding: const EdgeInsets.all(NZ.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ...venue.sports.take(1).map(
                            (s) => _SportChip(label: s),
                          ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    venue.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: NZ.text,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded,
                          size: 12, color: NZ.sub),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          venue.locality,
                          style: const TextStyle(
                            fontSize: 12,
                            color: NZ.sub,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 14, color: Color(0xFFFBBF24)),
                      const SizedBox(width: 2),
                      Text(
                        venue.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: NZ.text,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        venue.priceLabel,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: NZ.blue,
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

class _FullCard extends StatelessWidget {
  const _FullCard({required this.venue, this.onTap});

  final Venue venue;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(
            horizontal: NZ.base, vertical: NZ.sm),
        decoration: BoxDecoration(
          color: NZ.bg,
          borderRadius: NZ.card,
          border: Border.all(color: NZ.border),
          boxShadow: NZ.softShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PhotoPlaceholder(
              color: venue.accentColor,
              height: 160,
              isOpen: venue.isOpen,
              courts: venue.courts,
              showDistance: true,
              distance: venue.distanceLabel,
            ),
            Padding(
              padding: const EdgeInsets.all(NZ.base),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: venue.sports
                        .map((s) => Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: _SportChip(label: s),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    venue.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: NZ.text,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded,
                          size: 14, color: NZ.sub),
                      const SizedBox(width: 3),
                      Text(
                        venue.fullLocation,
                        style: const TextStyle(fontSize: 13, color: NZ.sub),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 16, color: Color(0xFFFBBF24)),
                      const SizedBox(width: 3),
                      Text(
                        '${venue.rating.toStringAsFixed(1)} (${venue.ratingCount})',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: NZ.text,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.sports_tennis_rounded,
                          size: 14, color: NZ.sub),
                      const SizedBox(width: 3),
                      Text(
                        '${venue.courts} courts',
                        style: const TextStyle(
                            fontSize: 13, color: NZ.sub),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Starting from',
                            style: TextStyle(fontSize: 11, color: NZ.sub),
                          ),
                          Text(
                            venue.priceLabel,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: NZ.text,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      _BookButton(
                          isOpen: venue.isOpen, onTap: onTap ?? () {}),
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

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder({
    required this.color,
    required this.height,
    required this.isOpen,
    required this.courts,
    this.showDistance = false,
    this.distance = '',
  });

  final Color color;
  final double height;
  final bool isOpen;
  final int courts;
  final bool showDistance;
  final String distance;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color,
                color.withValues(alpha: 0.7),
              ],
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Center(
            child: Icon(
              Icons.sports_tennis_rounded,
              color: Colors.white.withValues(alpha: 0.3),
              size: 56,
            ),
          ),
        ),
        Positioned(
          top: 10,
          left: 10,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isOpen ? NZ.success : NZ.sub,
              borderRadius: NZ.chip,
            ),
            child: Text(
              isOpen ? 'Open' : 'Closed',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
        if (showDistance && distance.isNotEmpty)
          Positioned(
            top: 10,
            right: 10,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                borderRadius: NZ.chip,
              ),
              child: Row(
                children: [
                  const Icon(Icons.near_me_rounded,
                      size: 11, color: Colors.white),
                  const SizedBox(width: 3),
                  Text(
                    distance,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _SportChip extends StatelessWidget {
  const _SportChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: NZ.blueTint,
        borderRadius: NZ.chip,
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: NZ.blue,
        ),
      ),
    );
  }
}

class _BookButton extends StatelessWidget {
  const _BookButton({required this.isOpen, required this.onTap});

  final bool isOpen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isOpen ? onTap : null,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isOpen ? NZ.blue : NZ.surface,
          borderRadius: NZ.button,
        ),
        child: Text(
          isOpen ? 'Book now' : 'Closed',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isOpen ? Colors.white : NZ.sub,
          ),
        ),
      ),
    );
  }
}

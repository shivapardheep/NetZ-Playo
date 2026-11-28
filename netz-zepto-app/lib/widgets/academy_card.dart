import 'package:flutter/material.dart';
import '../models/academy.dart';
import '../theme/nz_theme.dart';

class AcademyCard extends StatelessWidget {
  const AcademyCard({
    super.key,
    required this.academy,
    this.compact = false,
    this.onTap,
  });

  final Academy academy;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return compact
        ? _CompactCard(academy: academy, onTap: onTap)
        : _FullCard(academy: academy, onTap: onTap);
  }
}

class _CompactCard extends StatelessWidget {
  const _CompactCard({required this.academy, this.onTap});

  final Academy academy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150,
        decoration: BoxDecoration(
          color: NZ.bg,
          borderRadius: NZ.card,
          border: Border.all(color: NZ.border),
          boxShadow: NZ.softShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _AcademyHero(
              color: academy.accentColor,
              height: 100,
              isNetZOwned: academy.isNetZOwned,
            ),
            Padding(
              padding: const EdgeInsets.all(NZ.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    academy.name,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: NZ.text,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    academy.branchName,
                    style: const TextStyle(fontSize: 12, color: NZ.sub),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 13, color: Color(0xFFFBBF24)),
                      const SizedBox(width: 2),
                      Text(
                        academy.rating.toStringAsFixed(1),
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

class _FullCard extends StatelessWidget {
  const _FullCard({required this.academy, this.onTap});

  final Academy academy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(
            horizontal: NZ.base, vertical: NZ.xs + 2),
        padding: const EdgeInsets.all(NZ.base),
        decoration: BoxDecoration(
          color: NZ.bg,
          borderRadius: NZ.card,
          border: Border.all(color: NZ.border),
          boxShadow: NZ.softShadow,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _AcademyHero(
              color: academy.accentColor,
              height: 80,
              width: 80,
              isNetZOwned: academy.isNetZOwned,
              isSquare: true,
            ),
            const SizedBox(width: NZ.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${academy.name} · ${academy.branchName}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: NZ.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded,
                          size: 13, color: NZ.sub),
                      const SizedBox(width: 2),
                      Text(academy.locality,
                          style: const TextStyle(
                              fontSize: 12, color: NZ.sub)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: academy.programs
                        .take(3)
                        .map((p) => _ProgramChip(label: p))
                        .toList(),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 14, color: Color(0xFFFBBF24)),
                      const SizedBox(width: 2),
                      Text(
                        '${academy.rating.toStringAsFixed(1)} (${academy.ratingCount})',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: NZ.text,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(Icons.person_rounded,
                          size: 13, color: NZ.sub),
                      const SizedBox(width: 2),
                      Text(
                        academy.coachLabel,
                        style:
                            const TextStyle(fontSize: 12, color: NZ.sub),
                      ),
                      const Spacer(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            academy.priceLabel,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: NZ.blue,
                            ),
                          ),
                          GestureDetector(
                            onTap: onTap,
                            child: Container(
                              margin: const EdgeInsets.only(top: 4),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: NZ.blue,
                                borderRadius: NZ.button,
                              ),
                              child: const Text(
                                'Explore',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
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

class _AcademyHero extends StatelessWidget {
  const _AcademyHero({
    required this.color,
    required this.height,
    this.width,
    this.isNetZOwned = false,
    this.isSquare = false,
  });

  final Color color;
  final double height;
  final double? width;
  final bool isNetZOwned;
  final bool isSquare;

  @override
  Widget build(BuildContext context) {
    final radius = isSquare
        ? NZ.cardSm
        : const BorderRadius.vertical(top: Radius.circular(16));
    return Stack(
      children: [
        Container(
          height: height,
          width: width,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color,
                color.withValues(alpha: 0.7),
              ],
            ),
            borderRadius: radius,
          ),
          child: Center(
            child: Icon(
              Icons.school_rounded,
              color: Colors.white.withValues(alpha: 0.35),
              size: isSquare ? 32 : 40,
            ),
          ),
        ),
        if (isNetZOwned)
          Positioned(
            top: 6,
            right: 6,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: NZ.chip,
              ),
              child: const Text(
                'Net Z',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: NZ.blue,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ProgramChip extends StatelessWidget {
  const _ProgramChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: NZ.surface,
        borderRadius: NZ.chip,
        border: Border.all(color: NZ.border),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: NZ.sub,
        ),
      ),
    );
  }
}

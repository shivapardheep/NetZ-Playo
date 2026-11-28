import 'package:flutter/material.dart';
import '../models/game.dart';
import '../theme/nz_theme.dart';

class GameCard extends StatelessWidget {
  const GameCard({
    super.key,
    required this.game,
    this.onTap,
    this.onJoin,
  });

  final Game game;
  final VoidCallback? onTap;
  final VoidCallback? onJoin;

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
            _SportTile(sport: game.sport),
            const SizedBox(width: NZ.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: NZ.text,
                    ),
                  ),
                  const SizedBox(height: 4),
                  _InfoRow(
                    icon: Icons.person_rounded,
                    label: 'Hosted by ${game.hostName}',
                  ),
                  const SizedBox(height: 2),
                  _InfoRow(
                    icon: Icons.schedule_rounded,
                    label: '${game.dateLabel} · ${game.timeLabel}',
                  ),
                  const SizedBox(height: 2),
                  _InfoRow(
                    icon: Icons.location_on_rounded,
                    label: game.venueName,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _LevelChip(level: game.level),
                      const SizedBox(width: 8),
                      _SlotsChip(game: game),
                      const Spacer(),
                      _JoinButton(game: game, onJoin: onJoin),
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

class _SportTile extends StatelessWidget {
  const _SportTile({required this.sport});

  final String sport;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: NZ.blueTint,
        borderRadius: NZ.cardSm,
      ),
      child: const Center(
        child: Icon(
          Icons.sports_tennis_rounded,
          color: NZ.blue,
          size: 24,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 13, color: NZ.sub),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: NZ.sub,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _LevelChip extends StatelessWidget {
  const _LevelChip({required this.level});

  final String level;

  Color get _color {
    return switch (level.toLowerCase()) {
      'competitive' => const Color(0xFF6C3CE1),
      'intermediate' => NZ.blue,
      'casual' || 'beginner' => NZ.success,
      _ => NZ.sub,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.1),
        borderRadius: NZ.chip,
      ),
      child: Text(
        level,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: _color,
        ),
      ),
    );
  }
}

class _SlotsChip extends StatelessWidget {
  const _SlotsChip({required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    final color = game.slotsLeft <= 1 ? NZ.warning : NZ.success;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: NZ.chip,
      ),
      child: Row(
        children: [
          Icon(Icons.group_rounded, size: 11, color: color),
          const SizedBox(width: 3),
          Text(
            game.slotsLabel,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _JoinButton extends StatelessWidget {
  const _JoinButton({required this.game, this.onJoin});

  final Game game;
  final VoidCallback? onJoin;

  @override
  Widget build(BuildContext context) {
    if (game.isJoined) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: NZ.successTint,
          borderRadius: NZ.button,
        ),
        child: const Text(
          'Joined',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: NZ.success,
          ),
        ),
      );
    }
    if (game.isHosted) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: NZ.blueTint,
          borderRadius: NZ.button,
        ),
        child: const Text(
          'Your game',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: NZ.blue,
          ),
        ),
      );
    }
    return GestureDetector(
      onTap: game.hasSlots ? onJoin : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: game.hasSlots ? NZ.blue : NZ.surface,
          borderRadius: NZ.button,
        ),
        child: Text(
          game.hasSlots ? 'Join' : 'Full',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: game.hasSlots ? Colors.white : NZ.sub,
          ),
        ),
      ),
    );
  }
}

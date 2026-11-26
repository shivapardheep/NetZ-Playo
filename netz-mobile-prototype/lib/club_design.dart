part of 'design.dart';

/// Editorial heading shared by discovery and personal spaces.
class ClubHeading extends StatelessWidget {
  const ClubHeading({
    super.key,
    required this.eyebrow,
    required this.title,
    this.copy,
    this.icon = Icons.arrow_outward_rounded,
  });
  final String eyebrow, title;
  final String? copy;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 16, height: 2, color: Z.blue),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                eyebrow,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Z.muted,
                ),
              ),
            ),
            NetzIcon(icon, size: 18, color: Z.blue),
          ],
        ),
        const SizedBox(height: 8),
        Text(title, style: Theme.of(context).textTheme.headlineLarge),
        if (copy != null) ...[
          const SizedBox(height: 8),
          Text(copy!, style: Theme.of(context).textTheme.bodySmall),
        ],
      ],
    ),
  );
}

/// Intrinsically sized: artwork has its own space, including at large text sizes.
class ClubHero extends StatelessWidget {
  const ClubHero({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.copy,
    required this.asset,
    required this.action,
    required this.actionLabel,
  });
  final String eyebrow, title, copy, asset, actionLabel;
  final VoidCallback action;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(MobileSize.cardRadius),
    child: Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            asset,
            fit: BoxFit.cover,
            alignment: Alignment.centerRight,
          ),
        ),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xff111827),
                  Color(0xeb111827),
                  Color(0x18111827),
                ],
                stops: [0, .52, 1],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(MobileSize.gutter),
          child: FractionallySizedBox(
            widthFactor: .73,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eyebrow,
                  style: const TextStyle(
                    color: Color(0xffb9f287),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 24,
                    height: 1.12,
                    letterSpacing: -.4,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Z.small,
                Text(
                  copy,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.45,
                    color: Color(0xffdbe4f2),
                  ),
                ),
                const SizedBox(height: 12),
                ActionButton(actionLabel, onTap: action),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// Calendar ticket; date values come from the same event as its action.
class EventDate extends StatelessWidget {
  const EventDate(this.value, {super.key});
  final String value;
  @override
  Widget build(BuildContext context) {
    final date = DateTime.tryParse(value);
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return Container(
      width: 60,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Z.lavender,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            date == null ? 'Date' : months[date.month - 1],
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: Z.blue,
            ),
          ),
          Text(
            date == null ? '—' : '${date.day}',
            style: const TextStyle(
              fontSize: 24,
              height: 1.2,
              fontWeight: FontWeight.w600,
              fontFeatures: [FontFeature.tabularFigures()],
              color: Z.ink,
            ),
          ),
        ],
      ),
    );
  }
}

part of 'connected.dart';

class MatchCentreHeader extends StatelessWidget {
  const MatchCentreHeader({super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(MobileSize.gutter),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(MobileSize.cardRadius),
      border: Border.all(color: Z.line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 16, height: 2, color: Z.blue),
            const SizedBox(width: 8),
            const Text(
              'Match centre',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Z.blue,
              ),
            ),
          ],
        ),
        Z.small,
        LayoutBuilder(
          builder: (context, box) => Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Live scores\nand draws',
                      style: TextStyle(
                        fontSize: 24,
                        height: 1.12,
                        letterSpacing: -.4,
                        fontWeight: FontWeight.w600,
                        color: Z.ink,
                      ),
                    ),
                    Z.small,
                    Text(
                      'Courtside scoring and tournament standings',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.45,
                        color: Z.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: (box.maxWidth * .34).clamp(90.0, 136.0),
                child: const HomeArt('assets/match-live-3d.png'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class MatchCentreAction extends StatelessWidget {
  const MatchCentreAction({
    super.key,
    required this.title,
    required this.copy,
    required this.asset,
    required this.color,
    required this.onTap,
  });
  final String title, copy, asset;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Panel(
      color: Colors.white,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Z.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: HomeArt(asset),
          ),
          const SizedBox(width: MobileSize.gap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  copy,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: Z.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          const NetzIcon(Icons.chevron_right_rounded, size: 20, color: Z.muted),
        ],
      ),
    ),
  );
}

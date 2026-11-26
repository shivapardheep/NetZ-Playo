part of 'connected.dart';

class GamesArtHeader extends StatelessWidget {
  const GamesArtHeader({super.key, this.hosting = false});
  final bool hosting;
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
            Text(
              hosting ? 'Host a game' : 'Community games',
              style: const TextStyle(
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hosting ? 'Invite your\nplaying circle' : 'Find open\ndoubles games',
                      style: const TextStyle(
                        fontSize: 24,
                        height: 1.12,
                        letterSpacing: -.4,
                        fontWeight: FontWeight.w600,
                        color: Z.ink,
                      ),
                    ),
                    Z.small,
                    Text(
                      hosting
                          ? 'Set a time and review join requests'
                          : 'Join local sessions or start your own',
                      style: const TextStyle(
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
                child: HomeArt(
                  hosting
                      ? 'assets/games-host-3d.png'
                      : 'assets/games-community-3d.png',
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class GamesHostAction extends StatelessWidget {
  const GamesHostAction({super.key, required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Container(
      decoration: BoxDecoration(
        color: Z.blue,
        borderRadius: BorderRadius.circular(MobileSize.cardRadius),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(MobileSize.cardRadius),
          child: Padding(
            padding: const EdgeInsets.all(MobileSize.gap),
            child: Row(
              children: [
                const SizedBox(
                  width: 44,
                  height: 44,
                  child: HomeArt('assets/games-host-3d.png'),
                ),
                const SizedBox(width: MobileSize.gap),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Host a game',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Pick a time and review players',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xffe4eaff),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const NetzIcon(
                  Icons.add_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class GamesEmptyState extends StatelessWidget {
  const GamesEmptyState({super.key});
  @override
  Widget build(BuildContext context) => Panel(
    color: Colors.white,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const SizedBox(
              width: 76,
              height: 88,
              child: HomeArt('assets/games-discover-3d.png'),
            ),
            const SizedBox(width: MobileSize.gap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'No games match right now',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Z.small,
                  const Text(
                    'Host a game or try a different filter',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.45,
                      color: Z.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        Z.gap,
        const Divider(height: 1, color: Z.line),
        Z.gap,
        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NetzIcon(Icons.info_outline_rounded, size: 16, color: Z.muted),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Game venues are proposed until the host books a court separately.',
                style: TextStyle(fontSize: 12, height: 1.4, color: Z.muted),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

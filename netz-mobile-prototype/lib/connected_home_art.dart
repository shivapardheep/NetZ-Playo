part of 'connected.dart';

/// Decorative PNGs have their own layout space; labels stay real, accessible text.
class HomeArt extends StatelessWidget {
  const HomeArt(this.asset, {super.key});
  final String asset;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: NetzMotion.reduced(context) ? 1 : .92, end: 1),
      duration: NetzMotion.duration(context, 600),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) =>
          Transform.scale(scale: value, child: child),
      child: Image.asset(
        asset,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
      ),
    ),
  );
}

class HomeInvitationCard extends StatelessWidget {
  const HomeInvitationCard({
    super.key,
    required this.asset,
    required this.color,
    required this.title,
    required this.copy,
    required this.action,
    required this.onTap,
  });
  final String asset, title, copy, action;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Panel(
    color: color,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  Z.small,
                  Text(
                    copy,
                    style: const TextStyle(
                      color: Z.muted,
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: MobileSize.gap),
            SizedBox(width: 88, height: 96, child: HomeArt(asset)),
          ],
        ),
        Z.gap,
        ActionButton(action, onTap: onTap),
      ],
    ),
  );
}

class HomePlayHero extends StatelessWidget {
  const HomePlayHero({super.key, required this.onTap});
  final VoidCallback onTap;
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
              'Court club',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Z.blue,
              ),
            ),
          ],
        ),
        Z.gap,
        LayoutBuilder(
          builder: (context, box) => Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Make room\nfor more play',
                      style: TextStyle(
                        fontSize: 24,
                        height: 1.12,
                        letterSpacing: -.4,
                        fontWeight: FontWeight.w600,
                        color: Z.ink,
                      ),
                    ),
                    Z.small,
                    const Text(
                      'Book indoor courts, join local doubles, and track training',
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
                width: (box.maxWidth * .40).clamp(104.0, 180.0),
                child: const HomeArt('assets/home-play-3d.png'),
              ),
            ],
          ),
        ),
        Z.gap,
        ActionButton('Find a court', onTap: onTap),
      ],
    ),
  );
}

class ServiceTile extends StatelessWidget {
  const ServiceTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.asset,
    required this.icon,
    required this.height,
    required this.onTap,
    this.tall = false,
  });
  final String title, subtitle, asset;
  final IconData icon;
  final double height;
  final bool tall;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final coaching = title == 'Coaching';
    final bg = tall
        ? const Color(0xffeff8f4)
        : coaching
        ? const Color(0xfffdf5ef)
        : const Color(0xfff2f5fc);
    final accent = tall
        ? const Color(0xff167956)
        : coaching
        ? const Color(0xffa84f22)
        : Z.blue;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(MobileSize.cardRadius),
        border: Border.all(color: Z.line),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(MobileSize.cardRadius),
          child: Padding(
            padding: EdgeInsets.all(
              tall ? MobileSize.panelPadding : MobileSize.gap,
            ),
            child: tall
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          NetzIcon(icon, color: accent, size: 22),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: Z.line),
                              shape: BoxShape.circle,
                            ),
                            child: NetzIcon(
                              Icons.arrow_forward_rounded,
                              color: accent,
                              size: 16,
                            ),
                          ),
                        ],
                      ),
                      Z.small,
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 22,
                          height: 1.12,
                          fontWeight: FontWeight.w600,
                          color: Z.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 11,
                          height: 1.35,
                          color: Color(0xff365e55),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: SizedBox(
                          width: double.infinity,
                          child: HomeArt(asset),
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          NetzIcon(icon, color: accent, size: 18),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              title,
                              style: const TextStyle(
                                fontSize: 15,
                                height: 1.15,
                                fontWeight: FontWeight.w600,
                                color: Z.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                subtitle,
                                style: const TextStyle(
                                  fontSize: 11,
                                  height: 1.35,
                                  color: Z.muted,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            SizedBox(width: 60, child: HomeArt(asset)),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../theme/nz_theme.dart';

class _BannerData {
  const _BannerData({
    required this.headline,
    required this.body,
    required this.ctaLabel,
    required this.bgColor,
    required this.icon,
  });

  final String headline;
  final String body;
  final String ctaLabel;
  final Color bgColor;
  final IconData icon;
}

const _banners = [
  _BannerData(
    headline: 'Book a court\nin seconds',
    body: 'Find available courts near you and hold your slot instantly.',
    ctaLabel: 'Book now',
    bgColor: Color(0xFF1456D8),
    icon: Icons.sports_tennis_rounded,
  ),
  _BannerData(
    headline: 'Join Net Z\nAcademy',
    body: 'Train with certified coaches. Beginner to advanced batches open.',
    ctaLabel: 'Explore batches',
    bgColor: Color(0xFF087C63),
    icon: Icons.school_rounded,
  ),
  _BannerData(
    headline: 'Upcoming\nTournament',
    body: 'Register for the Net Z Open — singles and doubles categories.',
    ctaLabel: 'Register',
    bgColor: Color(0xFF6C3CE1),
    icon: Icons.emoji_events_rounded,
  ),
];

class BannerCarousel extends StatefulWidget {
  const BannerCarousel({super.key});

  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  int _page = 0;
  final _controller = PageController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 148,
          child: PageView.builder(
            controller: _controller,
            itemCount: _banners.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: NZ.base),
              child: _BannerSlide(data: _banners[i]),
            ),
          ),
        ),
        const SizedBox(height: NZ.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _banners.length,
            (i) => _Dot(active: i == _page),
          ),
        ),
      ],
    );
  }
}

class _BannerSlide extends StatelessWidget {
  const _BannerSlide({required this.data});

  final _BannerData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: data.bgColor,
        borderRadius: NZ.card,
      ),
      padding: const EdgeInsets.all(NZ.base),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      data.headline,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      data.body,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.85),
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: NZ.button,
                  ),
                  child: Text(
                    data.ctaLabel,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: data.bgColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: NZ.base),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(data.icon, color: Colors.white, size: 36),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(horizontal: 3),
      width: active ? 20 : 6,
      height: 6,
      decoration: BoxDecoration(
        color: active ? NZ.blue : NZ.border,
        borderRadius: NZ.chip,
      ),
    );
  }
}

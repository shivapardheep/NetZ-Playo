part of 'design.dart';

abstract final class NetzMotion {
  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ||
      MediaQuery.accessibleNavigationOf(context);
  static Duration duration(BuildContext context, int milliseconds) =>
      reduced(context) ? Duration.zero : Duration(milliseconds: milliseconds);
}

/// Shared route choreography; the destination remains readable at reduced motion.
class NetzPageTransitions extends PageTransitionsBuilder {
  const NetzPageTransitions();
  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (NetzMotion.reduced(context)) return child;
    final curved = animation.drive(CurveTween(curve: Curves.easeOutCubic));
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: curved.drive(
          Tween(begin: const Offset(.035, .015), end: Offset.zero),
        ),
        child: child,
      ),
    );
  }
}

/// One finite entrance per mounted element. Refreshes do not replay entrances.
class MotionReveal extends StatefulWidget {
  const MotionReveal({super.key, required this.child, this.index = 0});
  final Widget child;
  final int index;
  @override
  State<MotionReveal> createState() => _MotionRevealState();
}

class _MotionRevealState extends State<MotionReveal>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 380 + widget.index.clamp(0, 5) * 35),
  );
  bool started = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (NetzMotion.reduced(context)) {
      controller.value = 1;
      started = true;
    } else if (!started) {
      started = true;
      controller.forward();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = Interval(
      widget.index.clamp(0, 5) * .035,
      1,
      curve: Curves.easeOutCubic,
    );
    return AnimatedBuilder(
      animation: controller,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: curve.transform(controller.value),
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - curve.transform(controller.value))),
          child: child,
        ),
      ),
    );
  }
}

/// A short rally drawn once on entry, not a permanently moving backdrop.
class RallyHeader extends StatelessWidget {
  const RallyHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.copy,
    this.dark = true,
  });
  final String eyebrow, title, copy;
  final bool dark;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(MobileSize.cardRadius),
    child: Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xffe9f1ff), Color(0xfff3f6fd)]
              : const [Color(0xffedf4ff), Color(0xfff0eaff)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -8,
            top: -8,
            bottom: -8,
            width: 145,
            child: ExcludeSemantics(
              child: TweenAnimationBuilder<double>(
                tween: Tween(
                  begin: NetzMotion.reduced(context) ? 1 : 0,
                  end: 1,
                ),
                duration: NetzMotion.duration(context, 900),
                curve: Curves.easeOutCubic,
                builder: (context, progress, _) =>
                    CustomPaint(painter: _RallyPainter(progress, dark)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(MobileSize.gutter),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eyebrow.toUpperCase(),
                  style: TextStyle(
                    color: Z.blue,
                    letterSpacing: 1.5,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Z.small,
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 28,
                    height: 1.15,
                    letterSpacing: -.7,
                    fontWeight: FontWeight.w800,
                    color: Z.ink,
                  ),
                ),
                Z.small,
                Text(
                  copy,
                  style: TextStyle(
                    fontSize: MobileSize.caption,
                    height: 1.5,
                    color: Z.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _RallyPainter extends CustomPainter {
  const _RallyPainter(this.progress, this.dark);
  final double progress;
  final bool dark;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 145, size.height / 170);
    final pen = Paint()
      ..color = Z.blue.withValues(alpha: .09)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final court = Path()
      ..moveTo(24, 164)
      ..lineTo(52, 30)
      ..lineTo(132, 30)
      ..lineTo(164, 164)
      ..close();
    canvas.drawPath(court, pen);
    for (final y in [62.0, 98.0, 136.0]) {
      canvas.drawLine(
        Offset(24 + (164 - y) * .21, y),
        Offset(164 - (164 - y) * .24, y),
        pen,
      );
    }
    canvas.drawLine(const Offset(93, 30), const Offset(94, 164), pen);
    final trail = Path()
      ..moveTo(25, 151)
      ..quadraticBezierTo(140, 144, 103, 18);
    final metric = trail.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * progress),
      pen
        ..color = const Color(0xff9b87ff).withValues(alpha: .23)
        ..strokeWidth = 2,
    );
    final point = metric
        .getTangentForOffset(metric.length * progress)!
        .position;
    canvas.drawCircle(
      point,
      4,
      Paint()..color = const Color(0xffaabfff).withValues(alpha: .5),
    );
  }

  @override
  bool shouldRepaint(_RallyPainter old) =>
      old.progress != progress || old.dark != dark;
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'brand_contours.dart';

/// Original artwork isolated by traced contours for a finite brand reveal.
class BrandOpening extends StatelessWidget {
  const BrandOpening({
    super.key,
    required this.progress,
    this.reducedMotion = false,
    this.onSkip,
  });
  static const duration = Duration(milliseconds: 3000);
  static const reducedDuration = Duration(milliseconds: 450);
  static const wordmark = 'assets/net-z-original-wordmark.png';
  static const background = LinearGradient(
    colors: [Colors.white, Colors.white],
  );
  final double progress;
  final bool reducedMotion;
  final VoidCallback? onSkip;
  double phase(double a, double b) =>
      ((progress - a) / (b - a)).clamp(0.0, 1.0);
  @override
  Widget build(BuildContext context) {
    final t = reducedMotion ? 1.0 : progress.clamp(0.0, 1.0);
    final reveal = reducedMotion
        ? 1.0
        : Curves.easeOut.transform(phase(.04, .18));
    final tagline = reducedMotion
        ? 1.0
        : Curves.easeOutCubic.transform(phase(.70, .88));
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Colors.white),
        if (!reducedMotion && t < .88)
          ExcludeSemantics(child: CustomPaint(painter: BrandLightPainter(t))),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: Semantics(
                label: 'Net Z. Play. Connect. Grow.',
                image: true,
                child: ExcludeSemantics(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Opacity(
                        key: const ValueKey('opening-wordmark'),
                        opacity: reveal,
                        child: AspectRatio(
                          aspectRatio:
                              BrandContours.width / BrandContours.height,
                          child: LayoutBuilder(
                            builder: (context, box) {
                              if (t >= .88) {
                                return Image.asset(
                                  wordmark,
                                  fit: BoxFit.contain,
                                );
                              }
                              final scale = box.maxWidth / BrandContours.width;
                              final travel = Curves.easeInOutCubic.transform(
                                phase(.28, .56),
                              );
                              final assembly = Curves.easeOutCubic.transform(
                                phase(.04, .32),
                              );
                              return Stack(
                                fit: StackFit.expand,
                                clipBehavior: Clip.none,
                                children: [
                                  if (t < .38)
                                    CustomPaint(
                                      painter: BrandContourPainter(t),
                                    ),
                                  for (var i = 0; i < 7; i++)
                                    _piece(i, scale, travel, assembly),
                                  if (t > .62 && t < .86)
                                    ClipPath(
                                      clipper: const BrandShapeClipper(),
                                      child: CustomPaint(
                                        painter: BrandSheenPainter(
                                          phase(.62, .86),
                                        ),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Opacity(
                        opacity: tagline,
                        child: Transform.translate(
                          offset: Offset(0, 8 * (1 - tagline)),
                          child: const Text(
                            'PLAY. CONNECT. GROW.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              height: 1.5,
                              letterSpacing: 2.4,
                              color: Color(0xff67758f),
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (onSkip != null)
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: TextButton(
                  key: const ValueKey('skip-brand-opening'),
                  onPressed: onSkip,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(64, 48),
                    foregroundColor: const Color(0xff526480),
                  ),
                  child: const Text(
                    'Skip intro',
                    style: TextStyle(fontFamily: 'Manrope'),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _piece(int index, double scale, double travel, double assembly) {
    final isSymbol = index >= 4;
    final order = index == 2
        ? 1
        : index > 2
        ? index - 1
        : index;
    final letter = Curves.easeOutCubic.transform(
      phase(.38 + order * .055, .64 + order * .055),
    );
    final opacity = isSymbol
        ? Curves.easeOut.transform(phase(.10, .31))
        : letter;
    const starts = [Offset(-85, -75), Offset(0, 95), Offset(95, 65)];
    final drift = isSymbol
        ? starts[index - 4] * (1 - assembly)
        : Offset(-36 * (1 - letter), 80 * (1 - letter));
    final move = isSymbol
        ? Offset(-618 * (1 - travel), -4 * (1 - travel)) + drift
        : drift;
    final bounds = BrandContours.paths[index].getBounds();
    final center = Alignment(
      bounds.center.dx / BrandContours.width * 2 - 1,
      bounds.center.dy / BrandContours.height * 2 - 1,
    );
    final zCenter = Alignment(
      1704 / BrandContours.width * 2 - 1,
      366 / BrandContours.height * 2 - 1,
    );
    return Opacity(
      opacity: opacity,
      child: Transform.translate(
        offset: move * scale,
        child: Transform.scale(
          scale: isSymbol ? 1 + .45 * (1 - travel) : 1,
          alignment: zCenter,
          child: Transform.rotate(
            angle: isSymbol ? (index == 5 ? -.10 : .12) * (1 - assembly) : 0,
            alignment: center,
            child: ClipPath(
              clipper: BrandShapeClipper(index: index),
              child: Image.asset(wordmark, fit: BoxFit.contain),
            ),
          ),
        ),
      ),
    );
  }
}

/// Masks isolate original image pixels; the settled frame is the intact original.
class BrandShapeClipper extends CustomClipper<Path> {
  const BrandShapeClipper({this.index});
  final int? index;
  @override
  Path getClip(Size size) {
    final result = Path();
    for (final path
        in index == null
            ? BrandContours.paths
            : [BrandContours.paths[index!]]) {
      result.addPath(path, Offset.zero);
    }
    return result.transform(
      Matrix4.diagonal3Values(
        size.width / BrandContours.width,
        size.height / BrandContours.height,
        1,
      ).storage,
    );
  }

  @override
  bool shouldReclip(BrandShapeClipper oldClipper) => oldClipper.index != index;
}

class BrandContourPainter extends CustomPainter {
  const BrandContourPainter(this.progress);
  final double progress;
  @override
  void paint(Canvas canvas, Size size) {
    final trace = (progress / .24).clamp(0.0, 1.0);
    final fade = 1 - ((progress - .18) / .20).clamp(0.0, 1.0);
    final travel = Curves.easeInOutCubic.transform(
      ((progress - .28) / .28).clamp(0.0, 1.0),
    );
    canvas.scale(size.width / BrandContours.width);
    canvas.translate(-618 * (1 - travel), -4 * (1 - travel));
    canvas.translate(1704, 366);
    canvas.scale(1 + .45 * (1 - travel));
    canvas.translate(-1704, -366);
    final pen = Paint()
      ..color = const Color(0xff6555e8).withValues(alpha: .4 * fade)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (final path in BrandContours.paths.skip(4)) {
      for (final metric in path.computeMetrics()) {
        canvas.drawPath(metric.extractPath(0, metric.length * trace), pen);
      }
    }
  }

  @override
  bool shouldRepaint(BrandContourPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class BrandSheenPainter extends CustomPainter {
  const BrandSheenPainter(this.progress);
  final double progress;
  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width * (-.15 + 1.3 * progress);
    final band = Rect.fromLTWH(
      x - size.width * .11,
      0,
      size.width * .22,
      size.height,
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x00ffffff), Color(0x66ffffff), Color(0x00ffffff)],
        ).createShader(band),
    );
  }

  @override
  bool shouldRepaint(BrandSheenPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class BrandLightPainter extends CustomPainter {
  const BrandLightPainter(this.progress);
  final double progress;
  @override
  void paint(Canvas canvas, Size size) {
    final fade = 1 - ((progress - .60) / .28).clamp(0.0, 1.0);
    final radius = math.min(size.width, size.height) * .75;
    for (var i = 0; i < 2; i++) {
      final center = Offset(
        size.width * (i == 0 ? .08 : .95),
        size.height * (i == 0 ? .27 + .1 * progress : .72 - .1 * progress),
      );
      final color = i == 0 ? const Color(0xff10aaff) : const Color(0xff8c4bff);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: .10 * fade),
              color.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }
  }

  @override
  bool shouldRepaint(BrandLightPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

import 'package:flutter/material.dart';

part 'club_design.dart';
part 'motion.dart';

/// Reference density contract: reuse for every new mobile feature.
abstract final class MobileSize {
  static const referenceWidth = 390.0;
  static const gutter = 16.0;
  static const gap = 12.0;
  static const cardRadius = 18.0;
  static const panelPadding = 14.0;
  static const title = 24.0;
  static const sectionTitle = 18.0;
  static const body = 14.0;
  static const caption = 12.0;
  static const primaryTarget = 48.0;
  static const compactTarget = 44.0;
  static const homePromoHeight = 252.0;
  static const categoryHeight = 60.0;
  static const productGap = 8.0;
  static int productColumns(double width, double textScale) =>
      textScale > 1.15 || width < 330 ? 2 : 3;
}

abstract final class Z {
  static const ink = Color(0xff111827);
  static const muted = Color(0xff647084);
  static const blue = Color(0xff1456d8);
  static const violet = Color(0xff1456d8);
  static const lavender = Color(0xffeaf0fd);
  static const background = Color(0xfff6f7fa);
  static const line = Color(0xffe3e7ee);
  static const green = Color(0xff167956);
  static const gradient = LinearGradient(colors: [blue, Color(0xff1143a8)]);
  static const gap = SizedBox(height: MobileSize.gap);
  static const small = SizedBox(height: 8);
  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: blue,
      brightness: Brightness.light,
    ),
    fontFamily: 'Manrope',
    pageTransitionsTheme: PageTransitionsTheme(
      // builders: {
      //   for (final platform in TargetPlatform.values)
      //     platform: const NetzPageTransitions(),
      // },
    ),
    appBarTheme: const AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      foregroundColor: ink,
      backgroundColor: background,
      centerTitle: false,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: lavender,
      side: const BorderSide(color: line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      labelStyle: const TextStyle(
        color: ink,
        fontFamily: 'Manrope',
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 28,
        height: 1.1,
        fontWeight: FontWeight.w600,
        letterSpacing: -.6,
        color: ink,
      ),
      headlineMedium: TextStyle(
        fontSize: MobileSize.title,
        height: 1.16,
        fontWeight: FontWeight.w600,
        letterSpacing: -.4,
        color: ink,
      ),
      titleLarge: TextStyle(
        fontSize: MobileSize.sectionTitle,
        fontWeight: FontWeight.w600,
        letterSpacing: -.2,
        color: ink,
      ),
      titleMedium: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: ink,
      ),
      bodyMedium: TextStyle(
        fontSize: MobileSize.body,
        height: 1.45,
        color: ink,
      ),
      bodySmall: TextStyle(
        fontSize: MobileSize.caption,
        height: 1.4,
        color: muted,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Z.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Z.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: blue, width: 1.5),
      ),
    ),
  );
}

class StoreCategoryRail extends StatelessWidget {
  const StoreCategoryRail({
    super.key,
    required this.selected,
    required this.onSelect,
  });
  final String selected;
  final ValueChanged<String> onSelect;
  static const categories = [
    'All',
    'Rackets',
    'Shuttles',
    'Shoes',
    'Apparel',
    'Accessories',
  ];
  static const icons = [
    Icons.apps_rounded,
    Icons.sports_tennis,
    Icons.sports_tennis_rounded,
    Icons.directions_run_rounded,
    Icons.checkroom_rounded,
    Icons.backpack_rounded,
  ];
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final large = MediaQuery.textScalerOf(context).scale(14) / 14 > 1.15;
      final width = large
          ? 76.0
          : ((box.maxWidth - 30) / 6.25).clamp(52.0, 76.0);
      final row = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var index = 0; index < categories.length; index++) ...[
            if (index > 0) const SizedBox(width: 6),
            SizedBox(
              width: index == categories.length - 1 ? width * 1.35 : width,
              child: Semantics(
                selected: selected == categories[index],
                button: true,
                child: InkWell(
                  onTap: () => onSelect(categories[index]),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    constraints: const BoxConstraints(
                      minHeight: MobileSize.categoryHeight,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: selected == categories[index]
                          ? Z.lavender
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected == categories[index] ? Z.blue : Z.line,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        NetzIcon(
                          icons[index],
                          size: 20,
                          color: selected == categories[index]
                              ? Z.blue
                              : Z.muted,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          categories[index],
                          maxLines: 1,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: selected == categories[index]
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: selected == categories[index]
                                ? Z.blue
                                : Z.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      );
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: row,
      );
    },
  );
}

class Brand extends StatelessWidget {
  const Brand({super.key, this.large = false});
  final bool large;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Net Z · Play. Connect. Grow.',
    child: ExcludeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Net',
                style: TextStyle(
                  fontSize: large ? 32 : 27,
                  height: 1.05,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -.5,
                  color: Z.ink,
                ),
              ),
              const SizedBox(width: 9),
              Image.asset(
                'assets/logo.png',
                width: large ? 44 : 36,
                height: large ? 44 : 36,
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            'Play. Connect. Grow.',
            style: TextStyle(fontSize: large ? 12 : 10, color: Z.muted),
          ),
        ],
      ),
    ),
  );
}

class GradientText extends StatelessWidget {
  const GradientText(this.text, {super.key, this.size = 34});
  final String text;
  final double size;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontSize: size,
      height: 1.08,
      fontWeight: FontWeight.w600,
      letterSpacing: -.5,
      color: Z.blue,
    ),
  );
}

class ActionButton extends StatefulWidget {
  const ActionButton(
    this.label, {
    super.key,
    required this.onTap,
    this.secondary = false,
    this.icon = Icons.arrow_forward_rounded,
  });
  final String label;
  final VoidCallback? onTap;
  final bool secondary;
  final IconData icon;
  @override
  State<ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<ActionButton> {
  bool down = false;
  @override
  Widget build(BuildContext context) => AnimatedScale(
    scale: down ? .975 : 1,
    duration: NetzMotion.reduced(context)
        ? Duration.zero
        : const Duration(milliseconds: 110),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: widget.onTap == null
            ? Z.line
            : widget.secondary
            ? Z.lavender
            : Z.blue,
        borderRadius: BorderRadius.circular(12),
        border: widget.secondary && widget.onTap != null
            ? Border.all(color: Z.blue.withValues(alpha: .16))
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: (value) => setState(() => down = value),
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: MobileSize.primaryTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: AnimatedSwitcher(
                      duration: NetzMotion.duration(context, 180),
                      child: Text(
                        widget.label,
                        key: ValueKey(widget.label),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: widget.secondary
                              ? Z.blue
                              : widget.onTap == null
                              ? Z.muted
                              : Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  NetzIcon(
                    widget.icon,
                    size: 18,
                    color: widget.onTap == null
                        ? Z.muted
                        : widget.secondary
                        ? Z.blue
                        : Colors.white,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.padding = MobileSize.panelPadding,
    this.onTap,
  });
  final Widget child;
  final Color color;
  final double padding;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(MobileSize.cardRadius),
      border: Border.all(color: Z.line),
      boxShadow: [
        BoxShadow(
          color: Z.ink.withValues(alpha: .02),
          blurRadius: 4,
          offset: const Offset(0, 1),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(MobileSize.cardRadius),
        onTap: onTap,
        child: Padding(padding: EdgeInsets.all(padding), child: child),
      ),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(
    this.title, {
    super.key,
    this.action,
    this.label = 'View all',
  });
  final String title, label;
  final VoidCallback? action;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 12),
    child: Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        if (action != null) TextButton(onPressed: action, child: Text(label)),
      ],
    ),
  );
}

class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.color = Z.blue, this.icon});
  final String text;
  final Color color;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .08),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          NetzIcon(icon, size: 14, color: color),
          const SizedBox(width: 4),
        ],
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ),
      ],
    ),
  );
}

class FeatureIcon extends StatelessWidget {
  const FeatureIcon(
    this.icon, {
    super.key,
    this.color = Z.blue,
    this.size = 38,
  });
  final IconData icon;
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color.withValues(alpha: .10),
      borderRadius: BorderRadius.circular(10),
    ),
    child: NetzIcon(icon, color: color, size: size * .52),
  );
}

class ArtBanner extends StatelessWidget {
  const ArtBanner({
    super.key,
    required this.title,
    required this.accent,
    required this.subtitle,
    required this.asset,
    required this.action,
    this.label = 'Explore',
    this.eyebrow = 'Courts and coaching',
    this.height = 210,
  });
  final String title, accent, subtitle, asset, label, eyebrow;
  final VoidCallback action;
  final double height;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              asset,
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xffedf6ff).withValues(alpha: .94),
                    const Color(0xfff2f1ff).withValues(alpha: .6),
                    const Color(0x00f2f1ff),
                  ],
                  stops: const [0, .48, .78],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: .62,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      eyebrow,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Z.blue,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    GradientText(accent, size: 24),
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.45,
                        color: Color(0xff4e5470),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IntrinsicWidth(
                        child: ActionButton(label, onTap: action),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class InfoRow extends StatelessWidget {
  const InfoRow(
    this.title,
    this.detail, {
    super.key,
    this.icon = Icons.chevron_right,
    this.onTap,
    this.color = Z.blue,
  });
  final String title, detail;
  final IconData icon;
  final VoidCallback? onTap;
  final Color color;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Panel(
      onTap: onTap,
      child: Row(
        children: [
          FeatureIcon(icon, color: color, size: 44),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(detail, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          if (onTap != null)
            const NetzIcon(Icons.chevron_right_rounded, color: Z.muted),
        ],
      ),
    ),
  );
}

/// A shallow travelling recess follows the active destination.
class DockPainter extends CustomPainter {
  const DockPainter(this.position, this.active);
  final double position;
  final bool active;
  @override
  void paint(Canvas canvas, Size size) {
    final x = (position + .5) * size.width / 5;
    final path = Path()..moveTo(20, 16);
    if (active) {
      path
        ..lineTo(x - 29, 16)
        ..cubicTo(x - 20, 16, x - 24, 39, x, 39)
        ..cubicTo(x + 24, 39, x + 20, 16, x + 29, 16);
    }
    path
      ..lineTo(size.width - 20, 16)
      ..quadraticBezierTo(size.width, 16, size.width, 36)
      ..lineTo(size.width, size.height - 20)
      ..quadraticBezierTo(size.width, size.height, size.width - 20, size.height)
      ..lineTo(20, size.height)
      ..quadraticBezierTo(0, size.height, 0, size.height - 20)
      ..lineTo(0, 36)
      ..quadraticBezierTo(0, 16, 20, 16)
      ..close();
    canvas.drawShadow(path, Z.ink.withValues(alpha: .12), 9, false);
    canvas.drawPath(path, Paint()..color = Colors.white);
    canvas.drawPath(
      path,
      Paint()
        ..color = Z.line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(DockPainter oldDelegate) =>
      position != oldDelegate.position || active != oldDelegate.active;
}

class WaveNav extends StatelessWidget {
  const WaveNav({super.key, required this.selected, required this.onSelect});
  final int selected;
  final ValueChanged<int> onSelect;
  static const labels = ['Home', 'Venues', 'Games', 'Tournament', 'Academy'];
  static const icons = [
    Icons.home_rounded,
    Icons.sports_tennis_rounded,
    Icons.groups_rounded,
    Icons.emoji_events_rounded,
    Icons.school_rounded,
  ];
  @override
  Widget build(BuildContext context) {
    final duration = NetzMotion.reduced(context)
        ? Duration.zero
        : const Duration(milliseconds: 380);
    final height = 76.0 + (MediaQuery.textScalerOf(context).scale(10) - 10) * 3;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 3, 12, 8),
      child: SizedBox(
        height: height,
        child: LayoutBuilder(
          builder: (context, bounds) {
            final width = bounds.maxWidth / 5;
            return TweenAnimationBuilder<double>(
              key: const ValueKey('nav-travel'),
              tween: Tween<double>(
                begin: selected < 0 ? 0 : selected.toDouble(),
                end: selected < 0 ? 0 : selected.toDouble(),
              ),
              duration: duration,
              curve: Curves.easeOutCubic,
              builder: (context, position, _) => Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: DockPainter(position, selected >= 0),
                    ),
                  ),
                  if (selected >= 0)
                    Positioned(
                      key: const ValueKey('nav-indicator'),
                      left: (position + .5) * width - 21,
                      top: 0,
                      child: IgnorePointer(
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Z.blue,
                            shape: BoxShape.circle,
                            border: Border.all(color: Z.background, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: Z.ink.withValues(alpha: .08),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: AnimatedSwitcher(
                            duration: duration,
                            child: NetzIcon(
                              icons[selected],
                              key: ValueKey(selected),
                              size: 21,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  Row(
                    children: List.generate(
                      5,
                      (i) => Expanded(
                        child: Semantics(
                          label: labels[i],
                          selected: selected == i,
                          button: true,
                          child: ExcludeSemantics(
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(
                                  MobileSize.cardRadius,
                                ),
                                onTap: () => onSelect(i),
                                child: SizedBox(
                                  height: height,
                                  child: Column(
                                    children: [
                                      const SizedBox(height: 23),
                                      AnimatedOpacity(
                                        opacity: selected == i ? 0 : 1,
                                        duration: duration,
                                        child: NetzIcon(
                                          icons[i],
                                          size: 21,
                                          color: Z.muted,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      AnimatedDefaultTextStyle(
                                        duration: duration,
                                        style: TextStyle(
                                          fontFamily: 'Manrope',
                                          fontSize: 10,
                                          fontWeight: selected == i
                                              ? FontWeight.w600
                                              : FontWeight.w500,
                                          color: selected == i
                                              ? Z.blue
                                              : Z.muted,
                                        ),
                                        child: Text(labels[i], maxLines: 1),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Shared photo banner sized from the reference viewport, never a screen bitmap.
class ReferenceBanner extends StatelessWidget {
  const ReferenceBanner({
    super.key,
    required this.title,
    required this.accent,
    required this.copy,
    required this.asset,
    required this.action,
    this.store = false,
  });
  final String title, accent, copy, asset;
  final VoidCallback action;
  final bool store;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
      final base = (box.maxWidth / (store ? 1.9 : 1.75)).clamp(194.0, 240.0);
      return ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          width: box.maxWidth,
          height: base * scale + (scale > 1.15 ? 36 : 0),
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  asset,
                  fit: BoxFit.cover,
                  alignment: Alignment.centerRight,
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xffedf5ff),
                        const Color(0xd9eeefff),
                        const Color(0x00eeefff),
                      ],
                      stops: const [0, .43, .7],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: FractionallySizedBox(
                  widthFactor: .59,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        store ? 'Pro shop' : 'Community',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: Z.blue,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 22,
                          height: 1.08,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -.4,
                        ),
                      ),
                      GradientText(accent, size: 22),
                      const SizedBox(height: 6),
                      Text(
                        copy,
                        style: const TextStyle(
                          fontSize: 11,
                          height: 1.35,
                          color: Color(0xff46506b),
                        ),
                      ),
                      const Spacer(),
                      SizedBox(
                        height: MobileSize.compactTarget,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: InkWell(
                            onTap: action,
                            borderRadius: BorderRadius.circular(10),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Z.blue,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      store ? 'Shop now' : 'Play now',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const NetzIcon(
                                      Icons.arrow_forward,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Legacy Material sport IDs are routing keys only, never rendered as tennis.
/// Keep all sport icons in one vector renderer for consistent 16–28px detail.
class NetzIcon extends StatelessWidget {
  const NetzIcon(this.icon, {super.key, this.size, this.color});
  final IconData? icon;
  final double? size;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final court = icon == Icons.grid_4x4_rounded;
    final coach = icon == Icons.sports_rounded;
    if (court || coach) {
      final theme = IconTheme.of(context);
      final extent = size ?? theme.size ?? 24;
      return SizedBox(
        width: extent,
        height: extent,
        child: CustomPaint(
          painter: ServiceGlyphPainter(
            color ?? theme.color ?? Z.ink,
            court: court,
          ),
        ),
      );
    }
    final racket = icon == Icons.sports_tennis;
    final shuttle = icon == Icons.sports_tennis_rounded || icon == Icons.sports;
    if (!racket && !shuttle) return Icon(icon, size: size, color: color);
    final theme = IconTheme.of(context);
    final extent = size ?? theme.size ?? 24;
    return SizedBox(
      width: extent,
      height: extent,
      child: CustomPaint(
        painter: BadmintonGlyphPainter(
          color ?? theme.color ?? Z.ink,
          racket: racket,
        ),
      ),
    );
  }
}

/// Semantic service symbols: court markings or a coach with a whistle.
class ServiceGlyphPainter extends CustomPainter {
  const ServiceGlyphPainter(this.color, {required this.court});
  final Color color;
  final bool court;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final pen = Paint()
      ..color = color
      ..strokeWidth = 1.65
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (court) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(2, 4, 20, 16),
          const Radius.circular(1.5),
        ),
        pen,
      );
      // Side lines, short-service lines, centre service lines and central net.
      for (final x in [5.0, 9.0, 15.0, 19.0]) {
        canvas.drawLine(Offset(x, 4), Offset(x, 20), pen..strokeWidth = 1.1);
      }
      canvas.drawLine(const Offset(2, 12), const Offset(9, 12), pen);
      canvas.drawLine(const Offset(15, 12), const Offset(22, 12), pen);
      canvas.drawLine(
        const Offset(12, 2.5),
        const Offset(12, 21.5),
        pen..strokeWidth = 1.8,
      );
    } else {
      canvas.drawCircle(const Offset(9, 6), 3.2, pen);
      canvas.drawPath(
        Path()
          ..moveTo(2.5, 21)
          ..lineTo(2.5, 17.5)
          ..cubicTo(2.5, 11, 15.5, 11, 15.5, 17.5)
          ..lineTo(15.5, 21),
        pen,
      );
      canvas.drawPath(
        Path()
          ..moveTo(6.5, 13)
          ..lineTo(9, 17)
          ..lineTo(11.5, 13),
        pen,
      );
      canvas.drawCircle(const Offset(18.5, 18), 2.6, pen);
      canvas.drawPath(
        Path()
          ..moveTo(18.5, 15.4)
          ..lineTo(22, 14)
          ..lineTo(22, 17)
          ..lineTo(21, 18),
        pen,
      );
      canvas.drawLine(const Offset(18, 10.5), const Offset(18, 8.5), pen);
      canvas.drawLine(const Offset(21, 11.5), const Offset(22.5, 10), pen);
    }
  }

  @override
  bool shouldRepaint(ServiceGlyphPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.court != court;
}

class BadmintonGlyphPainter extends CustomPainter {
  const BadmintonGlyphPainter(this.color, {this.racket = false});
  final Color color;
  final bool racket;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final pen = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (racket) {
      canvas.save();
      canvas.translate(12, 12);
      canvas.rotate(.5);
      canvas.translate(-12, -12);
      canvas.drawOval(const Rect.fromLTWH(7, 1.5, 10, 13), pen);
      canvas.drawLine(const Offset(12, 14.5), const Offset(12, 21.5), pen);
      canvas.drawLine(const Offset(10.8, 19), const Offset(10.8, 22), pen);
      canvas.drawLine(const Offset(13.2, 19), const Offset(13.2, 22), pen);
      final string = Paint()
        ..color = color.withValues(alpha: .65)
        ..strokeWidth = .65;
      canvas.save();
      canvas.clipPath(Path()..addOval(const Rect.fromLTWH(7, 1.5, 10, 13)));
      for (final x in [9.0, 11.0, 13.0, 15.0]) {
        canvas.drawLine(Offset(x, 1), Offset(x, 15), string);
      }
      for (final y in [4.0, 6.5, 9.0, 11.5]) {
        canvas.drawLine(Offset(7, y), Offset(17, y), string);
      }
      canvas.restore();
      canvas.restore();
    } else {
      canvas.save();
      canvas.translate(12, 12);
      canvas.rotate(.45);
      canvas.translate(-12, -12);
      final feathers = Path()
        ..moveTo(8, 16)
        ..lineTo(3, 4)
        ..quadraticBezierTo(4, 1, 6, 3)
        ..quadraticBezierTo(8, 0, 10, 2)
        ..quadraticBezierTo(12, 0, 14, 2)
        ..quadraticBezierTo(16, 0, 18, 3)
        ..quadraticBezierTo(20, 1, 21, 4)
        ..lineTo(16, 16)
        ..close();
      canvas.drawPath(feathers, pen);
      canvas.drawLine(const Offset(6, 3), const Offset(10, 16), pen);
      canvas.drawLine(const Offset(12, 2), const Offset(12, 16), pen);
      canvas.drawLine(const Offset(18, 3), const Offset(14, 16), pen);
      canvas.drawLine(const Offset(5.5, 10), const Offset(18.5, 10), pen);
      canvas.drawPath(
        Path()
          ..moveTo(8, 16)
          ..lineTo(8.5, 19)
          ..quadraticBezierTo(12, 24, 15.5, 19)
          ..lineTo(16, 16),
        pen,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(BadmintonGlyphPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.racket != racket;
}

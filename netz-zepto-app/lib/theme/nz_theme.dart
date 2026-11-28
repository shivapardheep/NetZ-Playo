import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

final class NZ {
  NZ._();

  // Brand colors
  static const Color blue = Color(0xFF1456D8);
  static const Color blueTint = Color(0xFFEEF3FF);
  static const Color bg = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF6F7FA);
  static const Color text = Color(0xFF11112A);
  static const Color sub = Color(0xFF737991);
  static const Color border = Color(0xFFE9EAF4);
  static const Color success = Color(0xFF087C63);
  static const Color successTint = Color(0xFFE6F5F1);
  static const Color warning = Color(0xFFB45309);
  static const Color warningTint = Color(0xFFFEF3C7);
  static const Color danger = Color(0xFFDC2626);
  static const Color lime = Color(0xFFB8F02A);
  static const Color divider = Color(0xFFF0F1F5);

  // Accent palette for placeholder cards
  static const List<Color> palette = [
    Color(0xFF1456D8),
    Color(0xFF087C63),
    Color(0xFF6C3CE1),
    Color(0xFFF97316),
    Color(0xFF0891B2),
  ];

  // Spacing
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double base = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double x2l = 32;

  // Shapes
  static BorderRadius get card => const BorderRadius.all(Radius.circular(16));
  static BorderRadius get cardSm => const BorderRadius.all(Radius.circular(12));
  static BorderRadius get chip => const BorderRadius.all(Radius.circular(99));
  static BorderRadius get input => const BorderRadius.all(Radius.circular(12));
  static BorderRadius get button => const BorderRadius.all(Radius.circular(99));

  // Shadows
  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: const Color(0xFF11112A).withValues(alpha: 0.06),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get softShadow => [
        BoxShadow(
          color: const Color(0xFF11112A).withValues(alpha: 0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ];

  static ThemeData build() {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: blue,
        surface: bg,
        surfaceTint: Colors.transparent,
      ),
      scaffoldBackgroundColor: bg,
      textTheme: GoogleFonts.manropeTextTheme(base.textTheme).copyWith(
        displayLarge: GoogleFonts.manrope(
          fontSize: 32,
          fontWeight: FontWeight.w700,
          color: text,
          height: 1.2,
        ),
        headlineLarge: GoogleFonts.manrope(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: text,
        ),
        headlineMedium: GoogleFonts.manrope(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: text,
        ),
        titleLarge: GoogleFonts.manrope(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: text,
        ),
        titleMedium: GoogleFonts.manrope(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: text,
        ),
        bodyLarge: GoogleFonts.manrope(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: text,
        ),
        bodyMedium: GoogleFonts.manrope(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: text,
        ),
        bodySmall: GoogleFonts.manrope(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: sub,
        ),
        labelMedium: GoogleFonts.manrope(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: text,
        ),
        labelSmall: GoogleFonts.manrope(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: sub,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      /*cardTheme: const CardTheme(
        color: bg,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: border, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),*/
      dividerTheme: const DividerThemeData(
        color: divider,
        thickness: 1,
        space: 0,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: blue, width: 1.5),
        ),
        contentPadding:
            EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }
}

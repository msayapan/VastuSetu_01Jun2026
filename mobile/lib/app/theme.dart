import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// VastuSetu brand palette.
///
/// Centralised so screens never hardcode hex values. Mirrors the website
/// (warm orange-brown primary, gold accent, charcoal "Vastu" mark).
class VsColors {
  const VsColors._();

  static const Color primary = Color(0xFFD2691E); // warm orange-brown
  static const Color primaryDark = Color(0xFFA04E15);
  static const Color accent = Color(0xFFFFD700); // gold
  static const Color charcoal = Color(0xFF363636); // "Vastu" charcoal
  static const Color background = Color(0xFFFAF7F2); // off-white
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE8E2D6);
  static const Color textPrimary = Color(0xFF1F1F1F);
  static const Color textSecondary = Color(0xFF6B6B6B);
  static const Color textMuted = Color(0xFF9A9A9A);
  static const Color success = Color(0xFF2E7D5B);
  static const Color danger = Color(0xFFC0392B);
  static const Color warning = Color(0xFFE08E0B);
}

class VsRadius {
  const VsRadius._();
  static const BorderRadius sm = BorderRadius.all(Radius.circular(8));
  static const BorderRadius md = BorderRadius.all(Radius.circular(12));
  static const BorderRadius lg = BorderRadius.all(Radius.circular(20));
  static const BorderRadius pill = BorderRadius.all(Radius.circular(999));
}

class VsSpacing {
  const VsSpacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

ThemeData buildVsTheme() {
  final TextTheme baseText = GoogleFonts.interTextTheme();

  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: VsColors.primary,
    primary: VsColors.primary,
    secondary: VsColors.accent,
    surface: VsColors.surface,
    error: VsColors.danger,
    brightness: Brightness.light,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: VsColors.background,
    splashColor: VsColors.primary.withOpacity(0.08),
    highlightColor: VsColors.primary.withOpacity(0.04),
    textTheme: baseText.apply(
      bodyColor: VsColors.textPrimary,
      displayColor: VsColors.charcoal,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: VsColors.background,
      foregroundColor: VsColors.charcoal,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: baseText.titleLarge?.copyWith(
        color: VsColors.charcoal,
        fontWeight: FontWeight.w600,
        fontSize: 18,
      ),
      iconTheme: const IconThemeData(color: VsColors.charcoal),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: VsColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: const RoundedRectangleBorder(borderRadius: VsRadius.md),
        textStyle: baseText.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: VsColors.primary,
        side: const BorderSide(color: VsColors.primary, width: 1.4),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: const RoundedRectangleBorder(borderRadius: VsRadius.md),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: VsColors.primary),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: VsRadius.md,
        borderSide: const BorderSide(color: VsColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: VsRadius.md,
        borderSide: const BorderSide(color: VsColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: VsRadius.md,
        borderSide: const BorderSide(color: VsColors.primary, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: VsRadius.md,
        borderSide: const BorderSide(color: VsColors.danger),
      ),
      hintStyle: baseText.bodyMedium?.copyWith(color: VsColors.textMuted),
      labelStyle: baseText.bodyMedium?.copyWith(color: VsColors.textSecondary),
    ),
    cardTheme: CardTheme(
      color: VsColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: VsRadius.lg,
        side: const BorderSide(color: VsColors.border),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      side: const BorderSide(color: VsColors.border),
      labelStyle: baseText.bodySmall?.copyWith(color: VsColors.textPrimary),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    ),
    dividerTheme: const DividerThemeData(
      color: VsColors.border,
      thickness: 1,
      space: 1,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: VsColors.primary,
      unselectedItemColor: VsColors.textMuted,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
  );
}

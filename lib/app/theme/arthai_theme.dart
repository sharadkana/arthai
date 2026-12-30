import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ArthAIColors {
  const ArthAIColors._();

  // Brand & Core Surfaces
  static const Color deepNavy = Color(0xFF0B132B);
  static const Color charcoal = Color(0xFF1C2541);
  static const Color slateSurface = Color(0xFF253252);
  static const Color tealAccent = Color(0xFF0D9488);
  static const Color tealBright = Color(0xFF14B8A6);
  static const Color tealSoft = Color(0xFFCCFBF1);

  // Neutrals
  static const Color softGreyBg = Color(0xFFF8FAFC);
  static const Color cardBorderLight = Color(0xFFE2E8F0);
  static const Color cardBorderDark = Color(0xFF2D3A54);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF475569);
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);

  // Semantic (restrained, accessible)
  static const Color success = Color(0xFF16A34A);
  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFD97706);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerSoft = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF2563EB);
  static const Color infoSoft = Color(0xFFDBEAFE);
}

class ArthAITheme {
  const ArthAITheme._();

  static TextStyle numericStyle(TextStyle base) {
    return base.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static ThemeData light() {
    final fontFamily = GoogleFonts.inter().fontFamily;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: ArthAIColors.tealAccent,
      brightness: Brightness.light,
      primary: ArthAIColors.deepNavy,
      onPrimary: Colors.white,
      secondary: ArthAIColors.tealAccent,
      onSecondary: Colors.white,
      surface: Colors.white,
      onSurface: ArthAIColors.textPrimaryLight,
      error: ArthAIColors.danger,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: ArthAIColors.softGreyBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: ArthAIColors.textPrimaryLight,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: ArthAIColors.textPrimaryLight,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: ArthAIColors.cardBorderLight, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ArthAIColors.softGreyBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: ArthAIColors.cardBorderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: ArthAIColors.cardBorderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: ArthAIColors.tealAccent, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ArthAIColors.deepNavy,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: ArthAIColors.cardBorderLight,
        thickness: 1,
        space: 1,
      ),
    );
  }

  static ThemeData dark() {
    final fontFamily = GoogleFonts.inter().fontFamily;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: ArthAIColors.tealBright,
      brightness: Brightness.dark,
      primary: ArthAIColors.tealBright,
      onPrimary: ArthAIColors.deepNavy,
      secondary: ArthAIColors.tealAccent,
      onSecondary: Colors.white,
      surface: ArthAIColors.charcoal,
      onSurface: ArthAIColors.textPrimaryDark,
      error: const Color(0xFFF87171),
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: ArthAIColors.deepNavy,
      appBarTheme: const AppBarTheme(
        backgroundColor: ArthAIColors.charcoal,
        foregroundColor: ArthAIColors.textPrimaryDark,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: ArthAIColors.textPrimaryDark,
        ),
      ),
      cardTheme: CardThemeData(
        color: ArthAIColors.charcoal,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: ArthAIColors.cardBorderDark, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ArthAIColors.deepNavy,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: ArthAIColors.cardBorderDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: ArthAIColors.cardBorderDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: ArthAIColors.tealBright, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ArthAIColors.tealBright,
          foregroundColor: ArthAIColors.deepNavy,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: ArthAIColors.cardBorderDark,
        thickness: 1,
        space: 1,
      ),
    );
  }
}

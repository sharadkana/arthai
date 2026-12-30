import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Color-Psychology-driven Fintech Palette:
/// - Deep Midnight Navy & Slate Indigo: Trust, stability, institutional calm
/// - Emerald Teal: Growth, savings, prosperity, positive cash flow
/// - Indigo Violet: AI intelligence, foresight, wealth projections
/// - Warm Amber: Mindful caution (never panic)
/// - Coral Rose: Restrained overspend / liability signal
class ArthAIColors {
  const ArthAIColors._();

  // Brand & Core Surfaces (Trust & Calm)
  static const Color deepNavy = Color(0xFF0A1128);
  static const Color charcoal = Color(0xFF151E3F);
  static const Color slateSurface = Color(0xFF1E294E);

  // Prosperity & Growth (Emerald / Teal)
  static const Color tealAccent = Color(0xFF0D9488);
  static const Color tealBright = Color(0xFF14B8A6);
  static const Color emeraldGrowth = Color(0xFF10B981);
  static const Color tealSoft = Color(0xFFCCFBF1);

  // Intelligence & Foresight (Violet Indigo)
  static const Color aiIndigo = Color(0xFF6366F1);
  static const Color aiIndigoSoft = Color(0xFFE0E7FF);

  // Neutrals (Mental Clarity)
  static const Color softGreyBg = Color(0xFFF4F7FB);
  static const Color cardBorderLight = Color(0xFFE2E8F0);
  static const Color cardBorderDark = Color(0xFF283558);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF475569);
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);

  // Semantic (Restrained, Accessible)
  static const Color success = Color(0xFF16A34A);
  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFD97706);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color danger = Color(0xFFE11D48);
  static const Color dangerSoft = Color(0xFFFFE4E6);
  static const Color info = Color(0xFF2563EB);
  static const Color infoSoft = Color(0xFFDBEAFE);

  // 3D Hero Gradients
  static const LinearGradient heroWealthGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0A1128),
      Color(0xFF162447),
      Color(0xFF0F4C5C),
    ],
  );

  static const LinearGradient aiInsightGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF1E1B4B),
      Color(0xFF312E81),
      Color(0xFF0F766E),
    ],
  );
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
          fontWeight: FontWeight.w700,
          color: ArthAIColors.textPrimaryLight,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: ArthAIColors.cardBorderLight, width: 1.1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ArthAIColors.softGreyBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: ArthAIColors.cardBorderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: ArthAIColors.cardBorderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: ArthAIColors.tealAccent, width: 1.6),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ArthAIColors.deepNavy,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
      error: const Color(0xFFFB7185),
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
          fontWeight: FontWeight.w700,
          color: ArthAIColors.textPrimaryDark,
        ),
      ),
      cardTheme: CardThemeData(
        color: ArthAIColors.charcoal,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: ArthAIColors.cardBorderDark, width: 1.1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ArthAIColors.deepNavy,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: ArthAIColors.cardBorderDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: ArthAIColors.cardBorderDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: ArthAIColors.tealBright, width: 1.6),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ArthAIColors.tealBright,
          foregroundColor: ArthAIColors.deepNavy,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

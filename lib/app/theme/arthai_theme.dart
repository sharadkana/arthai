import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ArthAI Design System Tokens:
/// - Deep Navy (#060D24 -> #0D1B42) with subtle blue gradients
/// - Emerald Green (#10B981 / #059669) for savings, positive cash flow & health
/// - Gold (#F59E0B / #FBBF24) for wealth highlights & primary emphasis
/// - Coral / Magenta (#E11D48 / #9D174D) for expenses & alerts
/// - Electric Blue (#2563EB / #0EA5E9) for AI & intelligence features
class ArthAIColors {
  const ArthAIColors._();

  // Deep Navy & Layered Surfaces
  static const Color deepNavy = Color(0xFF060D24);
  static const Color navyMid = Color(0xFF0B1638);
  static const Color charcoal = Color(0xFF101D42);
  static const Color slateSurface = Color(0xFF182854);

  // Wealth Gold (Primary Emphasis)
  static const Color gold = Color(0xFFF59E0B);
  static const Color goldBright = Color(0xFFFBBF24);
  static const Color goldSoft = Color(0xFFFEF3C7);

  // Emerald Green (Savings & Financial Health)
  static const Color emeraldGrowth = Color(0xFF10B981);
  static const Color emeraldDeep = Color(0xFF059669);
  static const Color tealAccent = Color(0xFF0D9488);
  static const Color tealBright = Color(0xFF2DD4BF);
  static const Color tealSoft = Color(0xFFCCFBF1);

  // Coral / Magenta (Expenses & Alerts)
  static const Color coral = Color(0xFFF43F5E);
  static const Color magenta = Color(0xFFBE185D);
  static const Color danger = Color(0xFFE11D48);
  static const Color dangerSoft = Color(0xFFFFE4E6);

  // Electric Blue & Violet (AI & Intelligence)
  static const Color electricBlue = Color(0xFF2563EB);
  static const Color electricCyan = Color(0xFF0EA5E9);
  static const Color aiIndigo = Color(0xFF6366F1);
  static const Color violet = Color(0xFF7C3AED);
  static const Color aiIndigoSoft = Color(0xFFE0E7FF);

  // Neutrals
  static const Color softGreyBg = Color(0xFFF2F5FA);
  static const Color cardBorderLight = Color(0xFFE2E8F0);
  static const Color cardBorderDark = Color(0xFF263868);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF475569);
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFFA5B4D4);

  // Semantic
  static const Color success = Color(0xFF10B981);
  static const Color successSoft = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color info = Color(0xFF3B82F6);
  static const Color infoSoft = Color(0xFFDBEAFE);

  // Gradients
  static const LinearGradient darkScaffoldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF060D24),
      Color(0xFF0C1A40),
      Color(0xFF07102B),
    ],
  );

  static const LinearGradient lightScaffoldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFF4F7FC),
      Color(0xFFEBF1FA),
      Color(0xFFF7F9FD),
    ],
  );

  static const LinearGradient heroWealthGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0E2954),
      Color(0xFF133E7C),
      Color(0xFF0C234B),
    ],
  );

  static const LinearGradient goldPillGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFBBF24),
      Color(0xFFF59E0B),
    ],
  );

  static const LinearGradient emeraldActionGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF34D399),
      Color(0xFF059669),
    ],
  );

  static const LinearGradient coralExpenseGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFDB2777),
      Color(0xFF831843),
    ],
  );

  static const LinearGradient electricAiGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF38BDF8),
      Color(0xFF2563EB),
    ],
  );

  static const LinearGradient violetSipGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF8B5CF6),
      Color(0xFF5B21B6),
    ],
  );

  static const LinearGradient aiInsightGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF172554),
      Color(0xFF1E3A8A),
      Color(0xFF0F766E),
    ],
  );
}

class ArthAITheme {
  const ArthAITheme._();

  static const double radiusSm = 12;
  static const double radiusMd = 16;
  static const double radiusLg = 22;

  static TextStyle numericStyle(TextStyle base) {
    return base.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static ThemeData light() {
    final fontFamily = GoogleFonts.inter().fontFamily;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: ArthAIColors.electricBlue,
      brightness: Brightness.light,
      primary: ArthAIColors.deepNavy,
      onPrimary: Colors.white,
      secondary: ArthAIColors.emeraldGrowth,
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
          borderRadius: BorderRadius.circular(radiusMd),
          side: const BorderSide(color: ArthAIColors.cardBorderLight, width: 1.1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSm),
          borderSide: const BorderSide(color: ArthAIColors.cardBorderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSm),
          borderSide: const BorderSide(color: ArthAIColors.cardBorderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSm),
          borderSide:
              const BorderSide(color: ArthAIColors.electricBlue, width: 1.6),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ArthAIColors.deepNavy,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radiusSm)),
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
      seedColor: ArthAIColors.electricCyan,
      brightness: Brightness.dark,
      primary: ArthAIColors.goldBright,
      onPrimary: ArthAIColors.deepNavy,
      secondary: ArthAIColors.emeraldGrowth,
      onSecondary: ArthAIColors.deepNavy,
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
        backgroundColor: ArthAIColors.navyMid,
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
          borderRadius: BorderRadius.circular(radiusMd),
          side: const BorderSide(color: ArthAIColors.cardBorderDark, width: 1.1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ArthAIColors.navyMid,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSm),
          borderSide: const BorderSide(color: ArthAIColors.cardBorderDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSm),
          borderSide: const BorderSide(color: ArthAIColors.cardBorderDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusSm),
          borderSide:
              const BorderSide(color: ArthAIColors.electricCyan, width: 1.6),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ArthAIColors.emeraldGrowth,
          foregroundColor: ArthAIColors.deepNavy,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radiusSm)),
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

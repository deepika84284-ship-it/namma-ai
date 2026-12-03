import 'package:flutter/material.dart';

class NammaColors {
  static const Color primaryGreen = Color(0xFF16834A);
  static const Color deepEmerald = Color(0xFF0F5132);
  static const Color leafGreen = Color(0xFF198754);
  static const Color darkGreen = Color(0xFF075B36);
  static const Color canvas = Color(0xFFF7FAF5);
  static const Color mintBg = Color(0xFFF7FAF5);
  static const Color lightGreen = Color(0xFFE7F5E9);
  static const Color accentYellow = Color(0xFFF5C542);
  static const Color harvestGold = Color(0xFFF5C542);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color hairline = Color(0xFFE2EAE4);
  static const Color textDark = Color(0xFF122318);
  static const Color textMuted = Color(0xFF53695A);
  static const Color errorRed = Color(0xFFB91C1C);
  static const Color errorBg = Color(0xFFFEF2F2);
}

class NammaTheme {
  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: NammaColors.primaryGreen,
      onPrimary: NammaColors.pureWhite,
      primaryContainer: NammaColors.lightGreen,
      onPrimaryContainer: NammaColors.deepEmerald,
      secondary: NammaColors.deepEmerald,
      onSecondary: NammaColors.pureWhite,
      secondaryContainer: Color(0xFFDCFCE7),
      onSecondaryContainer: NammaColors.darkGreen,
      tertiary: NammaColors.leafGreen,
      onTertiary: NammaColors.pureWhite,
      surface: NammaColors.pureWhite,
      onSurface: NammaColors.textDark,
      surfaceContainerHighest: NammaColors.canvas,
      outline: NammaColors.hairline,
      error: NammaColors.errorRed,
      onError: NammaColors.pureWhite,
    );

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: NammaColors.canvas,
      colorScheme: scheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: NammaColors.pureWhite,
        foregroundColor: NammaColors.textDark,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: NammaColors.primaryGreen,
          foregroundColor: NammaColors.pureWhite,
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: NammaColors.primaryGreen,
      ),
      cardTheme: CardThemeData(
        color: NammaColors.pureWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: NammaColors.hairline, width: 1),
        ),
      ),
    );
  }
}

class NammaShadows {
  static List<BoxShadow> get card => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get floating => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.07),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ];
}

import 'package:flutter/material.dart';

class NammaColors {
  static const Color deepEmerald = Color(0xFF0F5132);
  static const Color leafGreen = Color(0xFF198754);
  static const Color primaryGreen = Color(0xFF16834A);
  static const Color darkGreen = Color(0xFF075B36);
  static const Color lightGreen = Color(0xFFE7F5E9);
  static const Color accentYellow = Color(0xFFF5C542);
  static const Color harvestGold = Color(0xFFF59E0B);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color mintBg = Color(0xFFF4F8F5);
  static const Color hairline = Color(0xFFE2EAE4);
  static const Color textDark = Color(0xFF122318);
  static const Color textMuted = Color(0xFF53695A);
}

class NammaShadows {
  static List<BoxShadow> get card => [
        BoxShadow(
          color: NammaColors.deepEmerald.withValues(alpha: 0.06),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.02),
          blurRadius: 4,
          offset: const Offset(0, 1),
        ),
      ];

  static List<BoxShadow> get floating => [
        BoxShadow(
          color: NammaColors.deepEmerald.withValues(alpha: 0.14),
          blurRadius: 26,
          offset: const Offset(0, 10),
        ),
      ];
}

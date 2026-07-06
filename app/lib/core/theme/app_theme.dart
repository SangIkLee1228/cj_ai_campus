import 'package:flutter/material.dart';

import '../../data/models/issue.dart';

/// Color tokens copied from the Figma Make prototype (App.tsx constants).
class AppColors {
  static const accent = Color(0xFF378ADD);
  static const surface1 = Color(0xFFF0F2F5);
  static const surface2 = Color(0xFFFFFFFF);
  static const bgAccent = Color(0xFFE8F0FB);
  static const textMuted = Color(0xFF9999AA);
  static const textSecondary = Color(0xFF555566);
  static const border = Color(0x1A000000);
  static const borderStrong = Color(0xFFCCCCDD);
  static const bodyText = Color(0xFF1A1A2E);

  // BiasBar segments, left to right: progressive - moderate - conservative.
  static const progressive = Color(0xFFB5D4F4);
  static const moderate = Color(0xFFE8E8F0);
  static const conservative = Color(0xFFF7C1C1);

  // MyPage section breakdown pie chart.
  static const sectionEconomy = Color(0xFF378ADD);
  static const sectionPolitics = Color(0xFF7F77DD);
  static const sectionSociety = Color(0xFF5DCAA5);
  static const sectionWorld = Color(0xFFD4537E);
  static const sectionOther = Color(0xFFE0E0EE);
}

Color colorForSide(PoliticalSide side) {
  switch (side) {
    case PoliticalSide.conservative:
      return AppColors.conservative;
    case PoliticalSide.moderate:
      return AppColors.moderate;
    case PoliticalSide.progressive:
      return AppColors.progressive;
  }
}

String labelForSide(PoliticalSide side) {
  switch (side) {
    case PoliticalSide.conservative:
      return '보수';
    case PoliticalSide.moderate:
      return '중도';
    case PoliticalSide.progressive:
      return '진보';
  }
}

ThemeData buildAppTheme() {
  final colorScheme = ColorScheme.fromSeed(seedColor: AppColors.accent);
  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AppColors.surface1,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surface1,
      foregroundColor: AppColors.bodyText,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: AppColors.surface2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: EdgeInsets.zero,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface2,
      indicatorColor: AppColors.bgAccent,
    ),
  );
}

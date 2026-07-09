import 'package:flutter/material.dart';

/// Theme-aware color tokens (derived from the Figma Make prototype's light
/// palette). Access via `context.palette` rather than static constants so
/// values swap correctly between light and dark mode.
class AppPalette extends ThemeExtension<AppPalette> {
  final Color accent;
  final Color surface1;
  final Color surface2;
  final Color bgAccent;
  final Color textMuted;
  final Color textSecondary;
  final Color border;
  final Color borderStrong;
  final Color bodyText;

  // MyPage section breakdown pie chart.
  final Color sectionEconomy;
  final Color sectionPolitics;
  final Color sectionSociety;
  final Color sectionWorld;
  final Color sectionOther;

  const AppPalette({
    required this.accent,
    required this.surface1,
    required this.surface2,
    required this.bgAccent,
    required this.textMuted,
    required this.textSecondary,
    required this.border,
    required this.borderStrong,
    required this.bodyText,
    required this.sectionEconomy,
    required this.sectionPolitics,
    required this.sectionSociety,
    required this.sectionWorld,
    required this.sectionOther,
  });

  factory AppPalette.light() => const AppPalette(
    accent: Color(0xFF2B4BAA),
    surface1: Color(0xFFEEF0FF),
    surface2: Color(0xFFFFFFFF),
    bgAccent: Color(0xFFE4E8FF),
    textMuted: Color(0xFF9999AA),
    textSecondary: Color(0xFF555566),
    border: Color(0x14000000),
    borderStrong: Color(0xFFCCCCDD),
    bodyText: Color(0xFF111111),
    sectionEconomy: Color(0xFF2B4BAA),
    sectionPolitics: Color(0xFF3D5A9E),
    sectionSociety: Color(0xFF5B8FD6),
    sectionWorld: Color(0xFF8BAEE0),
    sectionOther: Color(0xFFC5D3EC),
  );

  factory AppPalette.dark() => const AppPalette(
    accent: Color(0xFF7B93D6),
    surface1: Color(0xFF1B1D2B),
    surface2: Color(0xFF14151C),
    bgAccent: Color(0xFF2A2E45),
    textMuted: Color(0xFF9A9AA8),
    textSecondary: Color(0xFFC2C2CC),
    border: Color(0x1FFFFFFF),
    borderStrong: Color(0xFF3A3C46),
    bodyText: Color(0xFFF2F2F5),
    sectionEconomy: Color(0xFF7B93D6),
    sectionPolitics: Color(0xFF6F84C2),
    sectionSociety: Color(0xFF8FA8DE),
    sectionWorld: Color(0xFFB0C2E8),
    sectionOther: Color(0xFF3A3C46),
  );

  @override
  AppPalette copyWith({
    Color? accent,
    Color? surface1,
    Color? surface2,
    Color? bgAccent,
    Color? textMuted,
    Color? textSecondary,
    Color? border,
    Color? borderStrong,
    Color? bodyText,
    Color? sectionEconomy,
    Color? sectionPolitics,
    Color? sectionSociety,
    Color? sectionWorld,
    Color? sectionOther,
  }) {
    return AppPalette(
      accent: accent ?? this.accent,
      surface1: surface1 ?? this.surface1,
      surface2: surface2 ?? this.surface2,
      bgAccent: bgAccent ?? this.bgAccent,
      textMuted: textMuted ?? this.textMuted,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      bodyText: bodyText ?? this.bodyText,
      sectionEconomy: sectionEconomy ?? this.sectionEconomy,
      sectionPolitics: sectionPolitics ?? this.sectionPolitics,
      sectionSociety: sectionSociety ?? this.sectionSociety,
      sectionWorld: sectionWorld ?? this.sectionWorld,
      sectionOther: sectionOther ?? this.sectionOther,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      accent: l(accent, other.accent),
      surface1: l(surface1, other.surface1),
      surface2: l(surface2, other.surface2),
      bgAccent: l(bgAccent, other.bgAccent),
      textMuted: l(textMuted, other.textMuted),
      textSecondary: l(textSecondary, other.textSecondary),
      border: l(border, other.border),
      borderStrong: l(borderStrong, other.borderStrong),
      bodyText: l(bodyText, other.bodyText),
      sectionEconomy: l(sectionEconomy, other.sectionEconomy),
      sectionPolitics: l(sectionPolitics, other.sectionPolitics),
      sectionSociety: l(sectionSociety, other.sectionSociety),
      sectionWorld: l(sectionWorld, other.sectionWorld),
      sectionOther: l(sectionOther, other.sectionOther),
    );
  }
}

extension AppPaletteX on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}

ThemeData _buildTheme(Brightness brightness, AppPalette palette) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: palette.accent,
    brightness: brightness,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: palette.surface2,
    appBarTheme: AppBarTheme(
      backgroundColor: palette.surface2,
      foregroundColor: palette.bodyText,
      elevation: 0,
      // Material3 기본값은 본문을 스크롤하면 AppBar에 surfaceTint가
      // 오버레이돼 배경색이 미묘하게 변한다. 스크롤 여부와 무관하게
      // backgroundColor(흰색)로 고정되도록 둘 다 끈다.
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: palette.surface2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: EdgeInsets.zero,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: palette.surface2,
      indicatorColor: Colors.transparent,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 10,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          color: selected ? palette.accent : palette.textMuted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? palette.accent : palette.textMuted,
        );
      }),
    ),
    extensions: [palette],
  );
}

ThemeData buildLightTheme() => _buildTheme(Brightness.light, AppPalette.light());

ThemeData buildDarkTheme() => _buildTheme(Brightness.dark, AppPalette.dark());

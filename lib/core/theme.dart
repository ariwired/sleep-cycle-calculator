import 'package:flutter/material.dart';

import '../domain/sleep_quality.dart';

/// Dark-only palette. All foreground colors keep at least WCAG AA contrast
/// (4.5:1) against [background] and the card surfaces.
abstract final class AppColors {
  static const background = Color(0xFF0B0F1A);
  static const seed = Color(0xFF8C9EFF);

  static const ideal = Color(0xFF81C995);
  static const acceptable = Color(0xFFFDD663);
  static const poor = Color(0xFFF28B82);
}

ThemeData buildDarkTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.seed,
    brightness: Brightness.dark,
  ).copyWith(surface: AppColors.background);

  final base = ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.background,
  );

  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: scheme.surfaceContainer,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        textStyle: base.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

extension SleepQualityStyle on SleepQuality {
  Color get color => switch (this) {
    SleepQuality.ideal => AppColors.ideal,
    SleepQuality.acceptable => AppColors.acceptable,
    SleepQuality.poor => AppColors.poor,
  };

  /// Icon shown next to the color so the meaning never relies on color alone.
  IconData get icon => switch (this) {
    SleepQuality.ideal => Icons.check_circle_rounded,
    SleepQuality.acceptable => Icons.warning_amber_rounded,
    SleepQuality.poor => Icons.do_not_disturb_on_rounded,
  };
}

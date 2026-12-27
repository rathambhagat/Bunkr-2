import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'palette.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData build(Color accent) {
    final palette = BunkrPalette(
      accent: accent,
      safe: AppColors.safe,
      warning: AppColors.warning,
      danger: AppColors.danger,
      backgroundTop: AppColors.backgroundTop,
      backgroundBottom: AppColors.backgroundBottom,
      surface: AppColors.surface,
      glassFill: AppColors.glassFill,
      glassBorder: AppColors.glassBorder,
      textPrimary: AppColors.textPrimary,
      textSecondary: AppColors.textSecondary,
      present: AppColors.present,
      absent: AppColors.absent,
      bunk: AppColors.bunk,
      cancel: AppColors.cancel,
      holiday: AppColors.holiday,
      recess: AppColors.recess,
    );

    final base = ThemeData.dark(useMaterial3: true);
    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: Brightness.dark,
    ).copyWith(
      primary: accent,
      secondary: accent,
      surface: palette.surface,
      onSurface: palette.textPrimary,
    );

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.backgroundTop,
      canvasColor: palette.surface,
      splashColor: accent.withOpacity(0.12),
      highlightColor: accent.withOpacity(0.08),
      textTheme: base.textTheme.apply(
        bodyColor: palette.textPrimary,
        displayColor: palette.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: palette.textPrimary,
        titleTextStyle: TextStyle(
          color: palette.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.surface.withOpacity(0.96),
        elevation: 0,
        height: 72,
        indicatorColor: accent.withOpacity(0.22),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(
            color: palette.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? accent : palette.textSecondary,
            size: 24,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.surface,
        contentTextStyle: TextStyle(color: palette.textPrimary),
        behavior: SnackBarBehavior.floating,
      ),
      extensions: [palette],
    );
  }
}

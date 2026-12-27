import 'package:flutter/material.dart';

import 'app_colors.dart';

@immutable
class BunkrPalette extends ThemeExtension<BunkrPalette> {
  final Color accent;
  final Color safe;
  final Color warning;
  final Color danger;
  final Color backgroundTop;
  final Color backgroundBottom;
  final Color surface;
  final Color glassFill;
  final Color glassBorder;
  final Color textPrimary;
  final Color textSecondary;
  final Color present;
  final Color absent;
  final Color bunk;
  final Color cancel;
  final Color holiday;
  final Color recess;

  const BunkrPalette({
    required this.accent,
    required this.safe,
    required this.warning,
    required this.danger,
    required this.backgroundTop,
    required this.backgroundBottom,
    required this.surface,
    required this.glassFill,
    required this.glassBorder,
    required this.textPrimary,
    required this.textSecondary,
    required this.present,
    required this.absent,
    required this.bunk,
    required this.cancel,
    required this.holiday,
    required this.recess,
  });

  factory BunkrPalette.fallback() {
    return const BunkrPalette(
      accent: AppColors.safe,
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
  }

  @override
  BunkrPalette copyWith({
    Color? accent,
    Color? safe,
    Color? warning,
    Color? danger,
    Color? backgroundTop,
    Color? backgroundBottom,
    Color? surface,
    Color? glassFill,
    Color? glassBorder,
    Color? textPrimary,
    Color? textSecondary,
    Color? present,
    Color? absent,
    Color? bunk,
    Color? cancel,
    Color? holiday,
    Color? recess,
  }) {
    return BunkrPalette(
      accent: accent ?? this.accent,
      safe: safe ?? this.safe,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      backgroundTop: backgroundTop ?? this.backgroundTop,
      backgroundBottom: backgroundBottom ?? this.backgroundBottom,
      surface: surface ?? this.surface,
      glassFill: glassFill ?? this.glassFill,
      glassBorder: glassBorder ?? this.glassBorder,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      present: present ?? this.present,
      absent: absent ?? this.absent,
      bunk: bunk ?? this.bunk,
      cancel: cancel ?? this.cancel,
      holiday: holiday ?? this.holiday,
      recess: recess ?? this.recess,
    );
  }

  @override
  BunkrPalette lerp(ThemeExtension<BunkrPalette>? other, double t) {
    if (other is! BunkrPalette) {
      return this;
    }
    return BunkrPalette(
      accent: Color.lerp(accent, other.accent, t)!,
      safe: Color.lerp(safe, other.safe, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      backgroundTop: Color.lerp(backgroundTop, other.backgroundTop, t)!,
      backgroundBottom:
          Color.lerp(backgroundBottom, other.backgroundBottom, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      glassFill: Color.lerp(glassFill, other.glassFill, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      present: Color.lerp(present, other.present, t)!,
      absent: Color.lerp(absent, other.absent, t)!,
      bunk: Color.lerp(bunk, other.bunk, t)!,
      cancel: Color.lerp(cancel, other.cancel, t)!,
      holiday: Color.lerp(holiday, other.holiday, t)!,
      recess: Color.lerp(recess, other.recess, t)!,
    );
  }
}

extension BunkrPaletteContext on BuildContext {
  BunkrPalette get palette =>
      Theme.of(this).extension<BunkrPalette>() ?? BunkrPalette.fallback();
}

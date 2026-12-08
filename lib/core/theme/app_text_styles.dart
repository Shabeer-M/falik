import 'package:falik/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

abstract final class AppTextStyles {
  static TextStyle _style(
    double size,
    FontWeight weight, [
    Color color = AppColors.textPrimary,
  ]) => TextStyle(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: 1.35,
    letterSpacing: 0,
  );

  static TextTheme get textTheme => TextTheme(
    headlineSmall: _style(27, FontWeight.w700),
    titleLarge: _style(18, FontWeight.w600),
    titleMedium: _style(15.5, FontWeight.w500),
    titleSmall: _style(17, FontWeight.w700),
    bodyLarge: _style(15, FontWeight.w400),
    bodyMedium: _style(14, FontWeight.w400),
    bodySmall: _style(12.5, FontWeight.w400, AppColors.textSecondary),
    labelLarge: _style(15, FontWeight.w600),
    labelMedium: _style(12, FontWeight.w600),
    labelSmall: _style(11, FontWeight.w500),
  );
}

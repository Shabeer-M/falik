import 'package:falik/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

@immutable
class AppStatusColors extends ThemeExtension<AppStatusColors> {
  const AppStatusColors({
    this.success = AppColors.success,
    this.successSoft = AppColors.successSoft,
    this.warning = AppColors.warning,
  });

  final Color success;
  final Color successSoft;
  final Color warning;

  @override
  AppStatusColors copyWith({
    Color? success,
    Color? successSoft,
    Color? warning,
  }) => AppStatusColors(
    success: success ?? this.success,
    successSoft: successSoft ?? this.successSoft,
    warning: warning ?? this.warning,
  );

  @override
  AppStatusColors lerp(AppStatusColors? other, double t) {
    if (other == null) return this;
    return AppStatusColors(
      success: Color.lerp(success, other.success, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}

extension AppStatusColorsX on ThemeData {
  AppStatusColors get status =>
      extension<AppStatusColors>() ?? const AppStatusColors();
}

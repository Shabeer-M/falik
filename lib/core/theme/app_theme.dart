import 'package:falik/core/constants/app_spacing.dart';
import 'package:falik/core/theme/app_colors.dart';
import 'package:falik/core/theme/app_status_colors.dart';
import 'package:falik/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const ColorScheme _colorScheme = ColorScheme.light(
    primary: AppColors.textPrimary,
    onPrimary: AppColors.white,
    secondary: AppColors.textPrimary,
    onSecondary: AppColors.white,
    secondaryContainer: AppColors.surfaceMuted,
    onSecondaryContainer: AppColors.textPrimary,
    error: AppColors.error,
    onError: AppColors.white,
    errorContainer: AppColors.errorSoft,
    onErrorContainer: AppColors.error,
    surface: AppColors.white,
    onSurface: AppColors.textPrimary,
    onSurfaceVariant: AppColors.textSecondary,
    surfaceContainerLow: AppColors.surfaceMuted,
    surfaceContainerHighest: AppColors.surfaceMuted,
    outline: AppColors.disabled,
    outlineVariant: AppColors.border,
    surfaceTint: Colors.transparent,
  );

  static ThemeData get light {
    // ThemeData adds the platform font to the type scale; component themes
    // must use that merged version.
    final textTheme = ThemeData(
      colorScheme: _colorScheme,
      textTheme: AppTextStyles.textTheme,
    ).textTheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radius),
    );
    OutlineInputBorder inputBorder(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radius),
      borderSide: BorderSide(color: color),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: _colorScheme,
      textTheme: AppTextStyles.textTheme,
      extensions: const [AppStatusColors()],
      scaffoldBackgroundColor: AppColors.white,
      disabledColor: AppColors.disabled,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: textTheme.titleLarge,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: AppSpacing.lg,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceMuted,
        isDense: true,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.textSecondary,
        ),
        border: inputBorder(AppColors.border),
        enabledBorder: inputBorder(AppColors.border),
        focusedBorder: inputBorder(AppColors.textPrimary),
        errorBorder: inputBorder(AppColors.error),
        focusedErrorBorder: inputBorder(AppColors.error),
        contentPadding: const EdgeInsets.all(AppSpacing.md),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          disabledBackgroundColor: AppColors.disabled,
          shape: shape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          minimumSize: const Size(0, 48),
          side: const BorderSide(color: AppColors.disabled),
          shape: shape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          textStyle: textTheme.labelLarge,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.white,
        showDragHandle: true,
      ),
      badgeTheme: const BadgeThemeData(
        backgroundColor: AppColors.textPrimary,
        textColor: AppColors.white,
      ),
    );
  }
}

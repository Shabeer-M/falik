import 'package:flutter/material.dart';

import '../constants/app_motion.dart';
import '../constants/app_spacing.dart';
import 'pressable_scale.dart';

/// Full-width call to action with press feedback and a loading state.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.loadingLabel = 'Processing',
  });

  final String label;

  /// Pass null to disable the button.
  final VoidCallback? onPressed;
  final bool isLoading;
  final String loadingLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return PressableScale(
      enabled: !isLoading && onPressed != null,
      child: FilledButton(
        // While loading the button keeps its colour but ignores taps.
        style: isLoading
            ? FilledButton.styleFrom(
                disabledBackgroundColor: colors.primary,
                disabledForegroundColor: colors.onPrimary,
              )
            : null,
        onPressed: isLoading ? null : onPressed,
        child: AnimatedSwitcher(
          duration: AppMotion.of(context),
          child: isLoading
              ? Row(
                  key: const ValueKey('loading'),
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox.square(
                      dimension: AppSpacing.md,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.onPrimary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(child: Text(loadingLabel)),
                  ],
                )
              : Text(
                  label,
                  key: const ValueKey('label'),
                  textAlign: TextAlign.center,
                ),
        ),
      ),
    );
  }
}

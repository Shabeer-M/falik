import 'package:falik/core/constants/app_motion.dart';
import 'package:falik/core/constants/app_spacing.dart';
import 'package:flutter/material.dart';

class CheckoutStepIndicator extends StatelessWidget {
  const CheckoutStepIndicator({super.key, this.currentStep = 1});

  final int currentStep;

  static const List<String> _steps = ['Cart', 'Checkout', 'Confirmation'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Semantics(
      label:
          'Step ${currentStep + 1} of ${_steps.length}: '
          '${_steps[currentStep]}',
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (index, name) in _steps.indexed) ...[
            if (index > 0) const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: index <= currentStep ? 1 : 0),
                    duration: AppMotion.of(context, AppMotion.slow),
                    curve: AppMotion.curve,
                    builder: (_, value, _) => LinearProgressIndicator(
                      value: value,
                      minHeight: 3,
                      borderRadius: BorderRadius.circular(AppSpacing.xs),
                      backgroundColor: colors.outlineVariant,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: index <= currentStep
                          ? colors.onSurface
                          : colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

import 'package:falik/core/constants/app_spacing.dart';
import 'package:falik/core/widgets/fade_slide_in.dart';
import 'package:flutter/material.dart';

/// Inline order failure. The basket stays on screen so nothing is lost.
class CheckoutErrorView extends StatelessWidget {
  const CheckoutErrorView({super.key, required this.message, this.onRetry});

  final String message;

  /// Null when sending the same order again cannot succeed.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FadeSlideIn(
      child: Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: theme.colorScheme.errorContainer,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.error_outline, color: theme.colorScheme.error),
              const SizedBox(width: AppSpacing.radius),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "We couldn't place your order",
                      style: theme.textTheme.labelLarge,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(message, style: theme.textTheme.bodyMedium),
                    if (onRetry case final retry?) ...[
                      const SizedBox(height: AppSpacing.sm),
                      OutlinedButton(
                        onPressed: retry,
                        child: const Text('Retry'),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

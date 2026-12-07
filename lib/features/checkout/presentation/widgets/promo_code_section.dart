import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_motion.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_status_colors.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/utils/upper_case_formatter.dart';
import '../../../../core/widgets/smooth_size.dart';
import '../models/promo.dart';
import 'shake.dart';

class PromoCodeSection extends StatelessWidget {
  const PromoCodeSection({
    super.key,
    required this.controller,
    required this.status,
    required this.isApplying,
    required this.discount,
    required this.errorCount,
    required this.onApply,
    required this.onRemove,
    required this.onChanged,
  });

  final TextEditingController controller;
  final PromoStatus status;
  final bool isApplying;
  final int discount;

  /// Increases on every rejected code, to replay the shake.
  final int errorCount;
  final VoidCallback onApply;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  static const int _maxLength = 10;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.local_offer_outlined, size: AppSpacing.page),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Have a promo code?',
                  style: theme.textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.radius),
          SmoothSize(
            child: status == PromoStatus.applied
                ? _AppliedPromo(
                    code: controller.text,
                    discount: discount,
                    onRemove: onRemove,
                  )
                : _buildInput(context),
          ),
        ],
      ),
    );
  }

  Widget _buildInput(BuildContext context) {
    final theme = Theme.of(context);
    final error = switch (status) {
      PromoStatus.invalid => "That code isn't valid.",
      PromoStatus.expired => 'This code has expired.',
      _ => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Shake(
          trigger: errorCount,
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.done,
                  autocorrect: false,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp('[a-zA-Z0-9]')),
                    LengthLimitingTextInputFormatter(_maxLength),
                    const UpperCaseFormatter(),
                  ],
                  // Keeps the feedback visible above the keyboard.
                  scrollPadding: const EdgeInsets.all(AppSpacing.xl * 3),
                  onChanged: (_) => onChanged(),
                  onSubmitted: (_) => onApply(),
                  decoration: InputDecoration(
                    hintText: 'Enter promo code',
                    enabledBorder: error == null
                        ? null
                        : theme.inputDecorationTheme.errorBorder,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              OutlinedButton(
                onPressed: isApplying ? null : onApply,
                child: AnimatedSwitcher(
                  duration: AppMotion.of(context, AppMotion.fast),
                  child: isApplying
                      ? const SizedBox.square(
                          key: ValueKey('applying'),
                          dimension: AppSpacing.md,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Apply', key: ValueKey('apply')),
                ),
              ),
            ],
          ),
        ),
        AnimatedSwitcher(
          duration: AppMotion.of(context),
          child: error == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  key: ValueKey(error),
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Semantics(
                    liveRegion: true,
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: AppSpacing.md,
                          color: theme.colorScheme.error,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            error,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _AppliedPromo extends StatelessWidget {
  const _AppliedPromo({
    required this.code,
    required this.discount,
    required this.onRemove,
  });

  final String code;
  final int discount;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.radius, 4, 4, 4),
      decoration: BoxDecoration(
        color: theme.status.successSoft,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
      ),
      child: Row(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: AppMotion.of(context, AppMotion.slow),
            curve: AppMotion.curve,
            builder: (_, t, child) => Opacity(
              opacity: t,
              child: Transform.scale(scale: t, child: child),
            ),
            child: Icon(Icons.check_circle, color: theme.status.success),
          ),
          const SizedBox(width: AppSpacing.radius),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$code applied', style: theme.textTheme.labelLarge),
                Text(
                  'You save ${formatMoney(discount)}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.status.success,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove promo code',
            onPressed: onRemove,
            icon: const Icon(Icons.close, size: AppSpacing.page),
          ),
        ],
      ),
    );
  }
}

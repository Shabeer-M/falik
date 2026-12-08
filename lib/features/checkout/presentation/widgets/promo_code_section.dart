import 'package:falik/core/constants/app_motion.dart';
import 'package:falik/core/constants/app_spacing.dart';
import 'package:falik/core/theme/app_status_colors.dart';
import 'package:falik/core/utils/money_formatter.dart';
import 'package:falik/core/utils/upper_case_formatter.dart';
import 'package:falik/core/widgets/smooth_size.dart';
import 'package:falik/features/checkout/presentation/widgets/shake.dart';
import 'package:flutter/material.dart';

class PromoCodeSection extends StatelessWidget {
  const PromoCodeSection({
    super.key,
    required this.controller,
    required this.appliedCode,
    required this.discountMinor,
    required this.errorText,
    required this.isValidating,
    required this.errorCount,
    required this.onApply,
    required this.onRemove,
    required this.onChanged,
  });

  final TextEditingController controller;

  /// When set, the input is replaced by a confirmation.
  final String? appliedCode;

  /// In minor units.
  final int discountMinor;
  final String? errorText;
  final bool isValidating;

  /// Increases on every rejected code, to replay the shake.
  final int errorCount;
  final VoidCallback onApply;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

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
            child: switch (appliedCode) {
              final code? => _AppliedPromo(
                code: code,
                discountMinor: discountMinor,
                onRemove: onRemove,
              ),
              null => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Shake(
                    trigger: errorCount,
                    child: _PromoInput(form: this),
                  ),
                  _PromoError(message: errorText),
                ],
              ),
            },
          ),
        ],
      ),
    );
  }
}

class _PromoInput extends StatelessWidget {
  const _PromoInput({required this.form});

  /// Space kept below the field so feedback stays above the keyboard.
  static const double _scrollMargin = AppSpacing.xl * 3;

  final PromoCodeSection form;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: form.controller,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            inputFormatters: const [UpperCaseFormatter()],
            scrollPadding: const EdgeInsets.all(_scrollMargin),
            onChanged: (_) => form.onChanged(),
            onSubmitted: (_) => form.onApply(),
            decoration: InputDecoration(
              hintText: 'Enter promo code',
              enabledBorder: form.errorText == null
                  ? null
                  : theme.inputDecorationTheme.errorBorder,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        OutlinedButton(
          onPressed: form.isValidating ? null : form.onApply,
          child: AnimatedSwitcher(
            duration: AppMotion.of(context, AppMotion.fast),
            child: form.isValidating
                ? const SizedBox.square(
                    key: ValueKey('applying'),
                    dimension: AppSpacing.md,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Apply', key: ValueKey('apply')),
          ),
        ),
      ],
    );
  }
}

class _PromoError extends StatelessWidget {
  const _PromoError({required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedSwitcher(
      duration: AppMotion.of(context),
      child: switch (message) {
        null => const SizedBox(width: double.infinity),
        final text => Padding(
          key: ValueKey(text),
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
                    text,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      },
    );
  }
}

class _AppliedPromo extends StatelessWidget {
  const _AppliedPromo({
    required this.code,
    required this.discountMinor,
    required this.onRemove,
  });

  final String code;
  final int discountMinor;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.radius,
        AppSpacing.xs,
        AppSpacing.xs,
        AppSpacing.xs,
      ),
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
                  'You save ${formatMoney(discountMinor)}',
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

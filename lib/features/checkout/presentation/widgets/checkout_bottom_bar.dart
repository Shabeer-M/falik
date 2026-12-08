import 'package:falik/core/constants/app_breakpoints.dart';
import 'package:falik/core/constants/app_spacing.dart';
import 'package:falik/core/widgets/animated_amount.dart';
import 'package:falik/core/widgets/bottom_panel.dart';
import 'package:falik/core/widgets/primary_button.dart';
import 'package:flutter/material.dart';

class CheckoutBottomBar extends StatelessWidget {
  const CheckoutBottomBar({
    super.key,
    required this.totalMinor,
    required this.onPlaceOrder,
    this.isProcessing = false,
    this.hint,
  });

  /// A short note above the total, e.g. that the order is full.
  final String? hint;

  /// In minor units.
  final int totalMinor;

  /// Null disables the button.
  final VoidCallback? onPlaceOrder;
  final bool isProcessing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isShort =
        MediaQuery.sizeOf(context).height < AppBreakpoints.shortHeight;

    final label = Text('Total', style: theme.textTheme.bodyMedium);
    final amount = AnimatedAmount(
      amountMinor: totalMinor,
      style: theme.textTheme.titleLarge,
    );
    final button = PrimaryButton(
      label: 'Place Order',
      isLoading: isProcessing,
      onPressed: onPlaceOrder,
    );

    // Short screens (landscape) put the total beside the button.
    final layout = isShort
        ? Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [label, amount],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(flex: 2, child: button),
            ],
          )
        : _TallLayout(label: label, amount: amount, button: button);

    return BottomPanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hint case final note?)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text(note, style: theme.textTheme.bodySmall),
            ),
          layout,
        ],
      ),
    );
  }
}

class _TallLayout extends StatelessWidget {
  const _TallLayout({
    required this.label,
    required this.amount,
    required this.button,
  });

  static const double _maxAmountWidth = 200;

  final Widget label;
  final Widget amount;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: label),
            const SizedBox(width: AppSpacing.sm),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxAmountWidth),
              child: FittedBox(fit: BoxFit.scaleDown, child: amount),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.radius),
        button,
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lock_outline,
              size: AppSpacing.radius,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text('Secure checkout', style: theme.textTheme.bodySmall),
            ),
          ],
        ),
      ],
    );
  }
}

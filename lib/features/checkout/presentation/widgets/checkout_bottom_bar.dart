import 'package:flutter/material.dart';

import '../../../../core/constants/app_breakpoints.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/animated_amount.dart';
import '../../../../core/widgets/bottom_panel.dart';
import 'checkout_button.dart';

class CheckoutBottomBar extends StatelessWidget {
  const CheckoutBottomBar({
    super.key,
    required this.total,
    required this.onPlaceOrder,
    this.isProcessing = false,
  });

  final int? total;
  final VoidCallback? onPlaceOrder;
  final bool isProcessing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isShort =
        MediaQuery.sizeOf(context).height < AppBreakpoints.shortHeight;

    final label = Text('Total', style: theme.textTheme.bodyMedium);
    final amount = total == null
        ? Text('—', style: theme.textTheme.titleLarge)
        : AnimatedAmount(amount: total!, style: theme.textTheme.titleLarge);
    final button = CheckoutButton(
      onPressed: onPlaceOrder,
      isProcessing: isProcessing,
    );

    // Short screens (landscape) put the total beside the button.
    if (isShort) {
      return BottomPanel(
        child: Row(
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
        ),
      );
    }

    return BottomPanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: label),
              const SizedBox(width: AppSpacing.sm),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 200),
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
                child: Text(
                  'Secure checkout',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

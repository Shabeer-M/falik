import 'package:flutter/material.dart';

import '../../../../core/constants/app_motion.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_status_colors.dart';
import '../../../../core/widgets/animated_amount.dart';
import '../../../../core/widgets/smooth_size.dart';
import '../models/order_totals.dart';

class OrderSummary extends StatelessWidget {
  const OrderSummary({super.key, required this.totals});

  final OrderTotals totals;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Order summary', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          _Row('Subtotal', AnimatedAmount(amount: totals.subtotal)),
          SmoothSize(
            child: AnimatedSwitcher(
              duration: AppMotion.of(context),
              child: totals.discount == 0
                  ? const SizedBox(width: double.infinity)
                  : _Row(
                      'Discount',
                      AnimatedAmount(
                        amount: totals.discount,
                        prefix: '-',
                        style: TextStyle(color: theme.status.success),
                      ),
                    ),
            ),
          ),
          _Row(
            'Delivery fee',
            totals.delivery == 0
                ? Text('Free', style: TextStyle(color: theme.status.success))
                : AnimatedAmount(amount: totals.delivery),
          ),
          _Row(
            'Tax (${OrderTotals.taxPercent}% GST)',
            AnimatedAmount(amount: totals.tax),
          ),
          const Divider(),
          _Row(
            'Total',
            AnimatedAmount(
              amount: totals.total,
              style: theme.textTheme.headlineSmall,
            ),
            isTotal: true,
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.isTotal = false});

  final String label;
  final Widget value;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: isTotal
                  ? theme.textTheme.titleLarge
                  : theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          // Large amounts shrink instead of overflowing at big text sizes.
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: DefaultTextStyle.merge(
                style: theme.textTheme.bodyMedium,
                child: value,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

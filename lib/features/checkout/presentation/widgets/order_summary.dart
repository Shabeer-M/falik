import 'package:falik/core/constants/app_motion.dart';
import 'package:falik/core/constants/app_spacing.dart';
import 'package:falik/core/theme/app_status_colors.dart';
import 'package:falik/core/widgets/animated_amount.dart';
import 'package:falik/core/widgets/smooth_size.dart';
import 'package:falik/features/checkout/domain/entities/cart.dart';
import 'package:flutter/material.dart';

class OrderSummary extends StatelessWidget {
  const OrderSummary({super.key, required this.cart});

  final Cart cart;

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
          _Row('Subtotal', AnimatedAmount(amountMinor: cart.subtotalMinor)),
          SmoothSize(
            child: AnimatedSwitcher(
              duration: AppMotion.of(context),
              child: cart.discountMinor == 0
                  ? const SizedBox(width: double.infinity)
                  : _Row(
                      'Discount',
                      AnimatedAmount(
                        amountMinor: cart.discountMinor,
                        prefix: '-',
                        style: TextStyle(color: theme.status.success),
                      ),
                    ),
            ),
          ),
          _Row(
            'Delivery fee',
            cart.deliveryFeeMinor == 0
                ? Text('Free', style: TextStyle(color: theme.status.success))
                : AnimatedAmount(amountMinor: cart.deliveryFeeMinor),
          ),
          _Row(
            'VAT (${Cart.vatPercent}%)',
            AnimatedAmount(amountMinor: cart.vatMinor),
          ),
          const Divider(),
          _Row(
            'Total',
            AnimatedAmount(
              amountMinor: cart.totalMinor,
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

  static const double _maxValueWidth = 160;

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
            constraints: const BoxConstraints(maxWidth: _maxValueWidth),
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

import 'package:flutter/material.dart';

import 'package:falik/features/checkout/domain/value_objects/checkout_limits.dart';

import '../../../../core/constants/app_spacing.dart';

class BasketHeader extends StatelessWidget {
  const BasketHeader({
    super.key,
    required this.productCount,
    required this.itemCount,
  });

  final int productCount;
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Your Basket', style: theme.textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Review your items before placing your order.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '$productCount ${productCount == 1 ? 'product' : 'products'} · '
          '$itemCount of ${CheckoutLimits.maxTotalItems} items',
          style: muted?.copyWith(color: theme.colorScheme.onSurface),
        ),
        if (itemCount >= CheckoutLimits.maxTotalItems)
          Text('You have reached the order limit.', style: muted),
      ],
    );
  }
}

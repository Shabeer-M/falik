import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import '../models/product_view_data.dart';
import '../theme/app_status_colors.dart';
import '../utils/money_formatter.dart';

/// Current price, with the original price and discount badge when on sale.
class PriceLabel extends StatelessWidget {
  const PriceLabel({super.key, required this.product});

  final ProductViewData product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Wrap(
      spacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(formatMoney(product.price), style: theme.textTheme.titleSmall),
        if (product.originalPrice case final original?) ...[
          Text(
            formatMoney(original),
            style: theme.textTheme.bodySmall?.copyWith(
              decoration: TextDecoration.lineThrough,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: theme.status.successSoft,
              borderRadius: BorderRadius.circular(AppSpacing.xs),
            ),
            child: Text(
              '${product.discountPercent}% off',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.status.success,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

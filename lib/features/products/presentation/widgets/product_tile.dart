import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/models/product_view_data.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../../core/widgets/price_label.dart';
import '../../../../core/widgets/product_thumbnail.dart';
import '../../../../core/widgets/quantity_stepper.dart';
import '../../../../core/widgets/stock_status_badge.dart';

class ProductTile extends StatelessWidget {
  const ProductTile({
    super.key,
    required this.product,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
  });

  final ProductViewData product;
  final int quantity;

  final VoidCallback? onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProductThumbnail(icon: product.icon, size: 80),
        const SizedBox(width: AppSpacing.radius),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(product.name, style: theme.textTheme.titleMedium),
              Text(product.variant, style: theme.textTheme.bodySmall),
              const SizedBox(height: AppSpacing.xs),
              PriceLabel(product: product),
              StockStatusBadge(stock: product.stock),
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: Alignment.centerRight,
                child: quantity > 0
                    ? QuantityStepper(
                        quantity: quantity,
                        onIncrement: onIncrement,
                        onDecrement: onDecrement,
                      )
                    : PressableScale(
                        enabled: onIncrement != null,
                        child: OutlinedButton.icon(
                          onPressed: onIncrement,
                          icon: const Icon(Icons.add),
                          label: const Text('Add'),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

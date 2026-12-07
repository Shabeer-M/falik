import 'package:flutter/material.dart';

import '../../../../core/constants/app_breakpoints.dart';
import '../../../../core/constants/app_motion.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/models/product_view_data.dart';
import '../../../../core/widgets/animated_amount.dart';
import '../../../../core/widgets/price_label.dart';
import '../../../../core/widgets/product_thumbnail.dart';
import '../../../../core/widgets/quantity_stepper.dart';
import '../../../../core/widgets/smooth_size.dart';
import '../../../../core/widgets/stock_status_badge.dart';

class ProductItemCard extends StatelessWidget {
  const ProductItemCard({
    super.key,
    required this.line,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
    required this.onAdjustStock,
    this.showStockError = false,
  });

  final BasketLine line;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback onRemove;

  /// Lowers the quantity to what is available.
  final VoidCallback onAdjustStock;
  final bool showStockError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final product = line.product;
    final isCompact = MediaQuery.sizeOf(context).width < AppBreakpoints.compact;

    return AnimatedContainer(
      duration: AppMotion.of(context),
      padding: EdgeInsets.all(showStockError ? AppSpacing.sm : 0),
      decoration: BoxDecoration(
        color: showStockError
            ? theme.colorScheme.errorContainer
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProductThumbnail(icon: product.icon, size: isCompact ? 80 : 92),
              const SizedBox(width: AppSpacing.radius),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                style: theme.textTheme.titleMedium,
                              ),
                              Text(
                                product.variant,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Remove ${product.name}',
                          visualDensity: VisualDensity.compact,
                          color: theme.colorScheme.onSurfaceVariant,
                          iconSize: AppSpacing.page,
                          onPressed: onRemove,
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    PriceLabel(product: product),
                    StockStatusBadge(stock: product.stock),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        QuantityStepper(
                          quantity: line.quantity,
                          onIncrement: onIncrement,
                          onDecrement: onDecrement,
                        ),
                        if (line.quantity > 1)
                          AnimatedAmount(
                            amount: line.total,
                            style: theme.textTheme.titleSmall,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          SmoothSize(
            child: showStockError
                ? _StockError(line: line, onAdjust: onAdjustStock)
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _StockError extends StatelessWidget {
  const _StockError({required this.line, required this.onAdjust});

  final BasketLine line;
  final VoidCallback onAdjust;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stock = line.product.stock;
    final message = stock == 0
        ? 'This item just sold out.'
        : 'Only $stock available. You asked for ${line.quantity}.';

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.sm,
        children: [
          Text(
            message,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
          TextButton(
            onPressed: onAdjust,
            child: Text(stock == 0 ? 'Remove item' : 'Update to $stock'),
          ),
        ],
      ),
    );
  }
}

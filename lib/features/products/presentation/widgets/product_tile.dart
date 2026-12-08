import 'package:falik/core/constants/app_spacing.dart';
import 'package:falik/core/utils/money_formatter.dart';
import 'package:falik/core/widgets/product_thumbnail.dart';
import 'package:falik/core/widgets/stock_status_badge.dart';
import 'package:falik/features/checkout/domain/entities/product.dart';
import 'package:falik/features/checkout/presentation/mappers/product_visuals.dart';
import 'package:falik/features/products/presentation/widgets/cart_control.dart';
import 'package:flutter/material.dart';

/// A product as a row in the list view.
class ProductTile extends StatelessWidget {
  const ProductTile({super.key, required this.product, required this.onTap});

  static const double _thumbnail = 96;

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProductThumbnail(
            icon: productIcon(product.id),
            imageUrl: product.thumbnailUrl,
            size: _thumbnail,
          ),
          const SizedBox(width: AppSpacing.radius),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  formatMoney(product.unitPriceMinor),
                  style: theme.textTheme.titleSmall,
                ),
                StockStatusBadge(stock: product.stock),
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: Alignment.centerRight,
                  child: CartControl(product: product),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../constants/app_motion.dart';
import '../constants/app_spacing.dart';
import '../theme/app_status_colors.dart';

/// Coloured dot and label: in stock, low stock or out of stock.
class StockStatusBadge extends StatelessWidget {
  const StockStatusBadge({super.key, required this.stock});

  final int stock;

  static const int _lowStockThreshold = 3;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (color, label) = switch (stock) {
      0 => (theme.colorScheme.error, 'Out of stock'),
      <= _lowStockThreshold => (theme.status.warning, 'Only $stock left'),
      _ => (theme.status.success, 'In stock'),
    };

    return AnimatedSwitcher(
      duration: AppMotion.of(context),
      child: Row(
        key: ValueKey(label),
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: AppSpacing.sm, color: color),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

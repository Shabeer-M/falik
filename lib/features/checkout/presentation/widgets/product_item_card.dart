import 'package:falik/core/constants/app_breakpoints.dart';
import 'package:falik/core/constants/app_motion.dart';
import 'package:falik/core/constants/app_spacing.dart';
import 'package:falik/core/utils/money_formatter.dart';
import 'package:falik/core/widgets/animated_amount.dart';
import 'package:falik/core/widgets/product_thumbnail.dart';
import 'package:falik/core/widgets/quantity_stepper.dart';
import 'package:falik/core/widgets/smooth_size.dart';
import 'package:falik/core/widgets/stock_status_badge.dart';
import 'package:flutter/material.dart';

/// One basket row. Amounts are in minor units.
class ProductItemCard extends StatelessWidget {
  const ProductItemCard({
    super.key,
    required this.name,
    required this.icon,
    this.imageUrl,
    required this.unitPriceMinor,
    required this.lineTotalMinor,
    required this.stock,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
    this.errorMessage,
    this.errorActionLabel,
    this.onErrorAction,
    this.incrementLimit,
    this.limitHint,
  });

  /// Why plus cannot add more, if it cannot.
  final String? incrementLimit;

  /// Shown under the stepper while this item is at its limit.
  final String? limitHint;

  static const double _compactThumbnail = 80;
  static const double _thumbnail = 92;

  final String name;
  final IconData icon;
  final String? imageUrl;
  final int unitPriceMinor;
  final int lineTotalMinor;
  final int stock;
  final int quantity;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback onRemove;

  /// When set, the row is highlighted and shows this message.
  final String? errorMessage;
  final String? errorActionLabel;
  final VoidCallback? onErrorAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isCompact = MediaQuery.sizeOf(context).width < AppBreakpoints.compact;
    final hasError = errorMessage != null;

    return AnimatedContainer(
      duration: AppMotion.of(context),
      padding: EdgeInsets.all(hasError ? AppSpacing.sm : 0),
      decoration: BoxDecoration(
        color: hasError ? colors.errorContainer : colors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProductThumbnail(
                icon: icon,
                imageUrl: imageUrl,
                size: isCompact ? _compactThumbnail : _thumbnail,
              ),
              const SizedBox(width: AppSpacing.radius),
              Expanded(child: _Details(card: this)),
            ],
          ),
          SmoothSize(
            child: switch (errorMessage) {
              final message? => _ItemError(
                message: message,
                actionLabel: errorActionLabel,
                onAction: onErrorAction,
              ),
              null => const SizedBox(width: double.infinity),
            },
          ),
        ],
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.card});

  final ProductItemCard card;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Price and stock sit beside the remove button, so its 48px tap
        // target adds no gap under the name.
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(card.name, style: theme.textTheme.titleMedium),
                  Text(
                    formatMoney(card.unitPriceMinor),
                    style: theme.textTheme.titleSmall,
                  ),
                  StockStatusBadge(stock: card.stock),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Remove ${card.name}',
              color: theme.colorScheme.onSurfaceVariant,
              iconSize: AppSpacing.page,
              onPressed: card.onRemove,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            QuantityStepper(
              quantity: card.quantity,
              onIncrement: card.onIncrement,
              onDecrement: card.onDecrement,
              incrementLimit: card.incrementLimit,
            ),
            if (card.quantity > 1)
              AnimatedAmount(
                amountMinor: card.lineTotalMinor,
                style: theme.textTheme.titleSmall,
              ),
          ],
        ),
        if (card.limitHint case final hint?)
          Text(hint, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

class _ItemError extends StatelessWidget {
  const _ItemError({required this.message, this.actionLabel, this.onAction});

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Semantics(
        liveRegion: true,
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
            if (actionLabel case final label?)
              TextButton(onPressed: onAction, child: Text(label)),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/models/product_view_data.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../core/widgets/bottom_panel.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/product_thumbnail.dart';
import '../widgets/animated_checkmark.dart';

class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({
    super.key,
    required this.lines,
    required this.total,
    this.orderId = 'ORD-2026-10482',
  });

  final List<BasketLine> lines;
  final int total;
  final String orderId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.page),
              children: [
                const SizedBox(height: AppSpacing.xl),
                const Center(child: AnimatedCheckmark()),
                const SizedBox(height: AppSpacing.lg),
                FadeSlideIn(
                  index: 4,
                  child: Column(
                    children: [
                      Text(
                        'Order placed',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Order ID $orderId',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                FadeSlideIn(
                  index: 6,
                  child: Column(
                    children: [
                      for (final line in lines)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.radius,
                          ),
                          child: Row(
                            children: [
                              ProductThumbnail(
                                icon: line.product.icon,
                                size: 52,
                              ),
                              const SizedBox(width: AppSpacing.radius),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      line.product.name,
                                      style: theme.textTheme.titleMedium,
                                    ),
                                    Text(
                                      'Qty ${line.quantity}',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                formatMoney(line.total),
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      const Divider(),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Order total',
                              style: theme.textTheme.titleLarge,
                            ),
                          ),
                          Text(
                            formatMoney(total),
                            style: theme.textTheme.titleLarge,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomPanel(
        child: PrimaryButton(
          label: 'Continue Shopping',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
    );
  }
}

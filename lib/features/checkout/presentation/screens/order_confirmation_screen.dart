import 'package:falik/core/constants/app_spacing.dart';
import 'package:falik/core/utils/money_formatter.dart';
import 'package:falik/core/widgets/bottom_panel.dart';
import 'package:falik/core/widgets/fade_slide_in.dart';
import 'package:falik/core/widgets/primary_button.dart';
import 'package:falik/core/widgets/product_thumbnail.dart';
import 'package:falik/features/checkout/domain/entities/cart_item.dart';
import 'package:falik/features/checkout/domain/entities/order.dart';
import 'package:falik/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:falik/features/checkout/presentation/mappers/product_visuals.dart';
import 'package:falik/features/checkout/presentation/widgets/animated_checkmark.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Receives a snapshot of the placed order, so resetting the basket does not
/// change what is on screen.
class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({
    super.key,
    required this.order,
    required this.items,
  });

  static const double _maxWidth = 480;

  final Order order;
  final List<CartItem> items;

  void _continueShopping(BuildContext context) {
    context.read<CheckoutBloc>().add(const CheckoutReset());
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    // System back must also reset, or the ordered basket would linger.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _continueShopping(context);
      },
      child: Scaffold(
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxWidth),
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.page),
                children: [
                  const SizedBox(height: AppSpacing.xl),
                  const Center(child: AnimatedCheckmark()),
                  const SizedBox(height: AppSpacing.lg),
                  FadeSlideIn(index: 4, child: _Heading(orderId: order.id)),
                  const SizedBox(height: AppSpacing.xl),
                  FadeSlideIn(
                    index: 6,
                    child: _Receipt(items: items, totalMinor: order.totalMinor),
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: BottomPanel(
          child: PrimaryButton(
            label: 'Continue Shopping',
            onPressed: () => _continueShopping(context),
          ),
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Text(
          'Order placed',
          textAlign: TextAlign.center,
          style: textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Order ID $orderId',
          textAlign: TextAlign.center,
          style: textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _Receipt extends StatelessWidget {
  const _Receipt({required this.items, required this.totalMinor});

  final List<CartItem> items;

  /// The amount the backend charged, in minor units.
  final int totalMinor;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleLarge;

    return Column(
      children: [
        for (final item in items) _ReceiptLine(item: item),
        const Divider(),
        Row(
          children: [
            Expanded(child: Text('Order total', style: style)),
            Text(formatMoney(totalMinor), style: style),
          ],
        ),
      ],
    );
  }
}

class _ReceiptLine extends StatelessWidget {
  const _ReceiptLine({required this.item});

  static const double _thumbnail = 52;

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.radius),
      child: Row(
        children: [
          ProductThumbnail(
            icon: productIcon(item.product.id),
            imageUrl: item.product.thumbnailUrl,
            size: _thumbnail,
          ),
          const SizedBox(width: AppSpacing.radius),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.product.name, style: textTheme.titleMedium),
                Text('Qty ${item.quantity}', style: textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(formatMoney(item.lineTotalMinor), style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}

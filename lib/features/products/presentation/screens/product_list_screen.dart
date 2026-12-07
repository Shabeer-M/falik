import 'package:flutter/material.dart';

import 'package:falik/features/checkout/domain/value_objects/checkout_limits.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/models/product_view_data.dart';
import '../../../../core/widgets/animated_amount.dart';
import '../../../../core/widgets/bottom_panel.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/status_view.dart';
import '../widgets/product_tile.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({
    super.key,
    required this.onViewBasket,
    this.initialLines = dummyBasket,
    this.showLoadError = false,
  });

  final void Function(
    List<BasketLine> lines,
    ValueChanged<List<BasketLine>> onChanged,
  )
  onViewBasket;
  final List<BasketLine> initialLines;
  final bool showLoadError;

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late final Map<String, int> _quantities = {
    for (final line in widget.initialLines) line.product.id: line.quantity,
  };
  late bool _showLoadError = widget.showLoadError;

  List<BasketLine> get _lines => [
    for (final product in dummyProducts)
      if ((_quantities[product.id] ?? 0) > 0)
        BasketLine(product, _quantities[product.id]!),
  ];

  int get _itemCount => _quantities.values.fold(0, (sum, q) => sum + q);

  void _setQuantity(String id, int quantity) =>
      setState(() => _quantities[id] = quantity);

  void _replaceBasket(List<BasketLine> lines) => setState(() {
    _quantities
      ..clear()
      ..addEntries(lines.map((l) => MapEntry(l.product.id, l.quantity)));
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = _lines.fold(0, (sum, line) => sum + line.total);

    return Scaffold(
      appBar: AppBar(title: const Text('Shop')),
      body: SafeArea(
        bottom: false,
        child: _showLoadError
            ? StatusView(
                icon: Icons.cloud_off_outlined,
                title: "Couldn't load products",
                message: 'Check your connection and try again.',
                actionLabel: 'Retry',
                onAction: () => setState(() => _showLoadError = false),
              )
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.page),
                    itemCount: dummyProducts.length,
                    separatorBuilder: (_, _) => const Divider(),
                    itemBuilder: (context, index) {
                      final product = dummyProducts[index];
                      final quantity = _quantities[product.id] ?? 0;
                      final canAdd =
                          product.stock > 0 &&
                          quantity < CheckoutLimits.maxItemQuantity &&
                          _itemCount < CheckoutLimits.maxTotalItems;

                      return FadeSlideIn(
                        index: index,
                        child: ProductTile(
                          product: product,
                          quantity: quantity,
                          onIncrement: canAdd
                              ? () => _setQuantity(product.id, quantity + 1)
                              : null,
                          onDecrement: () =>
                              _setQuantity(product.id, quantity - 1),
                        ),
                      );
                    },
                  ),
                ),
              ),
      ),
      bottomNavigationBar: _showLoadError
          ? null
          : BottomPanel(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$_itemCount ${_itemCount == 1 ? 'item' : 'items'}',
                          style: theme.textTheme.bodySmall,
                        ),
                        AnimatedAmount(
                          amount: total,
                          style: theme.textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: PrimaryButton(
                      label: 'View basket',
                      onPressed: () =>
                          widget.onViewBasket(_lines, _replaceBasket),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

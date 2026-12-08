import 'package:falik/features/checkout/domain/entities/cart_item.dart';
import 'package:falik/features/checkout/domain/value_objects/checkout_limits.dart';
import 'package:falik/features/checkout/domain/value_objects/quantity_limit.dart';
import 'package:falik/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:falik/features/checkout/presentation/mappers/checkout_message_mapper.dart';
import 'package:falik/features/checkout/presentation/mappers/product_visuals.dart';
import 'package:falik/features/checkout/presentation/widgets/product_item_card.dart';
import 'package:falik/features/checkout/presentation/widgets/remove_item_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

typedef _ItemView = ({
  CartItem? item,
  QuantityLimitReason? limit,
  String? errorMessage,
});

_ItemView _viewOf(CheckoutState state, String productId) {
  final item = state.cart.items
      .where((item) => item.product.id == productId)
      .firstOrNull;
  final adjustment = state.stockAdjustment;
  final violation = state.violations
      .where((violation) => violation.productId == productId)
      .firstOrNull;

  return (
    item: item,
    limit: item == null ? null : state.limitFor(item.product),
    errorMessage: adjustment?.productId == productId
        ? 'Quantity updated to match the stock left.'
        : violation?.toMessage(products: state.products),
  );
}

class BasketItemSection extends StatelessWidget {
  const BasketItemSection({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CheckoutBloc, CheckoutState>(
      // Ignoring states without the item keeps its last appearance while it
      // animates out.
      buildWhen: (previous, current) =>
          current.isInCart(productId) &&
          _viewOf(previous, productId) != _viewOf(current, productId),
      builder: (context, state) {
        final view = _viewOf(state, productId);
        final item = view.item;
        if (item == null) return const SizedBox.shrink();
        return _ItemCard(item: item, view: view);
      },
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.item, required this.view});

  final CartItem item;
  final _ItemView view;

  Future<void> _confirmRemove(BuildContext context) async {
    final bloc = context.read<CheckoutBloc>();
    if (await confirmRemoveItem(context, item.product.name)) {
      bloc.add(ItemRemoved(item.product.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CheckoutBloc>();
    final id = item.product.id;

    return ProductItemCard(
      name: item.product.name,
      icon: productIcon(id),
      imageUrl: item.product.thumbnailUrl,
      unitPriceMinor: item.product.unitPriceMinor,
      lineTotalMinor: item.lineTotalMinor,
      stock: item.product.stock,
      quantity: item.quantity,
      onIncrement: () => bloc.add(ItemQuantityIncremented(id)),
      incrementLimit: view.limit?.toMessage(stock: item.product.stock),
      limitHint: view.limit?.itemHint(stock: item.product.stock),
      onDecrement: item.quantity > CheckoutLimits.minItemQuantity
          ? () => bloc.add(ItemQuantityDecremented(id))
          : () => _confirmRemove(context),
      onRemove: () => _confirmRemove(context),
      errorMessage: view.errorMessage,
    );
  }
}

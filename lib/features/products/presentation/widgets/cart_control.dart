import 'package:falik/core/widgets/quantity_stepper.dart';
import 'package:falik/features/checkout/domain/entities/product.dart';
import 'package:falik/features/checkout/domain/value_objects/checkout_limits.dart';
import 'package:falik/features/checkout/domain/value_objects/quantity_limit.dart';
import 'package:falik/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:falik/features/checkout/presentation/mappers/checkout_message_mapper.dart';
import 'package:falik/features/products/presentation/widgets/add_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


class CartControl extends StatelessWidget {
  const CartControl({
    super.key,
    required this.product,
    this.alignment = CrossAxisAlignment.end,
  });

  final Product product;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CheckoutBloc>();
    final id = product.id;

    return BlocSelector<
      CheckoutBloc,
      CheckoutState,
      (int, QuantityLimitReason?)
    >(
      selector: (state) => (state.quantityOf(id), state.limitFor(product)),
      builder: (context, selected) {
        final (quantity, limit) = selected;
        final isSoldOut = product.stock == 0;
        final message = limit?.toMessage(stock: product.stock);

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: alignment,
          children: [
            if (quantity > 0)
              QuantityStepper(
                quantity: quantity,
                // At a limit this still dispatches, so the Bloc can say why not.
                onIncrement: () => bloc.add(ItemQuantityIncremented(id)),
                // Taking away the last one removes the product.
                onDecrement: () => bloc.add(
                  quantity > CheckoutLimits.minItemQuantity
                      ? ItemQuantityDecremented(id)
                      : ItemRemoved(id),
                ),
                incrementLimit: message,
              )
            else
              AddButton(
                onAdd: isSoldOut ? null : () => bloc.add(ItemAdded(id)),
                limit: message,
              ),
            // The stock badge already says a sold-out product is unavailable.
            if (!isSoldOut)
              if (limit?.itemHint(stock: product.stock) case final hint?)
                Text(
                  hint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
          ],
        );
      },
    );
  }
}

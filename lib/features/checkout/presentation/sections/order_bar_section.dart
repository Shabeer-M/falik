import 'package:falik/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:falik/features/checkout/presentation/mappers/checkout_message_mapper.dart';
import 'package:falik/features/checkout/presentation/widgets/checkout_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

typedef _BarView = ({
  int totalMinor,
  bool isEmpty,
  bool isFull,
  bool canPlace,
  bool isSending,
});

class OrderBarSection extends StatelessWidget {
  const OrderBarSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<CheckoutBloc, CheckoutState, _BarView>(
      selector: (state) => (
        totalMinor: state.cart.totalMinor,
        isEmpty: state.cart.isEmpty,
        isFull: !state.canIncrementTotal,
        canPlace: state.canPlaceOrder,
        isSending: state.isSubmitting,
      ),
      builder: (context, view) => view.isEmpty
          ? const SizedBox.shrink()
          : CheckoutBottomBar(
              totalMinor: view.totalMinor,
              isProcessing: view.isSending,
              hint: view.isFull ? orderLimitMessage : null,
              onPlaceOrder: view.canPlace
                  ? () {
                      FocusScope.of(context).unfocus();
                      context.read<CheckoutBloc>().add(const OrderSubmitted());
                    }
                  : null,
            ),
    );
  }
}

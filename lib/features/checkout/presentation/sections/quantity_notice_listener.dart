import 'package:falik/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:falik/features/checkout/presentation/mappers/checkout_message_mapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Shows a SnackBar when an increase is refused.
///
/// Shop stays mounted underneath Checkout, so only the screen on top reacts;
/// otherwise every notice would appear twice.
class QuantityNoticeListener extends StatelessWidget {
  const QuantityNoticeListener({super.key, required this.child});

  final Widget child;

  void _show(BuildContext context, CheckoutState state) {
    final notice = state.quantityNotice;
    final isOnTop = ModalRoute.of(context)?.isCurrent ?? true;
    if (notice == null || !isOnTop) return;

    final stock = state.products
        .where((product) => product.id == notice.productId)
        .fold(0, (_, product) => product.stock);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(notice.reason.toMessage(stock: stock)),
        ),
      );
    context.read<CheckoutBloc>().add(const QuantityNoticeConsumed());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CheckoutBloc, CheckoutState>(
      listenWhen: (previous, current) =>
          current.quantityNotice != null &&
          previous.quantityNotice?.id != current.quantityNotice?.id,
      listener: _show,
      child: child,
    );
  }
}

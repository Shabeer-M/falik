import 'package:falik/core/constants/app_spacing.dart';
import 'package:falik/core/result/failures.dart';
import 'package:falik/features/checkout/domain/failures/checkout_failure.dart';
import 'package:falik/features/checkout/domain/rules/rule_violation.dart';
import 'package:falik/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:falik/features/checkout/presentation/mappers/checkout_message_mapper.dart';
import 'package:falik/features/checkout/presentation/sections/basket_item_section.dart';
import 'package:falik/features/checkout/presentation/widgets/checkout_error_view.dart';
import 'package:falik/features/checkout/presentation/widgets/product_list.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

List<String> _productIds(CheckoutState state) => [
  for (final item in state.cart.items) item.product.id,
];

class BasketSection extends StatelessWidget {
  const BasketSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _OrderFailure(),
        const _BasketViolations(),
        BlocBuilder<CheckoutBloc, CheckoutState>(
          buildWhen: (previous, current) =>
              !listEquals(_productIds(previous), _productIds(current)),
          builder: (context, state) => ProductList(
            productIds: _productIds(state),
            itemBuilder: (id) => BasketItemSection(productId: id),
          ),
        ),
      ],
    );
  }
}

class _OrderFailure extends StatelessWidget {
  const _OrderFailure();

  /// Whether to offer Retry; null when the failure is shown elsewhere.
  static bool? _canRetry(Failure failure) => switch (failure) {
    final CheckoutFailure checkout => switch (checkout) {
      InsufficientStockFailure() => null,
      InvalidPromoFailure() || ValidationFailure() => false,
    },
    // Network, server and anything unexpected may work a second time.
    _ => true,
  };

  static String _message(Failure failure, CheckoutState state) {
    final message = failure.toMessage(products: state.products);
    return failure is InvalidPromoFailure
        ? '$message It was removed, so check the total and order again.'
        : message;
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<CheckoutBloc, CheckoutState, Failure?>(
      selector: (state) => state.submissionFailure,
      builder: (context, failure) {
        if (failure == null) return const SizedBox.shrink();
        final canRetry = _canRetry(failure);
        if (canRetry == null) return const SizedBox.shrink();

        final bloc = context.read<CheckoutBloc>();
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: CheckoutErrorView(
            message: _message(failure, bloc.state),
            onRetry: canRetry ? () => bloc.add(const OrderSubmitted()) : null,
          ),
        );
      },
    );
  }
}

/// Rule violations that do not belong to a single item. An empty basket has
/// its own screen state, so it is not repeated here.
class _BasketViolations extends StatelessWidget {
  const _BasketViolations();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocSelector<CheckoutBloc, CheckoutState, String>(
      selector: (state) => [
        for (final violation in state.violations)
          if (violation.productId == null &&
              violation.type != ViolationType.emptyCart)
            violation.toMessage(),
      ].join('\n'),
      builder: (context, message) => message.isEmpty
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Text(
                message,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
    );
  }
}

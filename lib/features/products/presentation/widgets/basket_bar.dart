import 'package:falik/core/constants/app_spacing.dart';
import 'package:falik/core/navigation/fade_slide_route.dart';
import 'package:falik/core/widgets/animated_amount.dart';
import 'package:falik/core/widgets/bottom_panel.dart';
import 'package:falik/core/widgets/primary_button.dart';
import 'package:falik/features/checkout/domain/value_objects/checkout_limits.dart';
import 'package:falik/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:falik/features/checkout/presentation/mappers/checkout_message_mapper.dart';
import 'package:falik/features/checkout/presentation/screens/checkout_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BasketBar extends StatelessWidget {
  const BasketBar({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return BlocSelector<CheckoutBloc, CheckoutState, (bool, int, int)>(
      selector: (state) => (
        state.catalogStatus == CatalogStatus.ready,
        state.cart.totalQuantity,
        state.cart.totalMinor,
      ),
      builder: (context, selected) {
        final (isReady, count, total) = selected;
        if (!isReady) return const SizedBox.shrink();

        final row = Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$count ${count == 1 ? 'item' : 'items'}',
                    style: textTheme.bodySmall,
                  ),
                  AnimatedAmount(
                    amountMinor: total,
                    style: textTheme.titleLarge,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: PrimaryButton(
                label: 'View basket',
                onPressed: () => Navigator.of(
                  context,
                ).push(fadeSlideRoute<void>(context, const CheckoutScreen())),
              ),
            ),
          ],
        );

        return BottomPanel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (count >= CheckoutLimits.maxTotalItems)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Text(orderLimitMessage, style: textTheme.bodySmall),
                ),
              row,
            ],
          ),
        );
      },
    );
  }
}

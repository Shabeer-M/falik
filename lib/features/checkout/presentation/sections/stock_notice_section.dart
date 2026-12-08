import 'package:falik/core/constants/app_spacing.dart';
import 'package:falik/core/theme/app_status_colors.dart';
import 'package:falik/features/checkout/presentation/bloc/checkout_bloc.dart';
import 'package:falik/features/checkout/presentation/mappers/checkout_message_mapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StockNoticeSection extends StatelessWidget {
  const StockNoticeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocSelector<CheckoutBloc, CheckoutState, StockAdjustment?>(
      selector: (state) => state.stockAdjustment,
      builder: (context, adjustment) {
        if (adjustment == null) return const SizedBox.shrink();

        return Semantics(
          liveRegion: true,
          child: Container(
            margin: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.sm,
              AppSpacing.page,
              0,
            ),
            padding: const EdgeInsets.all(AppSpacing.radius),
            decoration: BoxDecoration(
              color: theme.colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.inventory_2_outlined, color: theme.status.warning),
                const SizedBox(width: AppSpacing.radius),
                Expanded(
                  child: Text(
                    adjustment.toMessage(),
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Dismiss stock notice',
                  onPressed: () => context.read<CheckoutBloc>().add(
                    const StockNoticeDismissed(),
                  ),
                  icon: const Icon(Icons.close, size: AppSpacing.page),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

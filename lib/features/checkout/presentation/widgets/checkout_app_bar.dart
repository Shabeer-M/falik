import 'package:falik/core/constants/app_spacing.dart';
import 'package:falik/core/widgets/animated_count.dart';
import 'package:falik/core/widgets/pressable_scale.dart';
import 'package:flutter/material.dart';

class CheckoutAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CheckoutAppBar({
    super.key,
    required this.itemCount,
    required this.onBagTap,
    this.actions = const [],
  });

  final int itemCount;
  final VoidCallback onBagTap;

  /// Extra actions shown before the bag.
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBar(
      leading: IconButton(
        tooltip: 'Back',
        onPressed: () => Navigator.of(context).maybePop(),
        icon: const Icon(Icons.arrow_back),
      ),
      title: const Text('Checkout'),
      actions: [
        ...actions,
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.sm),
          child: PressableScale(
            scale: 0.85,
            child: IconButton(
              tooltip: '$itemCount items in basket',
              onPressed: onBagTap,
              icon: Badge(
                isLabelVisible: itemCount > 0,
                label: AnimatedCount(
                  value: itemCount,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onPrimary,
                  ),
                ),
                child: const Icon(Icons.shopping_bag_outlined),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:falik/core/widgets/status_view.dart';
import 'package:flutter/material.dart';

class EmptyBasketView extends StatelessWidget {
  const EmptyBasketView({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => StatusView(
    icon: Icons.shopping_bag_outlined,
    title: 'Your basket is empty',
    message: "You haven't added any products yet.",
    actionLabel: 'Continue Shopping',
    onAction: onContinue,
  );
}

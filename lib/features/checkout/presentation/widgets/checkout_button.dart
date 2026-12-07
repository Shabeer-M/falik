import 'package:flutter/material.dart';

import '../../../../core/widgets/primary_button.dart';

class CheckoutButton extends StatelessWidget {
  const CheckoutButton({
    super.key,
    required this.onPressed,
    this.isProcessing = false,
  });

  final VoidCallback? onPressed;
  final bool isProcessing;

  @override
  Widget build(BuildContext context) => PrimaryButton(
    label: 'Place Order',
    isLoading: isProcessing,
    onPressed: onPressed,
  );
}

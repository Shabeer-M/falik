import 'package:falik/core/constants/app_spacing.dart';
import 'package:falik/core/widgets/animated_count.dart';
import 'package:falik/core/widgets/pressable_scale.dart';
import 'package:flutter/material.dart';

class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onIncrement,
    required this.onDecrement,
    this.incrementLimit,
  });

  /// When set, plus looks muted and this explains why. It stays tappable so
  /// the tap can be answered instead of doing nothing.
  final String? incrementLimit;

  final int quantity;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(AppSpacing.xl),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepButton(
            icon: Icons.remove,
            tooltip: quantity > 1 ? 'Decrease quantity' : 'Remove from basket',
            onPressed: onDecrement,
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: AppSpacing.lg),
            child: Center(
              widthFactor: 1,
              child: AnimatedCount(
                value: quantity,
                style: theme.textTheme.labelLarge,
              ),
            ),
          ),
          _StepButton(
            icon: Icons.add,
            tooltip: incrementLimit ?? 'Increase quantity',
            onPressed: onIncrement,
            isMuted: incrementLimit != null,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.isMuted = false,
  });

  final bool isMuted;
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      enabled: onPressed != null,
      scale: 0.85,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        iconSize: AppSpacing.page,
        color: isMuted ? Theme.of(context).colorScheme.onSurfaceVariant : null,
        icon: Icon(icon),
      ),
    );
  }
}

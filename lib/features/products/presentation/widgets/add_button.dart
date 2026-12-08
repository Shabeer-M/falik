import 'package:falik/core/widgets/pressable_scale.dart';
import 'package:flutter/material.dart';

class AddButton extends StatelessWidget {
  const AddButton({super.key, required this.onAdd, required this.limit});

  final VoidCallback? onAdd;

  final String? limit;

  @override
  Widget build(BuildContext context) {
    final button = PressableScale(
      enabled: onAdd != null,
      child: OutlinedButton.icon(
        style: limit == null
            ? null
            : OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        onPressed: onAdd,
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );

    return switch (limit) {
      final message? when onAdd != null => Tooltip(
        message: message,
        child: button,
      ),
      _ => button,
    };
  }
}

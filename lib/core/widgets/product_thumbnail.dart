import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';

/// Placeholder for a product image.
class ProductThumbnail extends StatelessWidget {
  const ProductThumbnail({super.key, required this.icon, this.size = 88});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Icon(icon, size: size * 0.45, color: colors.onSurface),
    );
  }
}

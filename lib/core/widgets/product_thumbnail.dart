import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import 'product_image.dart';

class ProductThumbnail extends StatelessWidget {
  const ProductThumbnail({
    super.key,
    required this.icon,
    this.imageUrl,
    this.size = 88,
  });

  final IconData icon;
  final String? imageUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: SizedBox.square(
        dimension: size,
        child: ProductImage(icon: icon, url: imageUrl),
      ),
    );
  }
}

import 'package:flutter/material.dart';


class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.icon, this.url});

  final IconData icon;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ColoredBox(
      color: colors.surfaceContainerHighest,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final side = constraints.biggest.shortestSide;
          final placeholder = Center(
            child: Icon(icon, size: side * 0.45, color: colors.onSurface),
          );
          final source = url;
          if (source == null) return placeholder;

          return Image.network(
            source,
            fit: BoxFit.contain,
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            // Decode at display size, so long lists stay light on memory.
            cacheWidth: (side * MediaQuery.devicePixelRatioOf(context)).round(),
            excludeFromSemantics: true,
            frameBuilder: (_, image, frame, wasSynchronous) =>
                wasSynchronous || frame != null ? image : placeholder,
            errorBuilder: (_, _, _) => placeholder,
          );
        },
      ),
    );
  }
}

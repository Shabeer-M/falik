import 'package:flutter/material.dart';

import 'package:falik/features/checkout/domain/value_objects/checkout_limits.dart';

import '../../../../core/constants/app_motion.dart';
import '../../../../core/models/product_view_data.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import 'product_item_card.dart';

class ProductList extends StatelessWidget {
  const ProductList({
    super.key,
    required this.lines,
    required this.removingIds,
    required this.showStockErrors,
    required this.canAddMore,
    required this.onQuantityChanged,
    required this.onRemove,
    required this.onRemoved,
  });

  final List<BasketLine> lines;
  final Set<String> removingIds;
  final bool showStockErrors;

  final bool canAddMore;
  final void Function(BasketLine line, int quantity) onQuantityChanged;
  final ValueChanged<BasketLine> onRemove;

  final ValueChanged<String> onRemoved;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final (index, line) in lines.indexed)
          _ExitTransition(
            key: ValueKey(line.product.id),
            isExiting: removingIds.contains(line.product.id),
            onExited: () => onRemoved(line.product.id),
            child: FadeSlideIn(
              index: index + 1,
              child: Column(
                children: [
                  ProductItemCard(
                    line: line,
                    showStockError:
                        showStockErrors && line.quantity > line.product.stock,
                    onIncrement:
                        canAddMore &&
                            line.quantity < CheckoutLimits.maxItemQuantity
                        ? () => onQuantityChanged(line, line.quantity + 1)
                        : null,
                    onDecrement: line.quantity > 1
                        ? () => onQuantityChanged(line, line.quantity - 1)
                        : null,
                    onRemove: () => onRemove(line),
                    onAdjustStock: () => line.product.stock == 0
                        ? onRemove(line)
                        : onQuantityChanged(line, line.product.stock),
                  ),
                  const Divider(),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Fades and collapses its child, then reports that it is gone.
class _ExitTransition extends StatefulWidget {
  const _ExitTransition({
    super.key,
    required this.isExiting,
    required this.onExited,
    required this.child,
  });

  final bool isExiting;
  final VoidCallback onExited;
  final Widget child;

  @override
  State<_ExitTransition> createState() => _ExitTransitionState();
}

class _ExitTransitionState extends State<_ExitTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.normal,
    value: 1,
  );
  late final Animation<double> _animation = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOut,
  );

  @override
  void didUpdateWidget(_ExitTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isExiting && !oldWidget.isExiting) {
      _controller.duration = AppMotion.of(context);
      // The callback is skipped if this widget is disposed first.
      _controller.reverse().then((_) => widget.onExited());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizeTransition(
      sizeFactor: _animation,
      child: FadeTransition(opacity: _animation, child: widget.child),
    );
  }
}

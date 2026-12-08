import 'package:falik/core/constants/app_motion.dart';
import 'package:falik/core/widgets/fade_slide_in.dart';
import 'package:flutter/material.dart';

/// Basket rows with a staggered entrance and an animated exit.
///
/// The caller removes an item from its data immediately; this widget only
/// keeps the row on screen long enough to animate it away. Nothing outside
/// waits for the animation, so losing this state can never block anything.
class ProductList extends StatefulWidget {
  const ProductList({
    super.key,
    required this.productIds,
    required this.itemBuilder,
  });

  final List<String> productIds;
  final Widget Function(String productId) itemBuilder;

  @override
  State<ProductList> createState() => _ProductListState();
}

class _ProductListState extends State<ProductList> {
  /// Current rows plus any still animating out.
  late List<String> _rows = [...widget.productIds];

  @override
  void didUpdateWidget(ProductList oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = [...widget.productIds];
    for (final (index, id) in _rows.indexed) {
      if (!next.contains(id)) next.insert(index.clamp(0, next.length), id);
    }
    _rows = next;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final (index, id) in _rows.indexed)
          _ExitTransition(
            key: ValueKey(id),
            isExiting: !widget.productIds.contains(id),
            onExited: () => setState(() => _rows.remove(id)),
            child: FadeSlideIn(
              index: index + 1,
              child: Column(
                children: [widget.itemBuilder(id), const Divider()],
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
  late final CurvedAnimation _animation = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOut,
  );

  @override
  void didUpdateWidget(_ExitTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isExiting == oldWidget.isExiting) return;
    _controller.duration = AppMotion.of(context);
    if (widget.isExiting) {
      // Not called if the controller is disposed or reversed first.
      _controller.reverse().then((_) {
        if (mounted) widget.onExited();
      });
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: widget.isExiting,
      child: SizeTransition(
        sizeFactor: _animation,
        child: FadeTransition(opacity: _animation, child: widget.child),
      ),
    );
  }
}

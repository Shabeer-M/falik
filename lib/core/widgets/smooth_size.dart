import 'package:flutter/material.dart';

import '../constants/app_motion.dart';

/// [AnimatedSize] that steps aside under reduced motion, because
/// AnimatedSize throws when its duration is zero.
class SmoothSize extends StatelessWidget {
  const SmoothSize({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.isReduced(context)) return child;

    return AnimatedSize(
      duration: AppMotion.normal,
      curve: AppMotion.curve,
      alignment: Alignment.topCenter,
      child: child,
    );
  }
}

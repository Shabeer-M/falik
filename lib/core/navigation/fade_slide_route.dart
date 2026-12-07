import 'package:flutter/material.dart';

import '../constants/app_motion.dart';

/// Page transition used across the app.
Route<T> fadeSlideRoute<T>(BuildContext context, Widget page) {
  final duration = AppMotion.of(context, AppMotion.slow);

  return PageRouteBuilder<T>(
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(parent: animation, curve: AppMotion.curve);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

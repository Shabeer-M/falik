import 'package:falik/core/constants/app_motion.dart';
import 'package:flutter/material.dart';

Route<T> fadeSlideRoute<T>(BuildContext context, Widget page) {
  final duration = AppMotion.of(context, AppMotion.slow);

  return PageRouteBuilder<T>(
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, animation, _, child) {

      final curved = animation.drive(CurveTween(curve: AppMotion.curve));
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

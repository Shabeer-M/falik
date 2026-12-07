import 'package:flutter/widgets.dart';

/// Animation tokens. Use [of] so reduced-motion settings are respected.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 350);

  static const Curve curve = Curves.easeOutCubic;

  static bool isReduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration of(BuildContext context, [Duration duration = normal]) =>
      isReduced(context) ? Duration.zero : duration;
}

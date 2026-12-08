import 'package:flutter/material.dart';

import '../constants/app_motion.dart';
import '../utils/money_formatter.dart';

class AnimatedAmount extends StatelessWidget {
  const AnimatedAmount({
    super.key,
    required this.amountMinor,
    this.style,
    this.prefix = '',
  });

  final int amountMinor;
  final TextStyle? style;
  final String prefix;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: amountMinor.toDouble()),
      duration: AppMotion.of(context, AppMotion.slow),
      curve: AppMotion.curve,
      builder: (_, value, _) => Text(
        '$prefix${formatMoney(value.round())}',
        style: (style ?? const TextStyle()).copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

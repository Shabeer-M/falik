import 'package:falik/core/constants/app_motion.dart';
import 'package:falik/core/theme/app_status_colors.dart';
import 'package:flutter/material.dart';

class AnimatedCheckmark extends StatelessWidget {
  const AnimatedCheckmark({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      label: 'Success',
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: AppMotion.of(context, const Duration(milliseconds: 700)),
        builder: (_, t, _) => CustomPaint(
          size: Size.square(size),
          painter: _CheckmarkPainter(
            progress: t,
            circleColor: theme.status.success,
            tickColor: theme.colorScheme.onPrimary,
          ),
        ),
      ),
    );
  }
}

class _CheckmarkPainter extends CustomPainter {
  const _CheckmarkPainter({
    required this.progress,
    required this.circleColor,
    required this.tickColor,
  });

  final double progress;
  final Color circleColor;
  final Color tickColor;

  @override
  void paint(Canvas canvas, Size size) {
    final circle = AppMotion.curve.transform((progress / 0.45).clamp(0, 1));
    final tick = Curves.easeInOut.transform(
      ((progress - 0.35) / 0.65).clamp(0, 1),
    );

    canvas.drawCircle(
      size.center(Offset.zero),
      size.width / 2 * circle,
      Paint()..color = circleColor,
    );

    final path = Path()
      ..moveTo(size.width * 0.29, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.66)
      ..lineTo(size.width * 0.72, size.height * 0.37);
    final metric = path.computeMetrics().first;

    canvas.drawPath(
      metric.extractPath(0, metric.length * tick),
      Paint()
        ..color = tickColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.075
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CheckmarkPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

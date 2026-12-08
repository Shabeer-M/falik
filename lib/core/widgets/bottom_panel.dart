import 'package:falik/core/constants/app_breakpoints.dart';
import 'package:falik/core/constants/app_spacing.dart';
import 'package:falik/core/widgets/fade_slide_in.dart';
import 'package:flutter/material.dart';

class BottomPanel extends StatelessWidget {
  const BottomPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return FadeSlideIn(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(top: BorderSide(color: colors.outlineVariant)),
          boxShadow: [
            BoxShadow(
              color: colors.onSurface.withValues(alpha: 0.04),
              blurRadius: AppSpacing.md,
              offset: const Offset(0, -AppSpacing.xs),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.md,
              AppSpacing.page,
              AppSpacing.xs,
            ),
            // heightFactor keeps the panel only as tall as its content.
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppBreakpoints.maxContentWidth,
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

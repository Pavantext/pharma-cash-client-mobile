import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';

enum SlipVariant {
  /// A paper card — the basic surface of the app.
  paper,

  /// For placeholders: things that are coming, empty slots.
  dashed,

  /// Ink-green, for the one thing that matters most on a screen.
  ink,
}

const List<BoxShadow> slipShadow = <BoxShadow>[
  BoxShadow(color: Color(0x0F3C2D14), blurRadius: 2, offset: Offset(0, 1)),
  BoxShadow(
    color: Color(0x2E3C2D14),
    blurRadius: 24,
    spreadRadius: -12,
    offset: Offset(0, 10),
  ),
];

class Slip extends StatelessWidget {
  const Slip({
    required this.child,
    super.key,
    this.variant = SlipVariant.paper,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final SlipVariant variant;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final Widget content = Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.slipRadius,
        child: Padding(padding: padding, child: child),
      ),
    );
    final Widget body = switch (variant) {
      SlipVariant.paper => DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.slip,
          borderRadius: AppRadius.slipRadius,
          boxShadow: slipShadow,
        ),
        child: content,
      ),
      SlipVariant.dashed => CustomPaint(
        painter: const DashedRRectPainter(),
        child: content,
      ),
      SlipVariant.ink => DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.inkGreen,
          borderRadius: AppRadius.slipRadius,
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Color(0x990E4B3B),
              blurRadius: 30,
              spreadRadius: -14,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: AppColors.slip),
          child: content,
        ),
      ),
    };
    if (semanticLabel == null) return body;
    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      container: true,
      child: body,
    );
  }
}

/// A dashed rounded border, like a cut-out coupon outline.
class DashedRRectPainter extends CustomPainter {
  const DashedRRectPainter({
    this.color = AppColors.rule,
    this.radius = AppRadius.slip,
    this.strokeWidth = 2,
    this.dash = 8,
    this.gap = 6,
  });

  final Color color;
  final double radius;
  final double strokeWidth;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    final Path outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(radius),
        ).deflate(strokeWidth / 2),
      );
    for (final PathMetric metric in outline.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final double end = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + gap;
      }
    }
  }

  @override
  bool shouldRepaint(DashedRRectPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

/// A row of punched holes, like the edge of a tear-off pad.
class Perforation extends StatelessWidget {
  const Perforation({super.key});

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: SizedBox(
        height: 10,
        width: double.infinity,
        child: CustomPaint(painter: _PerforationPainter()),
      ),
    );
  }
}

class _PerforationPainter extends CustomPainter {
  const _PerforationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint hole = Paint()..color = AppColors.paperDeep;
    for (double x = 6; x < size.width; x += 14) {
      canvas.drawCircle(Offset(x, size.height / 2), 3.2, hole);
    }
  }

  @override
  bool shouldRepaint(_PerforationPainter oldDelegate) => false;
}

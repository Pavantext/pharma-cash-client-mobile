import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';

/// The PharmaCash seal: a medical cross on an ink-green medallion with a
/// saffron centre.
class BrandSeal extends StatelessWidget {
  const BrandSeal({super.key, this.size = 36, this.outlineOnly = false});

  final double size;

  /// Draw only the outline (for faint background watermarks).
  final bool outlineOnly;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _BrandSealPainter(outlineOnly: outlineOnly)),
    );
  }
}

class _BrandSealPainter extends CustomPainter {
  const _BrandSealPainter({required this.outlineOnly});

  final bool outlineOnly;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48);
    const Offset centre = Offset(24, 24);
    if (outlineOnly) {
      final Paint stroke = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = AppColors.inkGreen;
      canvas
        ..drawCircle(centre, 22, stroke)
        ..drawCircle(centre, 18.5, stroke..strokeWidth = 0.5);
      final Path cross = _cross();
      canvas.drawPath(cross, stroke..strokeWidth = 0.8);
      return;
    }
    canvas.drawCircle(centre, 22, Paint()..color = AppColors.inkGreen);
    final Paint dash = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = AppColors.slip.withValues(alpha: 0.55);
    const int dashes = 36;
    for (int i = 0; i < dashes; i++) {
      final double start = i * 2 * math.pi / dashes;
      canvas.drawArc(
        Rect.fromCircle(center: centre, radius: 18.5),
        start,
        math.pi / dashes * 0.8,
        false,
        dash,
      );
    }
    canvas
      ..drawPath(_cross(), Paint()..color = AppColors.slip)
      ..drawCircle(centre, 3.4, Paint()..color = AppColors.seal);
  }

  Path _cross() {
    return Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(19.5, 12.5, 9, 23),
          const Radius.circular(2.6),
        ),
      )
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(12.5, 19.5, 23, 9),
          const Radius.circular(2.6),
        ),
      );
  }

  @override
  bool shouldRepaint(_BrandSealPainter oldDelegate) =>
      oldDelegate.outlineOnly != outlineOnly;
}

/// Seal + "PharmaCash" wordmark.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'PharmaCash',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          BrandSeal(size: size),
          SizedBox(width: size * 0.3),
          Text.rich(
            TextSpan(
              children: <InlineSpan>[
                TextSpan(
                  text: 'Pharma',
                  style: AppTypography.display(size: size * 0.66, weight: 500),
                ),
                TextSpan(
                  text: 'Cash',
                  style: AppTypography.display(
                    size: size * 0.66,
                    weight: 780,
                    color: AppColors.inkGreen,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

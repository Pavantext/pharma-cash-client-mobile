import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';

/// Prescription-pad paper with a faint fibre grain (painted once, cached).
class PaperBackground extends StatelessWidget {
  const PaperBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.paper,
      child: Stack(
        children: <Widget>[
          const Positioned.fill(
            child: RepaintBoundary(
              child: IgnorePointer(
                child: CustomPaint(painter: _GrainPainter()),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _GrainPainter extends CustomPainter {
  const _GrainPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final math.Random rng = math.Random(11);
    final int count = (size.width * size.height / 70).round().clamp(0, 20000);
    final List<Offset> dark = <Offset>[];
    final List<Offset> light = <Offset>[];
    for (int i = 0; i < count; i++) {
      final Offset point = Offset(
        rng.nextDouble() * size.width,
        rng.nextDouble() * size.height,
      );
      (i.isEven ? dark : light).add(point);
    }
    canvas
      ..drawPoints(
        ui.PointMode.points,
        dark,
        Paint()
          ..color = const Color(0x0D5A451F)
          ..strokeWidth = 1.2,
      )
      ..drawPoints(
        ui.PointMode.points,
        light,
        Paint()
          ..color = const Color(0x40FFFFFF)
          ..strokeWidth = 1.2,
      );
  }

  @override
  bool shouldRepaint(_GrainPainter oldDelegate) => false;
}

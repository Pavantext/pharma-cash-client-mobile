import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/utils/people.dart';

enum AvatarSize {
  sm(36, 14),
  md(48, 17),
  lg(80, 28);

  const AvatarSize(this.diameter, this.fontSize);

  final double diameter;
  final double fontSize;
}

/// (ink, tint) per stamp tone.
(Color, Color) toneColors(StampTone tone) => switch (tone) {
  StampTone.inkGreen => (AppColors.inkGreen, AppColors.inkGreenTint),
  StampTone.seal => (AppColors.seal, AppColors.sealTint),
  StampTone.leaf => (AppColors.leaf, AppColors.leafTint),
  StampTone.brick => (AppColors.brick, AppColors.brickTint),
  StampTone.turmeric => (AppColors.turmeric, AppColors.turmericTint),
};

/// Initials in a small rubber-stamp circle, coloured stably per person.
class StaffAvatar extends StatelessWidget {
  const StaffAvatar({
    required this.id,
    required this.name,
    super.key,
    this.size = AvatarSize.md,
  });

  final String id;
  final String name;
  final AvatarSize size;

  @override
  Widget build(BuildContext context) {
    final (Color ink, Color tint) = toneColors(stampTone(id));
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size.diameter,
        child: CustomPaint(
          painter: _AvatarRingPainter(ink: ink, tint: tint),
          child: Center(
            child: Text(
              initials(name),
              textScaler: TextScaler.noScaling,
              style: AppTypography.display(
                size: size.fontSize,
                weight: 640,
                color: ink,
                height: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AvatarRingPainter extends CustomPainter {
  const _AvatarRingPainter({required this.ink, required this.tint});

  final Color ink;
  final Color tint;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.width / 2;
    canvas.drawCircle(c, r, Paint()..color = tint);
    final Paint dash = Paint()
      ..color = ink.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const int count = 28;
    for (int i = 0; i < count; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r - 3.5),
        i * 2 * math.pi / count,
        math.pi / count,
        false,
        dash,
      );
    }
  }

  @override
  bool shouldRepaint(_AvatarRingPainter oldDelegate) =>
      oldDelegate.ink != ink || oldDelegate.tint != tint;
}

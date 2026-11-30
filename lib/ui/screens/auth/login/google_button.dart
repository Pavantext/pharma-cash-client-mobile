import 'package:flutter/material.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';

/// "Google" button with the four-colour G (brand name, not translated).
class GoogleButton extends StatelessWidget {
  const GoogleButton({required this.onPressed, super.key});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.slip,
          foregroundColor: AppColors.ink,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const SizedBox.square(
              dimension: 20,
              child: CustomPaint(painter: _GoogleGPainter()),
            ),
            const SizedBox(width: 12),
            Text('Google', style: AppTypography.body(size: 16.5, weight: 640)),
          ],
        ),
      ),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  const _GoogleGPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width;
    final Rect arc = Rect.fromLTWH(s * 0.1, s * 0.1, s * 0.8, s * 0.8);
    Paint stroke(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.18;
    canvas
      ..drawArc(arc, -0.25, -1.35, false, stroke(const Color(0xFFEA4335)))
      ..drawArc(arc, -1.6, -1.6, false, stroke(const Color(0xFFFBBC05)))
      ..drawArc(arc, 3.1, -1.6, false, stroke(const Color(0xFF34A853)))
      ..drawArc(arc, 1.5, -1.45, false, stroke(const Color(0xFF4285F4)))
      ..drawLine(
        Offset(s * 0.5, s * 0.5),
        Offset(s * 0.92, s * 0.5),
        stroke(const Color(0xFF4285F4)),
      );
  }

  @override
  bool shouldRepaint(_GoogleGPainter oldDelegate) => false;
}

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';

/// A saffron rubber stamp, slightly rough at the edges like ink on paper.
/// Shown when an employee goes on duty at a branch — the app's signature
/// moment.
class SealStamp extends StatefulWidget {
  const SealStamp({
    required this.ring,
    required this.center,
    super.key,
    this.caption,
    this.size = 112,
    this.animate = false,
  });

  /// Text running around the ring, e.g. "ON DUTY".
  final String ring;

  /// Big text in the middle (the day, "30").
  final String center;

  /// Small text under the centre (the month, "NOV").
  final String? caption;

  final double size;

  /// Play the "thunk" entrance (with an ink ripple and a haptic tap).
  final bool animate;

  @override
  State<SealStamp> createState() => _SealStampState();
}

class _SealStampState extends State<SealStamp>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  Timer? _hapticTimer;

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      unawaited(_controller.forward());
      _hapticTimer = Timer(const Duration(milliseconds: 360), () {
        unawaited(HapticFeedback.mediumImpact());
      });
    } else {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _hapticTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.of(context).disableAnimations;
    final Widget stamp = CustomPaint(
      size: Size.square(widget.size),
      painter: _StampPainter(
        ring: widget.ring,
        center: widget.center,
        caption: widget.caption,
      ),
    );
    return Semantics(
      label: '${widget.ring} ${widget.center} ${widget.caption ?? ''}'.trim(),
      image: true,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: widget.size,
        child: reduceMotion
            ? Transform.rotate(angle: _rad(-12), child: stamp)
            : AnimatedBuilder(
                animation: _controller,
                child: stamp,
                builder: (BuildContext context, Widget? child) {
                  final double t = _controller.value;
                  // The stamp lands in the first 70% of the timeline.
                  final double land = Curves.easeOutBack.transform(
                    (t / 0.7).clamp(0, 1),
                  );
                  final double scale = 2.4 - 1.4 * land;
                  final double angle = _rad(-32 + 20 * land);
                  final double opacity = (t / 0.3).clamp(0, 1);
                  final double ink = ((t - 0.35) / 0.65).clamp(0, 1);
                  return Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: <Widget>[
                      if (widget.animate && ink > 0 && ink < 1)
                        Transform.scale(
                          scale: 0.6 + 1.3 * ink,
                          child: Opacity(
                            opacity: 0.45 * (1 - ink),
                            child: SizedBox.square(
                              dimension: widget.size,
                              child: const DecoratedBox(
                                decoration: BoxDecoration(
                                  color: AppColors.seal,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                        ),
                      Opacity(
                        opacity: opacity,
                        child: Transform.rotate(
                          angle: angle,
                          child: Transform.scale(scale: scale, child: child),
                        ),
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }

  static double _rad(double degrees) => degrees * math.pi / 180;
}

class _StampPainter extends CustomPainter {
  const _StampPainter({required this.ring, required this.center, this.caption});

  final String ring;
  final String center;
  final String? caption;

  static const double _ringRadius = 39;

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = size.width / 120;
    canvas
      ..save()
      ..scale(scale)
      // Everything is drawn on its own layer so the "worn ink" speckles can
      // punch holes through it.
      ..saveLayer(const Rect.fromLTWH(0, 0, 120, 120), Paint());
    const Offset c = Offset(60, 60);
    final Paint ink = Paint()
      ..color = AppColors.seal.withValues(alpha: 0.92)
      ..style = PaintingStyle.stroke;
    final math.Random rng = math.Random(7);

    canvas
      ..drawPath(_roughCircle(c, 55, rng, 0.55), ink..strokeWidth = 3.6)
      ..drawPath(_roughCircle(c, 50, rng, 0.35), ink..strokeWidth = 1.3)
      ..drawPath(_roughCircle(c, 31, rng, 0.3), ink..strokeWidth = 1.3);

    _paintRingText(canvas, c);
    _paintCentre(canvas, c);

    // Worn ink: tiny gaps where the stamp didn't take.
    final Paint wear = Paint()..blendMode = BlendMode.dstOut;
    for (int i = 0; i < 70; i++) {
      final double angle = rng.nextDouble() * 2 * math.pi;
      final double distance = rng.nextDouble() * 57;
      wear.color = Color.fromRGBO(0, 0, 0, 0.35 + rng.nextDouble() * 0.5);
      canvas.drawCircle(
        c + Offset(math.cos(angle), math.sin(angle)) * distance,
        0.35 + rng.nextDouble() * 0.9,
        wear,
      );
    }
    canvas
      ..restore()
      ..restore();
  }

  Path _roughCircle(Offset c, double r, math.Random rng, double roughness) {
    const int points = 120;
    final Path path = Path();
    double wobble = 0;
    for (int i = 0; i <= points; i++) {
      wobble = (wobble + (rng.nextDouble() - 0.5) * roughness) * 0.8;
      final double angle = i / points * 2 * math.pi;
      final Offset p =
          c + Offset(math.cos(angle), math.sin(angle)) * (r + wobble);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    return path..close();
  }

  void _paintRingText(Canvas canvas, Offset c) {
    final String text = '${ring.toUpperCase()} • PHARMACASH • ';
    final List<String> chunks = ringChunks(text);
    double fontSize = 9.6;
    List<TextPainter> painters = _layoutChunks(chunks, fontSize);
    const double available = 2 * math.pi * _ringRadius * 0.97;
    double total = painters.fold(
      0,
      (double sum, TextPainter p) => sum + p.width,
    );
    if (total > available * 0.98) {
      for (final TextPainter p in painters) {
        p.dispose();
      }
      fontSize *= available * 0.94 / total;
      painters = _layoutChunks(chunks, fontSize);
      total = painters.fold(0, (double sum, TextPainter p) => sum + p.width);
    }
    final double gap = (available - total) / chunks.length;
    double cursor = 0;
    for (final TextPainter painter in painters) {
      final double mid = cursor + painter.width / 2;
      final double angle = -math.pi / 2 + mid / _ringRadius;
      final double baseline = painter.computeDistanceToActualBaseline(
        TextBaseline.alphabetic,
      );
      canvas
        ..save()
        ..translate(
          c.dx + _ringRadius * math.cos(angle),
          c.dy + _ringRadius * math.sin(angle),
        )
        ..rotate(angle + math.pi / 2);
      painter.paint(canvas, Offset(-painter.width / 2, -baseline));
      canvas.restore();
      cursor += painter.width + gap;
      painter.dispose();
    }
  }

  List<TextPainter> _layoutChunks(List<String> chunks, double fontSize) {
    final TextStyle style = AppTypography.mono(
      size: fontSize,
      weight: 600,
      color: AppColors.seal.withValues(alpha: 0.92),
      letterSpacing: 0,
    );
    return chunks
        .map(
          (String chunk) => TextPainter(
            text: TextSpan(text: chunk, style: style),
            textDirection: TextDirection.ltr,
          )..layout(),
        )
        .toList();
  }

  void _paintCentre(Canvas canvas, Offset c) {
    final TextPainter big = TextPainter(
      text: TextSpan(
        text: center,
        style: AppTypography.display(
          size: center.length > 3 ? 15 : 24,
          weight: 720,
          color: AppColors.seal.withValues(alpha: 0.92),
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final double top = caption == null ? c.dy - big.height / 2 : c.dy - 15;
    big.paint(canvas, Offset(c.dx - big.width / 2, top));
    final String? small = caption;
    if (small != null) {
      final TextPainter label = TextPainter(
        text: TextSpan(
          text: small.toUpperCase(),
          style: AppTypography.mono(
            size: 8.6,
            weight: 600,
            color: AppColors.seal.withValues(alpha: 0.92),
            letterSpacing: 1.6,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label
        ..paint(canvas, Offset(c.dx - label.width / 2, c.dy + 8))
        ..dispose();
    }
    big.dispose();
  }

  @override
  bool shouldRepaint(_StampPainter oldDelegate) =>
      oldDelegate.ring != ring ||
      oldDelegate.center != center ||
      oldDelegate.caption != caption;
}

/// Splits ring text into drawable pieces. Grapheme clusters keep vowel signs
/// with their consonant, and clusters joined by a virama (Kannada ್ / Telugu ్)
/// stay together so conjuncts are shaped correctly.
List<String> ringChunks(String text) {
  final List<String> chunks = <String>[];
  for (final String grapheme in text.characters) {
    if (chunks.isNotEmpty && _endsWithVirama(chunks.last)) {
      chunks[chunks.length - 1] = chunks.last + grapheme;
    } else {
      chunks.add(grapheme);
    }
  }
  return chunks;
}

bool _endsWithVirama(String value) =>
    value.endsWith('್') || value.endsWith('్');

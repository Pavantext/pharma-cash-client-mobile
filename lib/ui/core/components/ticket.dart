import 'package:flutter/material.dart';
import 'package:pharmacash_mobile/ui/core/components/slip.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';

const double _notch = 11;

/// A prescription ticket: a head and a tear-off stub, notched on both sides
/// of a dashed tear line. Each half is clipped separately, so the notches
/// always line up with the tear line whatever the content height.
class Ticket extends StatelessWidget {
  const Ticket({
    required this.head,
    super.key,
    this.stub,
    this.onTap,
    this.semanticLabel,
    this.selected = false,
    this.headPadding = const EdgeInsets.fromLTRB(20, 20, 20, 16),
    this.stubPadding = const EdgeInsets.fromLTRB(20, 14, 20, 16),
  });

  final Widget head;
  final Widget? stub;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final bool selected;
  final EdgeInsetsGeometry headPadding;
  final EdgeInsetsGeometry stubPadding;

  @override
  Widget build(BuildContext context) {
    final Widget? stubChild = stub;
    if (stubChild == null) {
      return Slip(
        onTap: onTap,
        padding: headPadding,
        semanticLabel: semanticLabel,
        child: head,
      );
    }
    final Widget ticket = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PhysicalShape(
          clipper: const _TicketHalfClipper(notchAtBottom: true),
          color: AppColors.slip,
          elevation: 1.5,
          shadowColor: AppColors.shadow,
          child: Padding(padding: headPadding, child: head),
        ),
        PhysicalShape(
          clipper: const _TicketHalfClipper(notchAtBottom: false),
          color: AppColors.slip,
          elevation: 2.5,
          shadowColor: AppColors.shadow,
          child: CustomPaint(
            painter: const _TearLinePainter(),
            child: Padding(padding: stubPadding, child: stubChild),
          ),
        ),
      ],
    );
    final Widget decorated = selected
        ? DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: AppRadius.slipRadius,
              border: Border.all(color: AppColors.inkGreen, width: 2),
            ),
            child: ticket,
          )
        : ticket;
    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      selected: selected,
      container: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.slipRadius,
          child: decorated,
        ),
      ),
    );
  }
}

class _TicketHalfClipper extends CustomClipper<Path> {
  const _TicketHalfClipper({required this.notchAtBottom});

  final bool notchAtBottom;

  @override
  Path getClip(Size size) {
    const Radius corner = Radius.circular(AppRadius.slip);
    final RRect shape = notchAtBottom
        ? RRect.fromLTRBAndCorners(
            0,
            0,
            size.width,
            size.height,
            topLeft: corner,
            topRight: corner,
          )
        : RRect.fromLTRBAndCorners(
            0,
            0,
            size.width,
            size.height,
            bottomLeft: corner,
            bottomRight: corner,
          );
    final double y = notchAtBottom ? size.height : 0;
    final Path notches = Path()
      ..addOval(Rect.fromCircle(center: Offset(0, y), radius: _notch))
      ..addOval(Rect.fromCircle(center: Offset(size.width, y), radius: _notch));
    return Path.combine(
      PathOperation.difference,
      Path()..addRRect(shape),
      notches,
    );
  }

  @override
  bool shouldReclip(_TicketHalfClipper oldClipper) =>
      oldClipper.notchAtBottom != notchAtBottom;
}

class _TearLinePainter extends CustomPainter {
  const _TearLinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = AppColors.rule
      ..strokeWidth = 2;
    const double start = _notch + 6;
    final double end = size.width - _notch - 6;
    for (double x = start; x < end; x += 12) {
      canvas.drawLine(Offset(x, 1), Offset((x + 7).clamp(0, end), 1), paint);
    }
  }

  @override
  bool shouldRepaint(_TearLinePainter oldDelegate) => false;
}

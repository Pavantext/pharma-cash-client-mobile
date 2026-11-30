import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pharmacash_mobile/ui/core/components/slip.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';

/// Inline error on a form or screen (announced to screen readers).
class FormAlert extends StatelessWidget {
  const FormAlert(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.brickTint,
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.error_outline,
                  size: 20,
                  color: AppColors.brick,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  message,
                  style: AppTypography.body(
                    size: 15.5,
                    weight: 560,
                    color: AppColors.brick,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RuleItem {
  const RuleItem({required this.label, required this.ok});

  final String label;
  final bool ok;
}

/// Live checklist (e.g. password rules); each tick pops in when it turns true.
class RuleChecklist extends StatelessWidget {
  const RuleChecklist({required this.items, super.key});

  final List<RuleItem> items;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (final RuleItem item in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: <Widget>[
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: item.ok ? AppColors.leaf : Colors.transparent,
                      border: Border.all(
                        color: item.ok ? AppColors.leaf : AppColors.rule,
                        width: 1.5,
                      ),
                    ),
                    child: AnimatedScale(
                      scale: item.ok ? 1 : 0.2,
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.elasticOut,
                      child: AnimatedOpacity(
                        opacity: item.ok ? 1 : 0,
                        duration: const Duration(milliseconds: 160),
                        child: const Icon(
                          Icons.check,
                          size: 15,
                          color: AppColors.slip,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      item.label,
                      style: AppTypography.body(
                        size: 15.5,
                        weight: item.ok ? 600 : 420,
                        color: item.ok ? AppColors.leaf : AppColors.muted,
                      ),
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

/// Empty list: an empty medicine bottle, a line of text and an action.
class EmptyState extends StatelessWidget {
  const EmptyState({required this.title, super.key, this.hint, this.action});

  final String title;
  final String? hint;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Slip(
      variant: SlipVariant.dashed,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      child: Column(
        children: <Widget>[
          const SizedBox(
            width: 64,
            height: 72,
            child: CustomPaint(painter: _BottlePainter()),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.display(size: 21),
          ),
          if (hint != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Text(
              hint!,
              textAlign: TextAlign.center,
              style: AppTypography.body(color: AppColors.muted),
            ),
          ],
          if (action != null) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            action!,
          ],
        ],
      ),
    );
  }
}

class _BottlePainter extends CustomPainter {
  const _BottlePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64, size.height / 72);
    final Paint rule = Paint()..color = AppColors.rule;
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(18, 4, 28, 10),
          const Radius.circular(3),
        ),
        rule,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(10, 16, 44, 52),
          const Radius.circular(10),
        ),
        Paint()
          ..color = AppColors.rule
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(17, 30, 30, 20),
          const Radius.circular(3),
        ),
        Paint()..color = AppColors.sealTint,
      );
    final Paint cross = Paint()
      ..color = AppColors.seal
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(const Offset(32, 35), const Offset(32, 45), cross)
      ..drawLine(const Offset(27, 40), const Offset(37, 40), cross);
  }

  @override
  bool shouldRepaint(_BottlePainter oldDelegate) => false;
}

/// A softly pulsing placeholder block.
class ShimmerBox extends StatefulWidget {
  const ShimmerBox({super.key, this.width, this.height = 14, this.radius = 8});

  final double? width;
  final double height;
  final double radius;

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void initState() {
    super.initState();
    unawaited(_controller.repeat(reverse: true));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.45, end: 1).animate(_controller),
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.paperDeep,
            borderRadius: BorderRadius.circular(widget.radius),
          ),
        ),
      ),
    );
  }
}

/// Loading placeholder shaped like a list of slips.
class SlipListSkeleton extends StatelessWidget {
  const SlipListSkeleton({super.key, this.rows = 3});

  final int rows;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
      child: Column(
        children: <Widget>[
          for (int i = 0; i < rows; i++)
            const Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.sm),
              child: Slip(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: <Widget>[
                    ShimmerBox(width: 48, height: 48, radius: 24),
                    SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          FractionallySizedBox(
                            widthFactor: 0.45,
                            child: ShimmerBox(height: 15),
                          ),
                          SizedBox(height: AppSpacing.xs),
                          FractionallySizedBox(
                            widthFactor: 0.7,
                            child: ShimmerBox(height: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Full-screen message (errors, not found) with an optional action.
class ScreenMessage extends StatelessWidget {
  const ScreenMessage({
    required this.title,
    super.key,
    this.body,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.display(size: 24),
            ),
            if (body != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text(
                body!,
                textAlign: TextAlign.center,
                style: AppTypography.body(color: AppColors.muted),
              ),
            ],
            if (actionLabel != null && onAction != null) ...<Widget>[
              const SizedBox(height: AppSpacing.xl),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

void showToast(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? AppColors.brick : AppColors.ink,
      ),
    );
}

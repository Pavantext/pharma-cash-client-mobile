import 'package:flutter/material.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';

/// Success ticket: an animated seal stamp ("GIVEN" / "PAID") with today's
/// date, a headline and detail lines; actions go in the stub.
class StampedTicket extends StatelessWidget {
  const StampedTicket({
    required this.stamp,
    required this.title,
    required this.lines,
    super.key,
    this.stub,
  });

  final String stamp;
  final String title;
  final List<String> lines;
  final Widget? stub;

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    return Ticket(
      semanticLabel: '$title. ${lines.join('. ')}',
      head: Column(
        children: <Widget>[
          SealStamp(
            ring: stamp,
            center: '${now.day}',
            caption: AppDates.shortMonth(now, context.languageCode),
            animate: true,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.display(size: 30, color: AppColors.inkGreen),
          ),
          for (final String line in lines) ...<Widget>[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              line,
              textAlign: TextAlign.center,
              style: AppTypography.body(size: 15.5, color: AppColors.inkSoft),
            ),
          ],
        ],
      ),
      stub: stub,
    );
  }
}

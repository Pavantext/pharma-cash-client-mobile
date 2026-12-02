import 'package:flutter/material.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/money.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/utils/money.dart';

String ledgerKindLabel(LedgerKind kind, AppLocalizations l) => switch (kind) {
  LedgerKind.issue => l.ledgerIssue,
  LedgerKind.recall => l.ledgerRecall,
  LedgerKind.give => l.ledgerGive,
  LedgerKind.giveCancel => l.ledgerGiveCancel,
  LedgerKind.redeem => l.ledgerRedeem,
  LedgerKind.redeemReverse => l.ledgerRedeemReverse,
};

/// +1 adds to the staff member's balance, -1 takes from it, 0 doesn't touch
/// it (customer payments move customers' rupees, not staff balances).
int ledgerSign(LedgerKind kind) => switch (kind) {
  LedgerKind.issue || LedgerKind.giveCancel => 1,
  LedgerKind.recall || LedgerKind.give => -1,
  LedgerKind.redeem || LedgerKind.redeemReverse => 0,
};

/// One money movement. [showPeople] adds staff / "by …" (owner's ledger).
class LedgerLine extends StatelessWidget {
  const LedgerLine({
    required this.entry,
    super.key,
    this.showPeople = false,
    this.actionLabel,
    this.onAction,
    this.busy = false,
  });

  final LedgerEntry entry;
  final bool showPeople;

  /// "Undo" / "Reverse".
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final String locale = context.languageCode;
    final int sign = ledgerSign(entry.kind);
    final String amount = switch (sign) {
      1 => '+${formatInr(entry.amountPaise)}',
      -1 => '−${formatInr(entry.amountPaise)}',
      _ => formatInr(entry.amountPaise),
    };
    final CustomerRef? customer = entry.customer;
    final String? who = customer == null
        ? (showPeople ? entry.staff?.fullName : null)
        : customer.fullName ?? customer.phoneMasked;
    final List<String> details = <String>[
      AppDates.dateTime(entry.createdAt, locale),
      if (entry.branch != null) entry.branch!.name,
      if (showPeople) l.ledgerBy(entry.actor.fullName),
      if (!showPeople && entry.staffBalanceAfter != null)
        l.ledgerBalanceAfter(formatInr(entry.staffBalanceAfter!)),
    ];
    final String? note = entry.note;
    final String? action = actionLabel;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _KindIcon(kind: entry.kind),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      who == null
                          ? ledgerKindLabel(entry.kind, l)
                          : '${ledgerKindLabel(entry.kind, l)} · $who',
                      style: AppTypography.body(size: 16, weight: 560),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      details.join(' · '),
                      style: AppTypography.body(
                        size: 13.5,
                        color: AppColors.muted,
                      ),
                    ),
                    if (note != null && note.isNotEmpty)
                      Text(
                        '“$note”',
                        style: AppTypography.body(
                          size: 13.5,
                          color: AppColors.inkSoft,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                amount,
                style: AppTypography.mono(
                  size: 16,
                  weight: 600,
                  color: switch (sign) {
                    1 => AppColors.leaf,
                    -1 => AppColors.ink,
                    _ => AppColors.inkGreen,
                  },
                ),
              ),
            ],
          ),
          if (action != null && onAction != null)
            Align(
              alignment: Alignment.centerRight,
              child: busy
                  ? const Padding(
                      padding: EdgeInsets.all(AppSpacing.xs),
                      child: SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : TextButton.icon(
                      onPressed: onAction,
                      icon: Icon(
                        entry.kind == LedgerKind.redeem
                            ? Icons.replay
                            : Icons.undo,
                        size: 18,
                      ),
                      label: Text(action),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.brick,
                      ),
                    ),
            ),
        ],
      ),
    );
  }
}

class _KindIcon extends StatelessWidget {
  const _KindIcon({required this.kind});

  final LedgerKind kind;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color color, Color tint) = switch (kind) {
      LedgerKind.issue => (
        Icons.south_west,
        AppColors.leaf,
        AppColors.leafTint,
      ),
      LedgerKind.recall => (
        Icons.north_east,
        AppColors.brick,
        AppColors.brickTint,
      ),
      LedgerKind.give => (
        Icons.card_giftcard_outlined,
        AppColors.seal,
        AppColors.sealTint,
      ),
      LedgerKind.giveCancel => (Icons.undo, AppColors.muted, AppColors.paper),
      LedgerKind.redeem => (
        Icons.qr_code_2,
        AppColors.inkGreen,
        AppColors.inkGreenTint,
      ),
      LedgerKind.redeemReverse => (
        Icons.replay,
        AppColors.turmeric,
        AppColors.turmericTint,
      ),
    };
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: 36,
        child: DecoratedBox(
          decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
          child: Icon(icon, size: 19, color: color),
        ),
      ),
    );
  }
}

/// Rows separated by thin rules, inside one slip.
class SlipRows extends StatelessWidget {
  const SlipRows({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Slip(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          for (int i = 0; i < children.length; i++) ...<Widget>[
            if (i > 0) const Divider(height: 1, indent: 18, endIndent: 18),
            children[i],
          ],
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/money.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/utils/money.dart';
import 'package:pharmacash_mobile/utils/phone.dart';

/// Who is at the counter: name, masked number and their PharmaCash.
/// [customer] null means a new customer (first give creates the wallet).
class CustomerCard extends StatelessWidget {
  const CustomerCard({
    required this.customer,
    required this.phone,
    super.key,
    this.onChange,
  });

  final CustomerSummary? customer;

  /// Number as typed (+91…), shown for new customers.
  final String? phone;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final CustomerSummary? known = customer;
    final String? typed = phone;
    final String title = known?.fullName ?? l.customerNew;
    final String number =
        known?.phoneMasked ?? (typed == null ? '' : formatIndianMobile(typed));
    return Slip(
      variant: known == null ? SlipVariant.dashed : SlipVariant.paper,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              _Initial(name: known?.fullName),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.display(size: 21),
                    ),
                    Text(
                      number,
                      style: AppTypography.mono(
                        size: 14,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              if (onChange != null)
                TextButton(onPressed: onChange, child: Text(l.commonEdit)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (known == null)
            Text(
              l.customerNewHint,
              style: AppTypography.body(size: 15, color: AppColors.muted),
            )
          else ...<Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: _Figure(
                    label: l.customerReady,
                    amount: formatInr(known.availablePaise),
                    color: AppColors.inkGreen,
                  ),
                ),
                Expanded(
                  child: _Figure(
                    label: l.customerArriving,
                    amount: formatInr(known.pendingPaise),
                    color: AppColors.inkSoft,
                  ),
                ),
              ],
            ),
            if (known.expiringSoonPaise > 0) ...<Widget>[
              const SizedBox(height: AppSpacing.xs),
              StatusChip(
                label: l.customerExpiringSoon(
                  formatInr(known.expiringSoonPaise),
                ),
                tone: ChipTone.turmeric,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _Initial extends StatelessWidget {
  const _Initial({required this.name});

  final String? name;

  @override
  Widget build(BuildContext context) {
    final String? value = name?.trim();
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: 44,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.inkGreenTint,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: value == null || value.isEmpty
                ? const Icon(Icons.person_outline, color: AppColors.inkGreen)
                : Text(
                    value.characters.first.toUpperCase(),
                    style: AppTypography.display(
                      size: 20,
                      color: AppColors.inkGreen,
                      height: 1,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({
    required this.label,
    required this.amount,
    required this.color,
  });

  final String label;
  final String amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Eyebrow(label),
        const SizedBox(height: 2),
        Text(
          amount,
          style: AppTypography.display(size: 24, weight: 620, color: color),
        ),
      ],
    );
  }
}

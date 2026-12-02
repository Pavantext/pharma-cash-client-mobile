import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/app/auth/customer_session_controller.dart';
import 'package:pharmacash_mobile/app/data/customer_session.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/customer.dart';
import 'package:pharmacash_mobile/routing/app_routes.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/ui/core/language/when.dart';
import 'package:pharmacash_mobile/ui/core/scaffold/page_scaffolds.dart';
import 'package:pharmacash_mobile/ui/screens/counter/widgets/countdown.dart';
import 'package:pharmacash_mobile/ui/screens/counter/widgets/ledger_line.dart';
import 'package:pharmacash_mobile/utils/messages.dart';
import 'package:pharmacash_mobile/utils/money.dart';
import 'package:pharmacash_mobile/utils/people.dart';

/// The customer's wallet: "₹120 ready to use", what's arriving (with a
/// countdown), what expires soon, "Pay at the counter", rupees and activity.
class CustomerWalletScreen extends StatelessWidget {
  const CustomerWalletScreen({super.key});

  static Future<void> reload(BuildContext context) async {
    final AppLocalizations l = context.l10n;
    final CustomerSessionController controller = context
        .read<CustomerSessionController>();
    try {
      await controller.reload();
    } on ApiException catch (error) {
      if (context.mounted) {
        showToast(context, errorMessage(error, l), error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final CustomerSession session = context.read<CustomerSession>();
    return ListenableBuilder(
      listenable: session,
      builder: (BuildContext context, Widget? _) {
        final CustomerMe? me = session.me;
        if (me == null) return const SizedBox.shrink();
        final AppLocalizations l = context.l10n;
        final String locale = context.languageCode;
        final CustomerWallet wallet = me.wallet;
        final DateTime now = DateTime.now();
        final String? name = me.customer.fullName;
        final bool empty =
            wallet.availablePaise == 0 &&
            wallet.pendingPaise == 0 &&
            wallet.lots.isEmpty &&
            wallet.activity.isEmpty;
        return PageScroll(
          onRefresh: () => reload(context),
          children: <Widget>[
            Eyebrow(AppDates.longDate(now, locale)),
            const SizedBox(height: AppSpacing.xs),
            Semantics(
              header: true,
              child: Text(
                name == null ? l.customerLoginTitle : firstName(name),
                style: AppTypography.display(),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SlideIn(child: _Hero(wallet: wallet)),
            if (wallet.pendingPaise > 0 &&
                wallet.nextAvailableAt != null) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              SlideIn(
                index: 1,
                child: _Arriving(
                  amountPaise: wallet.pendingPaise,
                  at: wallet.nextAvailableAt!,
                ),
              ),
            ],
            if (wallet.expiringSoonPaise > 0 &&
                wallet.expiringSoonAt != null) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              _ExpiringNote(
                text: l.customerExpiringNote(
                  formatInr(wallet.expiringSoonPaise),
                  formatDay(wallet.expiringSoonAt!, locale),
                ),
              ),
            ],
            if (empty) ...<Widget>[
              const SizedBox(height: AppSpacing.xl),
              EmptyState(
                title: l.customerWalletEmptyTitle,
                hint: l.customerWalletEmptyHint,
              ),
            ],
            if (wallet.lots.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.xl),
              SectionLabel(l.customerRupees),
              SlipRows(
                children: <Widget>[
                  for (final CustomerLot lot in wallet.lots) _LotRow(lot: lot),
                ],
              ),
            ],
            if (wallet.activity.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.xl),
              SectionLabel(l.customerActivity),
              SlipRows(
                children: <Widget>[
                  for (final CustomerActivity item in wallet.activity)
                    _ActivityRow(item: item),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.wallet});

  final CustomerWallet wallet;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final String amount = formatInr(wallet.availablePaise);
    return Ticket(
      semanticLabel: l.customerPayAvailable(amount),
      head: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Eyebrow(l.customerReady, color: AppColors.inkGreen),
          const SizedBox(height: AppSpacing.xxs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount,
              style: AppTypography.display(
                size: 60,
                weight: 640,
                color: AppColors.inkGreen,
                height: 1.05,
              ),
            ),
          ),
          Text(
            l.customerReadyToUse,
            style: AppTypography.body(color: AppColors.inkSoft),
          ),
        ],
      ),
      stub: AppButton(
        label: l.customerPayCta,
        icon: Icons.qr_code_2,
        onPressed: () => context.go(AppRoute.customerPay.path),
      ),
    );
  }
}

class _Arriving extends StatelessWidget {
  const _Arriving({required this.amountPaise, required this.at});

  final int amountPaise;
  final DateTime at;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final String locale = context.languageCode;
    return Slip(
      variant: SlipVariant.dashed,
      child: Row(
        children: <Widget>[
          const ExcludeSemantics(
            child: Icon(
              Icons.hourglass_top_rounded,
              color: AppColors.turmeric,
              size: 30,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l.customerArrives(
                    formatInr(amountPaise),
                    formatWhen(at, l, locale),
                  ),
                  style: AppTypography.body(size: 16, weight: 560),
                ),
                Countdown(
                  until: at,
                  // Rupees just became usable: fetch the fresh wallet.
                  onDone: () => unawaited(CustomerWalletScreen.reload(context)),
                  builder: (BuildContext context, Duration left) => Text(
                    l.customerArrivesIn(formatClock(left)),
                    style: AppTypography.mono(size: 14, color: AppColors.muted),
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

class _ExpiringNote extends StatelessWidget {
  const _ExpiringNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.turmericTint,
        borderRadius: AppRadius.fieldRadius,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          children: <Widget>[
            const Icon(Icons.schedule, color: AppColors.turmeric, size: 20),
            const SizedBox(width: AppSpacing.xs),
            Expanded(child: Text(text, style: AppTypography.body(size: 15))),
          ],
        ),
      ),
    );
  }
}

class _LotRow extends StatelessWidget {
  const _LotRow({required this.lot});

  final CustomerLot lot;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final String locale = context.languageCode;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l.customerLotFrom(lot.branchName),
                  style: AppTypography.body(size: 16, weight: 560),
                ),
                Text(
                  lot.available
                      ? l.customerLotExpires(formatDay(lot.expiresAt, locale))
                      : l.customerLotArrives(
                          formatWhen(lot.availableAt, l, locale),
                        ),
                  style: AppTypography.body(size: 13.5, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                formatInr(lot.remainingPaise),
                style: AppTypography.mono(size: 16, weight: 600),
              ),
              const SizedBox(height: 2),
              StatusChip(
                label: lot.available ? l.customerReady : l.customerArriving,
                tone: lot.available ? ChipTone.leaf : ChipTone.turmeric,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.item});

  final CustomerActivity item;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final (String label, String sign, Color color) = switch (item.kind) {
      ActivityKind.received => (l.activityReceived, '+', AppColors.leaf),
      ActivityKind.spent => (l.activitySpent, '−', AppColors.ink),
      ActivityKind.cancelled => (l.activityCancelled, '', AppColors.muted),
      ActivityKind.refunded => (l.activityRefunded, '+', AppColors.leaf),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(label, style: AppTypography.body(size: 16, weight: 560)),
                Text(
                  '${item.branchName} · '
                  '${AppDates.dateTime(item.at, context.languageCode)}',
                  style: AppTypography.body(size: 13.5, color: AppColors.muted),
                ),
              ],
            ),
          ),
          Text(
            '$sign${formatInr(item.amountPaise)}',
            style: AppTypography.mono(size: 16, weight: 600, color: color),
          ),
        ],
      ),
    );
  }
}

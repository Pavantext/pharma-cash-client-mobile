import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pharmacash_mobile/bloc/counter_wallet/counter_wallet_cubit.dart';
import 'package:pharmacash_mobile/bloc/money/money_cubit.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/money.dart';
import 'package:pharmacash_mobile/models/session_context.dart';
import 'package:pharmacash_mobile/routing/app_routes.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/utils/money.dart';

/// Home's counter: "Give rupees" and "Take payment", plus the staff
/// member's balance chip. Needs a branch for the day.
class CounterSection extends StatelessWidget {
  const CounterSection({required this.session, super.key});

  final SessionContext session;

  Future<void> _open(BuildContext context, AppRoute route) async {
    // Balance changes after a give / undo: refresh it on the way back.
    final CounterWalletCubit wallet = context.read<CounterWalletCubit>();
    await context.push(route.path);
    unawaited(wallet.load());
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    if (session.activeBranch == null) {
      return Slip(
        variant: SlipVariant.dashed,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(l.counterNeedsBranch, style: AppTypography.body(size: 16)),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: l.homeChooseBranch,
              icon: Icons.storefront_outlined,
              tone: ButtonTone.secondary,
              onPressed: () => context.push(AppRoute.branch.path),
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _ActionTile(
                  icon: Icons.card_giftcard_outlined,
                  color: AppColors.seal,
                  tint: AppColors.sealTint,
                  title: l.counterGive,
                  hint: l.counterGiveHint,
                  onTap: () => unawaited(_open(context, AppRoute.give)),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _ActionTile(
                  icon: Icons.qr_code_scanner,
                  color: AppColors.inkGreen,
                  tint: AppColors.inkGreenTint,
                  title: l.counterTake,
                  hint: l.counterTakeHint,
                  onTap: () => unawaited(_open(context, AppRoute.collect)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Align(
          alignment: Alignment.centerLeft,
          child: _BalanceChip(
            onTap: () => unawaited(_open(context, AppRoute.myWallet)),
          ),
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.color,
    required this.tint,
    required this.title,
    required this.hint,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final Color tint;
  final String title;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Slip(
      onTap: onTap,
      semanticLabel: '$title. $hint',
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox.square(
            dimension: 48,
            child: DecoratedBox(
              decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 26),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(title, style: AppTypography.display(size: 20)),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            hint,
            style: AppTypography.body(size: 14, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _BalanceChip extends StatelessWidget {
  const _BalanceChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    return BlocBuilder<CounterWalletCubit, CounterWalletState>(
      builder: (BuildContext context, CounterWalletState state) {
        final MyWallet? wallet = state.wallet;
        final String label = wallet == null
            ? l.counterBalance('…')
            : l.counterBalance(formatInr(wallet.balancePaise));
        return Semantics(
          button: true,
          label: label,
          excludeSemantics: true,
          child: Material(
            color: AppColors.inkGreenTint,
            shape: const StadiumBorder(),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 18,
                      color: AppColors.inkGreen,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(
                          size: 15,
                          weight: 600,
                          color: AppColors.inkGreen,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      size: 20,
                      color: AppColors.inkGreen,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Owner's Home: last 30 days at a glance; tap for the Money tab.
class HomeMoneySummary extends StatelessWidget {
  const HomeMoneySummary({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    return BlocBuilder<MoneyCubit, MoneyState>(
      builder: (BuildContext context, MoneyState state) {
        final ReportSummary? summary = state.summary;
        return Slip(
          onTap: () => context.go(AppRoute.money.path),
          semanticLabel: l.moneyTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(child: Eyebrow(l.moneyLast30)),
                  const Icon(Icons.chevron_right, color: AppColors.muted),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (summary == null)
                state.status == MoneyStatus.failure
                    ? Text(
                        l.errorsGeneric,
                        style: AppTypography.body(
                          size: 15,
                          color: AppColors.muted,
                        ),
                      )
                    : const ShimmerBox(height: 40)
              else
                Row(
                  children: <Widget>[
                    _Figure(l.moneyGiven, summary.givenPaise),
                    _Figure(l.moneyRedeemed, summary.redeemedPaise),
                    _Figure(l.moneyStaffFloat, summary.staffFloatPaise),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure(this.label, this.paise);

  final String label;
  final int paise;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatInr(paise),
              style: AppTypography.display(size: 22, weight: 620),
            ),
          ),
          Text(
            label,
            maxLines: 2,
            style: AppTypography.body(size: 13, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

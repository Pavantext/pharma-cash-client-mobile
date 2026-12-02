import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/bloc/counter_wallet/counter_wallet_cubit.dart';
import 'package:pharmacash_mobile/data/counter_repository.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/money.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/ui/screens/counter/widgets/counter_frame.dart';
import 'package:pharmacash_mobile/ui/screens/counter/widgets/ledger_line.dart';
import 'package:pharmacash_mobile/utils/messages.dart';
import 'package:pharmacash_mobile/utils/money.dart';

/// "Your PharmaCash": the staff member's balance to give and their recent
/// movements, with Undo on gives still on hold.
class MyWalletScreen extends StatelessWidget {
  const MyWalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CounterWalletCubit>(
      create: (BuildContext context) {
        final CounterWalletCubit cubit = CounterWalletCubit(
          repository: context.read<CounterRepository>(),
        );
        unawaited(cubit.load());
        return cubit;
      },
      child: const _MyWalletView(),
    );
  }
}

class _MyWalletView extends StatelessWidget {
  const _MyWalletView();

  Future<void> _undo(BuildContext context, LedgerEntry entry) async {
    final AppLocalizations l = context.l10n;
    final CounterWalletCubit cubit = context.read<CounterWalletCubit>();
    final String amount = formatInr(entry.amountPaise);
    final bool confirmed = await showConfirmSheet(
      context,
      title: l.giveUndoConfirmTitle,
      body: l.giveUndoConfirmBody(amount),
      confirmLabel: l.giveUndo,
    );
    if (!confirmed) return;
    try {
      await cubit.undo(entry);
      if (context.mounted) showToast(context, l.giveUndone(amount));
    } on ApiException catch (error) {
      if (context.mounted) {
        showToast(context, errorMessage(error, l), error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    return BlocBuilder<CounterWalletCubit, CounterWalletState>(
      builder: (BuildContext context, CounterWalletState state) {
        final CounterWalletCubit cubit = context.read<CounterWalletCubit>();
        final MyWallet? wallet = state.wallet;
        return CounterFrame(
          title: l.walletTitle,
          onRefresh: cubit.load,
          children: <Widget>[
            Ticket(
              semanticLabel: wallet == null
                  ? l.walletBalanceHint
                  : '${l.walletBalanceHint}: ${formatInr(wallet.balancePaise)}',
              head: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Eyebrow(l.walletBalanceHint),
                  const SizedBox(height: AppSpacing.xs),
                  if (wallet == null)
                    const ShimmerBox(width: 160, height: 44)
                  else
                    Text(
                      formatInr(wallet.balancePaise),
                      style: AppTypography.display(
                        size: 48,
                        weight: 620,
                        color: AppColors.inkGreen,
                      ),
                    ),
                ],
              ),
              stub: wallet?.maxGivePaise == null
                  ? null
                  : Text(
                      l.amountMaxPerGive(formatInr(wallet!.maxGivePaise!)),
                      style: AppTypography.body(
                        size: 15,
                        color: AppColors.muted,
                      ),
                    ),
            ),
            const SizedBox(height: AppSpacing.xl),
            SectionLabel(l.walletRecent),
            if (wallet == null && state.status == CounterWalletStatus.failure)
              ScreenMessage(
                title: errorMessage(state.error, l),
                actionLabel: l.commonRetry,
                onAction: () => unawaited(cubit.load()),
              )
            else if (wallet == null)
              const SlipListSkeleton()
            else if (wallet.recent.isEmpty)
              EmptyState(title: l.walletEmpty, hint: l.walletEmptyHint)
            else
              SlipRows(
                children: <Widget>[
                  for (final LedgerEntry entry in wallet.recent)
                    LedgerLine(
                      entry: entry,
                      actionLabel: entry.cancellable ? l.giveUndo : null,
                      busy: state.undoingId == entry.id,
                      onAction: entry.cancellable && state.undoingId == null
                          ? () => unawaited(_undo(context, entry))
                          : null,
                    ),
                ],
              ),
          ],
        );
      },
    );
  }
}

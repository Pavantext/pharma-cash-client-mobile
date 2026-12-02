import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/bloc/ledger/ledger_cubit.dart';
import 'package:pharmacash_mobile/bloc/money/money_cubit.dart';
import 'package:pharmacash_mobile/data/money_repository.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/branch.dart';
import 'package:pharmacash_mobile/models/money.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/ui/core/scaffold/page_scaffolds.dart';
import 'package:pharmacash_mobile/ui/screens/counter/widgets/ledger_line.dart';
import 'package:pharmacash_mobile/ui/screens/money/money_sheets.dart';
import 'package:pharmacash_mobile/utils/messages.dart';
import 'package:pharmacash_mobile/utils/money.dart';
import 'package:provider/single_child_widget.dart';

/// Owner's Money tab: report slips (7 / 30 / 90 days), per-branch totals,
/// staff balances (send / take back), "most per give" and every movement.
class MoneyScreen extends StatelessWidget {
  const MoneyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <SingleChildWidget>[
        BlocProvider<MoneyCubit>(
          create: (BuildContext context) {
            final MoneyCubit cubit = MoneyCubit(
              repository: context.read<MoneyRepository>(),
            );
            unawaited(cubit.load());
            return cubit;
          },
        ),
        BlocProvider<LedgerCubit>(
          create: (BuildContext context) {
            final LedgerCubit cubit = LedgerCubit(
              repository: context.read<MoneyRepository>(),
            );
            unawaited(cubit.load());
            return cubit;
          },
        ),
      ],
      child: const _MoneyView(),
    );
  }
}

class _MoneyView extends StatelessWidget {
  const _MoneyView();

  Future<void> _refresh(BuildContext context) {
    return Future.wait<void>(<Future<void>>[
      context.read<MoneyCubit>().load(),
      context.read<LedgerCubit>().load(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    return BlocBuilder<MoneyCubit, MoneyState>(
      builder: (BuildContext context, MoneyState state) {
        final MoneyCubit cubit = context.read<MoneyCubit>();
        final ReportSummary? summary = state.summary;
        return PageScroll(
          onRefresh: () => _refresh(context),
          children: <Widget>[
            PageHeader(title: l.moneyTitle, subtitle: l.moneySubtitle),
            const SizedBox(height: AppSpacing.lg),
            Segmented<int>(
              options: <SegmentOption<int>>[
                for (final int days in moneyWindows)
                  SegmentOption<int>(
                    value: days,
                    label: switch (days) {
                      7 => l.moneyDays7,
                      90 => l.moneyDays90,
                      _ => l.moneyDays30,
                    },
                  ),
              ],
              value: state.days,
              onChanged: (int days) => unawaited(cubit.setDays(days)),
            ),
            const SizedBox(height: AppSpacing.md),
            if (summary == null && state.status == MoneyStatus.failure)
              ScreenMessage(
                title: errorMessage(state.error, l),
                actionLabel: l.commonRetry,
                onAction: () => unawaited(cubit.load()),
              )
            else if (summary == null)
              const SlipListSkeleton(rows: 2)
            else ...<Widget>[
              SlideIn(child: _SummaryGrid(summary: summary)),
              if (summary.byBranch.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.xl),
                SectionLabel(l.moneyByBranch),
                SlipRows(
                  children: <Widget>[
                    for (final BranchTotals row in summary.byBranch)
                      _BranchRow(row: row),
                  ],
                ),
              ],
            ],
            const SizedBox(height: AppSpacing.xl),
            SectionLabel(l.moneyStaff),
            if (state.wallets.isEmpty && state.status == MoneyStatus.loading)
              const SlipListSkeleton()
            else if (state.wallets.isEmpty)
              EmptyState(title: l.walletEmpty)
            else
              SlipRows(
                children: <Widget>[
                  for (final StaffWallet wallet in state.wallets)
                    _StaffRow(wallet: wallet),
                ],
              ),
            const SizedBox(height: AppSpacing.xl),
            SectionLabel(l.moneyMaxGive),
            Slip(
              padding: EdgeInsets.zero,
              child: ActionRow(
                icon: Icons.tune,
                title: l.moneyMaxGive,
                subtitle: state.program == null
                    ? null
                    : state.program!.maxGivePaise == null
                    ? l.moneyNoLimit
                    : formatInr(state.program!.maxGivePaise!),
                onTap: state.program == null
                    ? null
                    : () => unawaited(
                        showMaxGiveSheet(context, program: state.program!),
                      ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            SectionLabel(l.moneyLedger),
            const _LedgerSection(),
          ],
        );
      },
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.summary});

  final ReportSummary summary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final List<(String, String, String?)> cells = <(String, String, String?)>[
      (l.moneyGiven, formatInr(summary.givenPaise), null),
      (l.moneyRedeemed, formatInr(summary.redeemedPaise), null),
      (l.moneyIssued, formatInr(summary.issuedPaise), null),
      (l.moneyExpired, formatInr(summary.expiredPaise), null),
      (l.moneyStaffFloat, formatInr(summary.staffFloatPaise), null),
      (
        l.moneyCustomerAvailable,
        formatInr(summary.customerAvailablePaise),
        null,
      ),
      (l.moneyCustomerPending, formatInr(summary.customerPendingPaise), null),
      (
        l.moneyCustomers,
        '${summary.customersTotal}',
        summary.customersNew > 0
            ? l.moneyNewCustomers('${summary.customersNew}')
            : null,
      ),
    ];
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = (constraints.maxWidth - AppSpacing.sm) / 2;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            for (final (String label, String value, String? extra) in cells)
              SizedBox(
                width: width,
                child: Slip(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        label,
                        maxLines: 2,
                        style: AppTypography.body(
                          size: 13.5,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          value,
                          style: AppTypography.display(size: 24, weight: 620),
                        ),
                      ),
                      if (extra != null)
                        Text(
                          extra,
                          style: AppTypography.body(
                            size: 13,
                            color: AppColors.leaf,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _BranchRow extends StatelessWidget {
  const _BranchRow({required this.row});

  final BranchTotals row;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final BranchSummary branch = row.branch;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              branch.name,
              style: AppTypography.body(size: 16, weight: 560),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                '${l.moneyGiven} ${formatInr(row.givenPaise)}',
                style: AppTypography.mono(size: 13.5),
              ),
              Text(
                '${l.moneyRedeemed} ${formatInr(row.redeemedPaise)}',
                style: AppTypography.mono(size: 13.5, color: AppColors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StaffRow extends StatelessWidget {
  const _StaffRow({required this.wallet});

  final StaffWallet wallet;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              StaffAvatar(
                id: wallet.user.id,
                name: wallet.user.fullName,
                size: AvatarSize.sm,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      wallet.user.fullName,
                      style: AppTypography.body(size: 16, weight: 560),
                    ),
                    if (wallet.branches.isNotEmpty)
                      Text(
                        wallet.branches
                            .map((BranchSummary b) => b.name)
                            .join(', '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(
                          size: 13.5,
                          color: AppColors.muted,
                        ),
                      ),
                  ],
                ),
              ),
              Text(
                formatInr(wallet.balancePaise),
                style: AppTypography.display(size: 20, weight: 620),
              ),
            ],
          ),
          Wrap(
            alignment: WrapAlignment.end,
            children: <Widget>[
              TextButton.icon(
                onPressed: wallet.balancePaise > 0
                    ? () => unawaited(
                        showMoveSheet(context, wallet: wallet, takeBack: true),
                      )
                    : null,
                icon: const Icon(Icons.north_east, size: 18),
                label: Text(l.moneyTakeBack),
              ),
              TextButton.icon(
                onPressed: wallet.isActive
                    ? () => unawaited(
                        showMoveSheet(context, wallet: wallet, takeBack: false),
                      )
                    : null,
                icon: const Icon(Icons.south_west, size: 18),
                label: Text(l.moneySend),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LedgerSection extends StatelessWidget {
  const _LedgerSection();

  static const List<LedgerKind> _filters = <LedgerKind>[
    LedgerKind.issue,
    LedgerKind.give,
    LedgerKind.redeem,
    LedgerKind.recall,
    LedgerKind.giveCancel,
    LedgerKind.redeemReverse,
  ];

  Future<void> _reverse(BuildContext context, LedgerEntry entry) async {
    final bool? done = await showReverseSheet(context, entry: entry);
    if ((done ?? false) && context.mounted) {
      showToast(context, context.l10n.moneyReversed);
      unawaited(context.read<MoneyCubit>().loadSummary());
    }
  }

  Future<void> _undo(BuildContext context, LedgerEntry entry) async {
    final AppLocalizations l = context.l10n;
    final LedgerCubit ledger = context.read<LedgerCubit>();
    final MoneyCubit money = context.read<MoneyCubit>();
    final bool confirmed = await showConfirmSheet(
      context,
      title: l.giveUndoConfirmTitle,
      body: l.giveUndoConfirmBody(formatInr(entry.amountPaise)),
      confirmLabel: l.giveUndo,
    );
    if (!confirmed) return;
    try {
      await ledger.undo(entry);
      unawaited(money.load());
      if (context.mounted) showToast(context, l.ledgerGiveCancel);
    } on ApiException catch (error) {
      if (context.mounted) {
        showToast(context, errorMessage(error, l), error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    return BlocBuilder<LedgerCubit, LedgerState>(
      builder: (BuildContext context, LedgerState state) {
        final LedgerCubit cubit = context.read<LedgerCubit>();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  ChoicePill(
                    label: l.moneyFilterAll,
                    selected: state.kind == null,
                    showCheck: false,
                    onTap: () => unawaited(cubit.setKind(null)),
                  ),
                  for (final LedgerKind kind in _filters) ...<Widget>[
                    const SizedBox(width: AppSpacing.xs),
                    ChoicePill(
                      label: ledgerKindLabel(kind, l),
                      selected: state.kind == kind,
                      showCheck: false,
                      onTap: () => unawaited(cubit.setKind(kind)),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (state.status == LedgerStatus.failure)
              ScreenMessage(
                title: errorMessage(state.error, l),
                actionLabel: l.commonRetry,
                onAction: () => unawaited(cubit.load()),
              )
            else if (state.status != LedgerStatus.ready)
              const SlipListSkeleton()
            else if (state.entries.isEmpty)
              EmptyState(title: l.walletEmpty)
            else ...<Widget>[
              SlipRows(
                children: <Widget>[
                  for (final LedgerEntry entry in state.entries)
                    LedgerLine(
                      entry: entry,
                      showPeople: true,
                      busy: state.busyId == entry.id,
                      actionLabel: switch (entry.kind) {
                        LedgerKind.redeem when !entry.refunded =>
                          l.moneyReverse,
                        LedgerKind.give when entry.cancellable => l.giveUndo,
                        _ => null,
                      },
                      onAction: state.busyId != null
                          ? null
                          : switch (entry.kind) {
                              LedgerKind.redeem when !entry.refunded =>
                                () => unawaited(_reverse(context, entry)),
                              LedgerKind.give when entry.cancellable =>
                                () => unawaited(_undo(context, entry)),
                              _ => null,
                            },
                    ),
                ],
              ),
              if (state.nextBefore != null) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: l.moneyLoadMore,
                  tone: ButtonTone.secondary,
                  loading: state.loadingMore,
                  onPressed: () => unawaited(cubit.loadMore()),
                ),
              ],
            ],
          ],
        );
      },
    );
  }
}

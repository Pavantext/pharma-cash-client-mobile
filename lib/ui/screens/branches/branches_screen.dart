import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/api/pharmacash_api_client.dart';
import 'package:pharmacash_mobile/app/auth/session_controller.dart';
import 'package:pharmacash_mobile/bloc/branches/branches_cubit.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/branch.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/ui/core/scaffold/page_scaffolds.dart';
import 'package:pharmacash_mobile/ui/screens/branches/branch_sheet.dart';
import 'package:pharmacash_mobile/utils/messages.dart';
import 'package:pharmacash_mobile/utils/phone.dart';

/// Admin: the pharmacies, as tickets. Tap one to edit it.
class BranchesScreen extends StatelessWidget {
  const BranchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BranchesCubit>(
      create: (BuildContext context) {
        final BranchesCubit cubit = BranchesCubit(
          api: context.read<PharmaCashApiClient>(),
        );
        unawaited(cubit.load());
        return cubit;
      },
      child: const _BranchesView(),
    );
  }
}

class _BranchesView extends StatelessWidget {
  const _BranchesView();

  Future<void> _open(BuildContext context, {Branch? branch}) async {
    final BranchesCubit cubit = context.read<BranchesCubit>();
    final SessionController session = context.read<SessionController>();
    final bool? saved = await showBranchSheet(context, editing: branch);
    if (!(saved ?? false)) return;
    await cubit.load();
    try {
      // Branch names and status also appear in the session.
      await session.reload();
    } on ApiException {
      // Not critical; the next refresh picks it up.
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    return BlocBuilder<BranchesCubit, BranchesState>(
      builder: (BuildContext context, BranchesState state) {
        final BranchesCubit cubit = context.read<BranchesCubit>();
        return PageScroll(
          onRefresh: cubit.load,
          children: <Widget>[
            PageHeader(
              title: l.branchesTitle,
              subtitle: l.branchesSubtitle(state.branches.length),
              action: FilledButton.icon(
                onPressed: () => unawaited(_open(context)),
                icon: const Icon(Icons.add_business_outlined, size: 20),
                label: Text(l.branchesAdd),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              value: state.includeInactive,
              onChanged: (bool value) => cubit.showClosed(value: value),
              title: Text(
                l.branchesShowClosed,
                style: AppTypography.body(weight: 600),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (state.status == BranchesStatus.failure)
              FormAlert(errorMessage(state.error, l))
            else if (state.branches.isEmpty &&
                state.status != BranchesStatus.ready)
              const SlipListSkeleton()
            else if (state.branches.isEmpty)
              EmptyState(
                title: l.branchesEmpty,
                action: AppButton(
                  label: l.branchesAdd,
                  expand: false,
                  onPressed: () => unawaited(_open(context)),
                ),
              )
            else
              for (int i = 0; i < state.branches.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: SlideIn(
                    index: i,
                    child: _BranchTicket(
                      branch: state.branches[i],
                      onTap: () =>
                          unawaited(_open(context, branch: state.branches[i])),
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}

class _BranchTicket extends StatelessWidget {
  const _BranchTicket({required this.branch, required this.onTap});

  final Branch branch;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    return Ticket(
      onTap: onTap,
      semanticLabel: '${branch.name}, ${branch.area}',
      head: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  branch.name,
                  style: AppTypography.display(
                    size: 24,
                    color: branch.isActive ? AppColors.ink : AppColors.muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  branch.area,
                  style: AppTypography.body(color: AppColors.muted),
                ),
              ],
            ),
          ),
          if (branch.isMain)
            StatusChip(label: l.branchesMain, tone: ChipTone.seal),
          if (!branch.isActive) ...<Widget>[
            const SizedBox(width: 6),
            StatusChip(label: l.branchesClosed, tone: ChipTone.muted),
          ],
        ],
      ),
      stub: Row(
        children: <Widget>[
          Text(
            'Rx ${branch.code}',
            style: AppTypography.mono(size: 13.5, color: AppColors.inkSoft),
          ),
          const Spacer(),
          if (branch.phone != null)
            Text(
              formatIndianMobile(branch.phone!),
              style: AppTypography.mono(size: 13.5, color: AppColors.muted),
            ),
        ],
      ),
    );
  }
}

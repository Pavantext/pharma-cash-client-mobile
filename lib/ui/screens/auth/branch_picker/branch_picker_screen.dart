import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pharmacash_mobile/app/auth/session_controller.dart';
import 'package:pharmacash_mobile/app/data/app_session.dart';
import 'package:pharmacash_mobile/bloc/branch_picker/branch_picker_cubit.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/branch.dart';
import 'package:pharmacash_mobile/models/session_context.dart';
import 'package:pharmacash_mobile/routing/app_routes.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/ui/core/scaffold/page_scaffolds.dart';
import 'package:pharmacash_mobile/utils/messages.dart';

/// "Where are you working today?" Tap a ticket → it gets stamped → home.
class BranchPickerScreen extends StatelessWidget {
  const BranchPickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BranchPickerCubit>(
      create: (BuildContext context) =>
          BranchPickerCubit(session: context.read<SessionController>()),
      child: const _BranchPickerView(),
    );
  }
}

class _BranchPickerView extends StatefulWidget {
  const _BranchPickerView();

  @override
  State<_BranchPickerView> createState() => _BranchPickerViewState();
}

class _BranchPickerViewState extends State<_BranchPickerView> {
  Timer? _leave;

  @override
  void dispose() {
    _leave?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final String locale = context.languageCode;
    final SessionContext? session = context.read<AppSession>().context;
    if (session == null) return const SizedBox.shrink();
    final DateTime now = DateTime.now();

    return BlocConsumer<BranchPickerCubit, BranchPickerState>(
      listener: (BuildContext context, BranchPickerState state) {
        if (state.error != null) {
          showToast(context, errorMessage(state.error, l), error: true);
        }
        if (state.stampedId != null) {
          _leave = Timer(const Duration(milliseconds: 1100), () {
            if (mounted) context.go(AppRoute.home.path);
          });
        }
      },
      builder: (BuildContext context, BranchPickerState state) {
        final Branch? stamped = session.branches
            .where((Branch b) => b.id == state.stampedId)
            .firstOrNull;
        return FocusScaffold(
          children: <Widget>[
            Eyebrow(l.branchEyebrow),
            const SizedBox(height: AppSpacing.xs),
            Semantics(
              header: true,
              child: Text(l.branchTitle, style: AppTypography.display()),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l.branchSubtitle,
              style: AppTypography.body(color: AppColors.muted),
            ),
            const SizedBox(height: AppSpacing.xl),
            for (int i = 0; i < session.branches.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: SlideIn(
                  index: i,
                  child: _BranchTicket(
                    branch: session.branches[i],
                    stampRing: l.branchOnDuty,
                    day: '${now.day}',
                    month: AppDates.shortMonth(now, locale),
                    mainLabel: l.branchMain,
                    isCurrent:
                        state.stampedId == null &&
                        session.activeBranch?.id == session.branches[i].id,
                    isStamped: state.stampedId == session.branches[i].id,
                    isPending: state.pendingId == session.branches[i].id,
                    onTap: state.busy
                        ? null
                        : () => context.read<BranchPickerCubit>().select(
                            session.branches[i].id,
                          ),
                  ),
                ),
              ),
            Semantics(
              liveRegion: true,
              child: stamped == null
                  ? const SizedBox.shrink()
                  : Text(
                      l.branchStamped(stamped.name),
                      textAlign: TextAlign.center,
                      style: AppTypography.body(
                        weight: 620,
                        color: AppColors.inkGreen,
                      ),
                    ),
            ),
            if (session.user.isAdmin && !state.busy)
              Center(
                child: TextButton(
                  onPressed: () => context.go(AppRoute.home.path),
                  child: Text(l.branchSkip),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _BranchTicket extends StatelessWidget {
  const _BranchTicket({
    required this.branch,
    required this.stampRing,
    required this.day,
    required this.month,
    required this.mainLabel,
    required this.isCurrent,
    required this.isStamped,
    required this.isPending,
    required this.onTap,
  });

  final Branch branch;
  final String stampRing;
  final String day;
  final String month;
  final String mainLabel;
  final bool isCurrent;
  final bool isStamped;
  final bool isPending;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool showStamp = isCurrent || isStamped;
    return Ticket(
      onTap: onTap,
      selected: showStamp,
      semanticLabel: '${branch.name}, ${branch.area}',
      head: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(branch.name, style: AppTypography.display(size: 26)),
                if (branch.isMain) ...<Widget>[
                  const SizedBox(height: AppSpacing.xs),
                  StatusChip(label: mainLabel, tone: ChipTone.seal),
                ],
              ],
            ),
          ),
          SizedBox(
            width: 84,
            height: 84,
            child: isPending
                ? const Center(
                    child: SizedBox.square(
                      dimension: 26,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    ),
                  )
                : showStamp
                ? SealStamp(
                    key: ValueKey<String>('stamp-${branch.id}-$isStamped'),
                    ring: stampRing,
                    center: day,
                    caption: month,
                    size: 84,
                    animate: isStamped,
                  )
                : null,
          ),
        ],
      ),
      stub: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              branch.area,
              style: AppTypography.body(color: AppColors.inkSoft),
            ),
          ),
          Text(
            'Rx ${branch.code}',
            style: AppTypography.mono(size: 13, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pharmacash_mobile/bloc/owner_overview/owner_overview_cubit.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/staff_user.dart';
import 'package:pharmacash_mobile/routing/app_routes.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/utils/messages.dart';
import 'package:pharmacash_mobile/utils/setup.dart';

/// The owner's onboarding checklist with a progress ring.
class OwnerSetupSection extends StatelessWidget {
  const OwnerSetupSection({required this.me, super.key});

  final StaffUser me;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    return BlocBuilder<OwnerOverviewCubit, OwnerOverviewState>(
      builder: (BuildContext context, OwnerOverviewState state) {
        if (state.status == OwnerOverviewStatus.failure) {
          return FormAlert(errorMessage(state.error, l));
        }
        if (state.status != OwnerOverviewStatus.ready) {
          return const Slip(child: ShimmerBox(height: 120, radius: 12));
        }
        final List<SetupStep> steps = setupChecklist(
          me: me,
          branches: state.branches,
          team: state.team,
        );
        final int done = steps.where((SetupStep s) => s.done).length;
        final bool allDone = done == steps.length;
        return Slip(
          padding: const EdgeInsets.fromLTRB(20, 20, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  _ProgressRing(done: done, total: steps.length),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      allDone
                          ? l.homeSetupDone
                          : l.homeSetupProgress(done, steps.length),
                      style: AppTypography.display(size: 20),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final SetupStep step in steps)
                _StepRow(
                  label: _label(step.id, l),
                  done: step.done,
                  onTap: () => context.go(step.path),
                ),
            ],
          ),
        );
      },
    );
  }

  static String _label(SetupStepId id, AppLocalizations l) => switch (id) {
    SetupStepId.branches => l.homeSetupBranches,
    SetupStepId.staff => l.homeSetupStaff,
    SetupStepId.passwords => l.homeSetupPasswords,
    SetupStepId.google => l.homeSetupGoogle,
  };
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.label,
    required this.done,
    required this.onTap,
  });

  final String label;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: done,
      button: true,
      child: InkWell(
        borderRadius: AppRadius.fieldRadius,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: <Widget>[
              Icon(
                done ? Icons.check_circle : Icons.radio_button_unchecked,
                color: done ? AppColors.leaf : AppColors.rule,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.body(
                    size: 16,
                    weight: done ? 600 : 420,
                    color: done ? AppColors.leaf : AppColors.ink,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 64,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: total == 0 ? 0 : done / total),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (BuildContext context, double value, Widget? child) =>
            CustomPaint(painter: _RingPainter(value), child: child),
        child: Center(
          child: Text(
            '$done/$total',
            style: AppTypography.mono(size: 14, weight: 600),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = (Offset.zero & size).deflate(4);
    final Paint track = Paint()
      ..color = AppColors.paperDeep
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    canvas
      ..drawArc(rect, 0, 2 * math.pi, false, track)
      ..drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        track
          ..color = AppColors.inkGreen
          ..strokeCap = StrokeCap.round,
      );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Staff per open branch, as a row of mini slips.
class TeamGlanceSection extends StatelessWidget {
  const TeamGlanceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    return BlocBuilder<OwnerOverviewCubit, OwnerOverviewState>(
      builder: (BuildContext context, OwnerOverviewState state) {
        if (state.status != OwnerOverviewStatus.ready) {
          return const ShimmerBox(height: 112, radius: 20);
        }
        final List<BranchHeadcount> counts = headcountByBranch(
          state.branches,
          state.team,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              height: 128,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                itemCount: counts.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (BuildContext context, int i) => SizedBox(
                  width: 176,
                  child: Slip(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          counts[i].branch.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.display(size: 18),
                        ),
                        Text(
                          counts[i].branch.area,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.body(
                            size: 14,
                            color: AppColors.muted,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          l.homeStaffCount(counts[i].count),
                          style: AppTypography.mono(
                            size: 13.5,
                            weight: 600,
                            color: AppColors.inkGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            TextButton.icon(
              onPressed: () => context.go(AppRoute.team.path),
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: Text(l.homeOpenTeam),
            ),
          ],
        );
      },
    );
  }
}

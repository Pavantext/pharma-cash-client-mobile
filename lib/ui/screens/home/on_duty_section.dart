import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/branch.dart';
import 'package:pharmacash_mobile/models/session_context.dart';
import 'package:pharmacash_mobile/routing/app_routes.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';

/// The "on duty" ticket for today's branch, or a prompt to choose one.
class OnDutySection extends StatelessWidget {
  const OnDutySection({required this.session, super.key});

  final SessionContext session;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final Branch? branch = session.activeBranch;
    if (branch == null) {
      return Slip(
        variant: SlipVariant.dashed,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(l.homeNoBranch, style: AppTypography.display(size: 22)),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l.homeNoBranchHint,
              style: AppTypography.body(color: AppColors.muted),
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: l.homeChooseBranch,
              icon: Icons.storefront_outlined,
              expand: false,
              onPressed: () => context.push(AppRoute.branch.path),
            ),
          ],
        ),
      );
    }
    final DateTime now = DateTime.now();
    return Ticket(
      semanticLabel: '${l.homeOnDutyAt} ${branch.name}, ${branch.area}',
      head: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Eyebrow(l.homeOnDutyAt),
                const SizedBox(height: AppSpacing.xs),
                Text(branch.name, style: AppTypography.display(size: 28)),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  branch.area,
                  style: AppTypography.body(color: AppColors.muted),
                ),
              ],
            ),
          ),
          SealStamp(
            ring: l.branchOnDuty,
            center: '${now.day}',
            caption: AppDates.shortMonth(now, context.languageCode),
            size: 92,
          ),
        ],
      ),
      stub: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              'Rx ${branch.code}',
              style: AppTypography.mono(size: 14, color: AppColors.inkSoft),
            ),
          ),
          TextButton.icon(
            onPressed: () => context.push(AppRoute.branch.path),
            icon: const Icon(Icons.swap_horiz, size: 20),
            label: Text(l.homeSwitchBranch),
          ),
        ],
      ),
    );
  }
}

/// Honest placeholder: counter tools (give / redeem rupees) come next.
class CounterPlaceholder extends StatelessWidget {
  const CounterPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    return Slip(
      variant: SlipVariant.dashed,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                StatusChip(label: l.homeComingNext, tone: ChipTone.seal),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l.homeCounterTitle,
                  style: AppTypography.display(size: 22),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l.homeCounterHint,
                  style: AppTypography.body(size: 15.5, color: AppColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          const _RupeeCoin(),
        ],
      ),
    );
  }
}

class _RupeeCoin extends StatelessWidget {
  const _RupeeCoin();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: 64,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.sealTint,
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.seal.withValues(alpha: 0.5),
              width: 2,
            ),
          ),
          child: Center(
            child: Text(
              '₹',
              style: AppTypography.display(
                size: 30,
                weight: 700,
                color: AppColors.seal,
                height: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

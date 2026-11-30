import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/branch.dart';
import 'package:pharmacash_mobile/models/staff_user.dart';
import 'package:pharmacash_mobile/routing/app_routes.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/utils/people.dart';
import 'package:pharmacash_mobile/utils/phone.dart';

/// Status chips for a member: temporary password, locked, off, Google.
List<Widget> memberStatusChips(StaffUser member, AppLocalizations l) {
  return <Widget>[
    if (member.mustChangePassword)
      StatusChip(label: l.teamStatusTempPassword, tone: ChipTone.turmeric),
    if (isLocked(member.lockedUntil, DateTime.now()))
      StatusChip(label: l.teamStatusLocked, tone: ChipTone.brick),
    if (!member.isActive)
      StatusChip(label: l.teamStatusInactive, tone: ChipTone.muted),
    if (member.googleLinked)
      StatusChip(label: l.teamStatusGoogle, tone: ChipTone.inkGreen),
  ];
}

class MemberRow extends StatelessWidget {
  const MemberRow({required this.member, required this.isSelf, super.key});

  final StaffUser member;
  final bool isSelf;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final List<Widget> chips = memberStatusChips(member, l);
    final String where = member.isAdmin
        ? l.meAllBranches
        : member.branches.map((BranchSummary b) => b.name).join(' · ');
    return Slip(
      padding: const EdgeInsets.all(AppSpacing.md),
      semanticLabel: member.fullName,
      onTap: () => context.push(AppRoute.member(member.id)),
      child: Row(
        children: <Widget>[
          StaffAvatar(id: member.id, name: member.fullName),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        member.fullName,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body(weight: 640),
                      ),
                    ),
                    if (isSelf) ...<Widget>[
                      const SizedBox(width: AppSpacing.xs),
                      StatusChip(label: l.commonYou, tone: ChipTone.seal),
                    ],
                  ],
                ),
                Text(
                  formatIndianMobile(member.phone),
                  style: AppTypography.mono(
                    size: 13.5,
                    color: AppColors.inkSoft,
                  ),
                ),
                Text(
                  where,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(size: 14, color: AppColors.muted),
                ),
                if (chips.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 6),
                  Wrap(spacing: 6, runSpacing: 6, children: chips),
                ],
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.muted),
        ],
      ),
    );
  }
}

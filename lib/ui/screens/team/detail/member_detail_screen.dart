import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/api/pharmacash_api_client.dart';
import 'package:pharmacash_mobile/app/data/app_session.dart';
import 'package:pharmacash_mobile/bloc/member_detail/member_detail_cubit.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/branch.dart';
import 'package:pharmacash_mobile/models/staff_user.dart';
import 'package:pharmacash_mobile/routing/app_routes.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/ui/core/scaffold/page_scaffolds.dart';
import 'package:pharmacash_mobile/ui/screens/team/detail/member_forms.dart';
import 'package:pharmacash_mobile/ui/screens/team/member_row.dart';
import 'package:pharmacash_mobile/utils/messages.dart';
import 'package:pharmacash_mobile/utils/people.dart';
import 'package:pharmacash_mobile/utils/phone.dart';

/// Admin: one team member (`/team/detail?id=`).
class MemberDetailScreen extends StatelessWidget {
  const MemberDetailScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MemberDetailCubit>(
      create: (BuildContext context) {
        final MemberDetailCubit cubit = MemberDetailCubit(
          api: context.read<PharmaCashApiClient>(),
          id: id,
        );
        unawaited(cubit.load());
        return cubit;
      },
      child: const _MemberDetailView(),
    );
  }
}

class _MemberDetailView extends StatelessWidget {
  const _MemberDetailView();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final AppSession session = context.read<AppSession>();
    return BlocBuilder<MemberDetailCubit, MemberDetailState>(
      builder: (BuildContext context, MemberDetailState state) {
        final Widget back = Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => context.go(AppRoute.team.path),
            icon: const Icon(Icons.arrow_back, size: 20),
            label: Text(l.teamTitle),
          ),
        );
        switch (state.status) {
          case MemberDetailStatus.loading:
            return PageScroll(
              children: <Widget>[back, const SlipListSkeleton(rows: 2)],
            );
          case MemberDetailStatus.notFound:
            return ScreenMessage(
              title: l.teamDetailNotFound,
              actionLabel: l.commonBack,
              onAction: () => context.go(AppRoute.team.path),
            );
          case MemberDetailStatus.failure:
            return ScreenMessage(
              title: errorMessage(state.error, l),
              actionLabel: l.commonRetry,
              onAction: () => context.read<MemberDetailCubit>().load(),
            );
          case MemberDetailStatus.ready:
            final StaffUser member = state.member!;
            final bool isSelf = member.id == session.context?.user.id;
            return PageScroll(
              onRefresh: context.read<MemberDetailCubit>().load,
              children: <Widget>[
                back,
                const SizedBox(height: AppSpacing.xs),
                _HeaderTicket(member: member),
                const SizedBox(height: AppSpacing.xl),
                SectionLabel(l.teamDetailDetails),
                MemberDetailsForm(
                  key: ValueKey<StaffUser>(member),
                  member: member,
                  isSelf: isSelf,
                  branches: session.context?.branches ?? const <Branch>[],
                ),
                const SizedBox(height: AppSpacing.xl),
                SectionLabel(l.teamDetailAccess),
                _AccessSlip(member: member, isSelf: isSelf, state: state),
              ],
            );
        }
      },
    );
  }
}

class _HeaderTicket extends StatelessWidget {
  const _HeaderTicket({required this.member});

  final StaffUser member;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final List<Widget> chips = memberStatusChips(member, l);
    final DateTime? lastLogin = member.lastLoginAt;
    return Ticket(
      head: Row(
        children: <Widget>[
          StaffAvatar(
            id: member.id,
            name: member.fullName,
            size: AvatarSize.lg,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(member.fullName, style: AppTypography.display(size: 26)),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  formatIndianMobile(member.phone),
                  style: AppTypography.mono(color: AppColors.inkSoft),
                ),
                const SizedBox(height: AppSpacing.xs),
                StatusChip(
                  label: member.isAdmin ? l.rolesAdmin : l.rolesStaff,
                  tone: ChipTone.inkGreen,
                ),
              ],
            ),
          ),
        ],
      ),
      stub: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (chips.isNotEmpty) ...<Widget>[
            Wrap(spacing: 6, runSpacing: 6, children: chips),
            const SizedBox(height: AppSpacing.sm),
          ],
          Eyebrow(l.teamDetailLastSignIn),
          const SizedBox(height: 2),
          Text(
            lastLogin == null
                ? l.commonNever
                : AppDates.dateTime(lastLogin, context.languageCode),
            style: AppTypography.body(size: 15.5),
          ),
          if (isLocked(member.lockedUntil, DateTime.now())) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            FormAlert(l.teamDetailLocked),
          ],
        ],
      ),
    );
  }
}

class _AccessSlip extends StatelessWidget {
  const _AccessSlip({
    required this.member,
    required this.isSelf,
    required this.state,
  });

  final StaffUser member;
  final bool isSelf;
  final MemberDetailState state;

  Future<void> _toggle(BuildContext context, {required bool active}) async {
    final AppLocalizations l = context.l10n;
    final MemberDetailCubit cubit = context.read<MemberDetailCubit>();
    if (!active) {
      final bool ok = await showConfirmSheet(
        context,
        title: l.teamDetailActive,
        body: l.teamDetailActiveHint,
        confirmLabel: l.commonContinue,
      );
      if (!ok) return;
    }
    final ApiException? error = await cubit.setActive(active: active);
    if (!context.mounted) return;
    showToast(
      context,
      error == null ? l.teamDetailSaved : errorMessage(error, l),
      error: error != null,
    );
  }

  Future<void> _revoke(BuildContext context) async {
    final AppLocalizations l = context.l10n;
    final MemberDetailCubit cubit = context.read<MemberDetailCubit>();
    final bool ok = await showConfirmSheet(
      context,
      title: l.teamDetailSignOutEverywhere,
      body: l.teamDetailSignOutEverywhereHint,
      confirmLabel: l.teamDetailSignOutEverywhere,
    );
    if (!ok) return;
    final ApiException? error = await cubit.revokeSessions();
    if (!context.mounted) return;
    showToast(
      context,
      error == null ? l.teamDetailSignedOut : errorMessage(error, l),
      error: error != null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final bool busy = state.action != MemberAction.none;
    return Slip(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          if (!isSelf) ...<Widget>[
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 4,
              ),
              value: member.isActive,
              onChanged: busy
                  ? null
                  : (bool value) => unawaited(_toggle(context, active: value)),
              title: Text(
                l.teamDetailActive,
                style: AppTypography.body(weight: 600),
              ),
              subtitle: Text(
                l.teamDetailActiveHint,
                style: AppTypography.body(size: 14, color: AppColors.muted),
              ),
            ),
            const Divider(indent: 18, endIndent: 18),
          ],
          ActionRow(
            icon: Icons.key_outlined,
            title: l.teamDetailResetPassword,
            subtitle: l.teamDetailResetHint,
            onTap: busy
                ? null
                : () => unawaited(showResetPasswordSheet(context, member)),
          ),
          const Divider(indent: 18, endIndent: 18),
          ActionRow(
            icon: Icons.phonelink_erase_outlined,
            title: l.teamDetailSignOutEverywhere,
            subtitle: l.teamDetailSignOutEverywhereHint,
            danger: true,
            onTap: busy ? null : () => unawaited(_revoke(context)),
          ),
        ],
      ),
    );
  }
}

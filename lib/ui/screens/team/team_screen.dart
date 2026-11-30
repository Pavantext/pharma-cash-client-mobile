import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pharmacash_mobile/api/pharmacash_api_client.dart';
import 'package:pharmacash_mobile/app/data/app_session.dart';
import 'package:pharmacash_mobile/bloc/team/team_cubit.dart';
import 'package:pharmacash_mobile/l10n/generated/app_localizations.dart';
import 'package:pharmacash_mobile/models/branch.dart';
import 'package:pharmacash_mobile/models/session_context.dart';
import 'package:pharmacash_mobile/models/staff_user.dart';
import 'package:pharmacash_mobile/ui/core/components/components.dart';
import 'package:pharmacash_mobile/ui/core/design_system/design_system.dart';
import 'package:pharmacash_mobile/ui/core/language/l10n.dart';
import 'package:pharmacash_mobile/ui/core/scaffold/page_scaffolds.dart';
import 'package:pharmacash_mobile/ui/screens/team/add_member_sheet.dart';
import 'package:pharmacash_mobile/ui/screens/team/member_row.dart';
import 'package:pharmacash_mobile/utils/messages.dart';

/// Admin: the team, filtered by branch and role (by the API).
class TeamScreen extends StatelessWidget {
  const TeamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TeamCubit>(
      create: (BuildContext context) {
        final TeamCubit cubit = TeamCubit(
          api: context.read<PharmaCashApiClient>(),
        );
        unawaited(cubit.load());
        return cubit;
      },
      child: const _TeamView(),
    );
  }
}

class _TeamView extends StatelessWidget {
  const _TeamView();

  Future<void> _add(BuildContext context) async {
    final TeamCubit cubit = context.read<TeamCubit>();
    final bool? created = await showAddMemberSheet(context);
    if (created ?? false) await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = context.l10n;
    final SessionContext? session = context.read<AppSession>().context;
    if (session == null) return const SizedBox.shrink();
    return BlocBuilder<TeamCubit, TeamState>(
      builder: (BuildContext context, TeamState state) {
        final TeamCubit cubit = context.read<TeamCubit>();
        final String roleKey = state.filters.role?.name ?? 'all';
        return PageScroll(
          onRefresh: cubit.load,
          children: <Widget>[
            PageHeader(
              title: l.teamTitle,
              subtitle: l.teamSubtitle(state.members.length),
              action: FilledButton.icon(
                onPressed: () => unawaited(_add(context)),
                icon: const Icon(Icons.person_add_alt_1_outlined, size: 20),
                label: Text(l.teamAdd),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(
                children: <Widget>[
                  ChoicePill(
                    label: l.teamAll,
                    showCheck: false,
                    selected: state.filters.branchId == null,
                    onTap: () => cubit.setFilters(role: state.filters.role),
                  ),
                  for (final Branch branch in session.branches) ...<Widget>[
                    const SizedBox(width: AppSpacing.xs),
                    ChoicePill(
                      label: branch.name,
                      showCheck: false,
                      selected: state.filters.branchId == branch.id,
                      onTap: () => cubit.setFilters(
                        branchId: branch.id,
                        role: state.filters.role,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Segmented<String>(
              value: roleKey,
              onChanged: (String key) => cubit.setFilters(
                branchId: state.filters.branchId,
                role: switch (key) {
                  'admin' => UserRole.admin,
                  'staff' => UserRole.staff,
                  _ => null,
                },
              ),
              options: <SegmentOption<String>>[
                SegmentOption<String>(value: 'all', label: l.teamEveryone),
                SegmentOption<String>(value: 'admin', label: l.teamAdmins),
                SegmentOption<String>(value: 'staff', label: l.teamStaff),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            ..._content(context, l, state, session),
          ],
        );
      },
    );
  }

  List<Widget> _content(
    BuildContext context,
    AppLocalizations l,
    TeamState state,
    SessionContext session,
  ) {
    if (state.status == TeamStatus.failure) {
      return <Widget>[FormAlert(errorMessage(state.error, l))];
    }
    if (state.status == TeamStatus.loading ||
        state.status == TeamStatus.initial) {
      if (state.members.isEmpty) return const <Widget>[SlipListSkeleton()];
    }
    if (state.members.isEmpty) {
      return <Widget>[
        EmptyState(
          title: l.teamEmpty,
          hint: l.teamEmptyHint,
          action: AppButton(
            label: l.teamAdd,
            expand: false,
            icon: Icons.person_add_alt_1_outlined,
            onPressed: () => unawaited(_add(context)),
          ),
        ),
      ];
    }
    return <Widget>[
      for (int i = 0; i < state.members.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: SlideIn(
            index: i,
            child: MemberRow(
              member: state.members[i],
              isSelf: state.members[i].id == session.user.id,
            ),
          ),
        ),
    ];
  }
}

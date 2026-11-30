import 'package:equatable/equatable.dart';
import 'package:pharmacash_mobile/models/branch.dart';
import 'package:pharmacash_mobile/models/staff_user.dart';
import 'package:pharmacash_mobile/routing/app_routes.dart';

enum SetupStepId { branches, staff, passwords, google }

class SetupStep extends Equatable {
  const SetupStep({required this.id, required this.done, required this.path});

  final SetupStepId id;
  final bool done;
  final String path;

  @override
  List<Object?> get props => <Object?>[id, done, path];
}

/// The owner's onboarding checklist, derived from data the API already returns.
List<SetupStep> setupChecklist({
  required StaffUser me,
  required List<Branch> branches,
  required List<StaffUser> team,
}) {
  final List<StaffUser> staff = team
      .where((StaffUser u) => u.role == UserRole.staff && u.isActive)
      .toList();
  return <SetupStep>[
    SetupStep(
      id: SetupStepId.branches,
      done: branches.any((Branch b) => b.isActive),
      path: AppRoute.branches.path,
    ),
    SetupStep(
      id: SetupStepId.staff,
      done: staff.isNotEmpty,
      path: AppRoute.team.path,
    ),
    SetupStep(
      id: SetupStepId.passwords,
      done:
          staff.isNotEmpty &&
          staff.every((StaffUser u) => !u.mustChangePassword),
      path: AppRoute.team.path,
    ),
    SetupStep(
      id: SetupStepId.google,
      done: me.googleLinked,
      path: AppRoute.me.path,
    ),
  ];
}

class BranchHeadcount extends Equatable {
  const BranchHeadcount({required this.branch, required this.count});

  final Branch branch;
  final int count;

  @override
  List<Object?> get props => <Object?>[branch, count];
}

/// Active staff per open branch, for the owner's "team at a glance" row.
List<BranchHeadcount> headcountByBranch(
  List<Branch> branches,
  List<StaffUser> team,
) {
  return branches
      .where((Branch b) => b.isActive)
      .map(
        (Branch branch) => BranchHeadcount(
          branch: branch,
          count: team
              .where(
                (StaffUser u) =>
                    u.isActive &&
                    u.role == UserRole.staff &&
                    u.branches.any((BranchSummary b) => b.id == branch.id),
              )
              .length,
        ),
      )
      .toList();
}

part of 'owner_overview_cubit.dart';

enum OwnerOverviewStatus { initial, loading, ready, failure }

final class OwnerOverviewState extends Equatable {
  const OwnerOverviewState({
    this.status = OwnerOverviewStatus.initial,
    this.branches = const <Branch>[],
    this.team = const <StaffUser>[],
    this.error,
  });

  final OwnerOverviewStatus status;
  final List<Branch> branches;
  final List<StaffUser> team;
  final ApiException? error;

  @override
  List<Object?> get props => <Object?>[status, branches, team, error];
}

part of 'team_cubit.dart';

enum TeamStatus { initial, loading, ready, failure }

final class TeamState extends Equatable {
  const TeamState({
    this.status = TeamStatus.initial,
    this.members = const <StaffUser>[],
    this.filters = const UserFilters(),
    this.error,
  });

  final TeamStatus status;
  final List<StaffUser> members;
  final UserFilters filters;
  final ApiException? error;

  TeamState copyWith({
    TeamStatus? status,
    List<StaffUser>? members,
    UserFilters? filters,
    ApiException? error,
    bool clearError = false,
  }) {
    return TeamState(
      status: status ?? this.status,
      members: members ?? this.members,
      filters: filters ?? this.filters,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => <Object?>[status, members, filters, error];
}

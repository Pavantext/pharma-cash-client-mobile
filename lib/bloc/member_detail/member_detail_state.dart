part of 'member_detail_cubit.dart';

enum MemberDetailStatus { loading, ready, notFound, failure }

enum MemberAction { none, saving, toggling, resetting, revoking }

final class MemberDetailState extends Equatable {
  const MemberDetailState({
    this.status = MemberDetailStatus.loading,
    this.member,
    this.action = MemberAction.none,
    this.error,
  });

  final MemberDetailStatus status;
  final StaffUser? member;
  final MemberAction action;

  /// Loading failure.
  final ApiException? error;

  MemberDetailState copyWith({
    MemberDetailStatus? status,
    StaffUser? member,
    MemberAction? action,
  }) {
    return MemberDetailState(
      status: status ?? this.status,
      member: member ?? this.member,
      action: action ?? this.action,
      error: error,
    );
  }

  @override
  List<Object?> get props => <Object?>[status, member, action, error];
}

part of 'branches_cubit.dart';

enum BranchesStatus { initial, loading, ready, failure }

final class BranchesState extends Equatable {
  const BranchesState({
    this.status = BranchesStatus.initial,
    this.branches = const <Branch>[],
    this.includeInactive = false,
    this.error,
  });

  final BranchesStatus status;
  final List<Branch> branches;
  final bool includeInactive;
  final ApiException? error;

  BranchesState copyWith({BranchesStatus? status, bool? includeInactive}) {
    return BranchesState(
      status: status ?? this.status,
      branches: branches,
      includeInactive: includeInactive ?? this.includeInactive,
      error: error,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    branches,
    includeInactive,
    error,
  ];
}

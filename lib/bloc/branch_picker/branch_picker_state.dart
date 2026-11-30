part of 'branch_picker_cubit.dart';

final class BranchPickerState extends Equatable {
  const BranchPickerState({this.pendingId, this.stampedId, this.error});

  /// The branch being selected right now.
  final String? pendingId;

  /// The branch that was just stamped "on duty".
  final String? stampedId;

  final ApiException? error;

  bool get busy => pendingId != null || stampedId != null;

  @override
  List<Object?> get props => <Object?>[pendingId, stampedId, error];
}

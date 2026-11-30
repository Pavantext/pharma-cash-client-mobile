import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/app/auth/session_controller.dart';

part 'branch_picker_state.dart';

/// "Where are you working today?": select → stamp → home.
class BranchPickerCubit extends Cubit<BranchPickerState> {
  BranchPickerCubit({required this._session})
    : super(const BranchPickerState());

  final SessionController _session;

  Future<void> select(String branchId) async {
    if (state.pendingId != null || state.stampedId != null) return;
    emit(BranchPickerState(pendingId: branchId));
    try {
      await _session.selectBranch(branchId);
      emit(BranchPickerState(stampedId: branchId));
    } on ApiException catch (error) {
      emit(BranchPickerState(error: error));
    }
  }
}

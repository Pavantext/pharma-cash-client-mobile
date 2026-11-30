import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/api/pharmacash_api_client.dart';
import 'package:pharmacash_mobile/models/branch.dart';

part 'branches_state.dart';

class BranchesCubit extends Cubit<BranchesState> {
  BranchesCubit({required this._api}) : super(const BranchesState());

  final PharmaCashApiClient _api;

  Future<void> load() async {
    final bool includeInactive = state.includeInactive;
    emit(state.copyWith(status: BranchesStatus.loading));
    try {
      final List<Branch> branches = await _api.branches.list(
        includeInactive: includeInactive,
      );
      if (includeInactive != state.includeInactive) return;
      emit(
        BranchesState(
          status: BranchesStatus.ready,
          branches: branches,
          includeInactive: includeInactive,
        ),
      );
    } on ApiException catch (error) {
      emit(
        BranchesState(
          status: BranchesStatus.failure,
          branches: state.branches,
          includeInactive: includeInactive,
          error: error,
        ),
      );
    }
  }

  Future<void> showClosed({required bool value}) async {
    emit(state.copyWith(includeInactive: value));
    await load();
  }
}

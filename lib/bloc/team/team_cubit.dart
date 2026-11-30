import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/api/pharmacash_api_client.dart';
import 'package:pharmacash_mobile/models/payloads.dart';
import 'package:pharmacash_mobile/models/staff_user.dart';

part 'team_state.dart';

/// The team list. Filtering is done by the API (branch_id / role).
class TeamCubit extends Cubit<TeamState> {
  TeamCubit({required this._api}) : super(const TeamState());

  final PharmaCashApiClient _api;

  Future<void> load() async {
    final UserFilters filters = state.filters;
    emit(state.copyWith(status: TeamStatus.loading, clearError: true));
    try {
      final List<StaffUser> members = await _api.users.list(filters);
      if (filters != state.filters) return; // a newer filter is loading
      emit(state.copyWith(status: TeamStatus.ready, members: members));
    } on ApiException catch (error) {
      emit(state.copyWith(status: TeamStatus.failure, error: error));
    }
  }

  Future<void> setFilters({String? branchId, UserRole? role}) async {
    emit(
      state.copyWith(
        filters: UserFilters(branchId: branchId, role: role),
      ),
    );
    await load();
  }
}

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/api/pharmacash_api_client.dart';
import 'package:pharmacash_mobile/models/branch.dart';
import 'package:pharmacash_mobile/models/payloads.dart';
import 'package:pharmacash_mobile/models/staff_user.dart';

part 'owner_overview_state.dart';

/// Data for the owner's setup checklist and team-at-a-glance on Home.
class OwnerOverviewCubit extends Cubit<OwnerOverviewState> {
  OwnerOverviewCubit({required this._api}) : super(const OwnerOverviewState());

  final PharmaCashApiClient _api;

  Future<void> load() async {
    emit(
      OwnerOverviewState(
        status: OwnerOverviewStatus.loading,
        branches: state.branches,
        team: state.team,
      ),
    );
    try {
      final Future<List<Branch>> branches = _api.branches.list();
      final Future<List<StaffUser>> team = _api.users.list(const UserFilters());
      await Future.wait<Object>(<Future<Object>>[branches, team]);
      emit(
        OwnerOverviewState(
          status: OwnerOverviewStatus.ready,
          branches: await branches,
          team: await team,
        ),
      );
    } on ApiException catch (error) {
      emit(
        OwnerOverviewState(status: OwnerOverviewStatus.failure, error: error),
      );
    }
  }
}

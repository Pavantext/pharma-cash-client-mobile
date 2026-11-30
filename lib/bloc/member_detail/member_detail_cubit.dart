import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/api/pharmacash_api_client.dart';
import 'package:pharmacash_mobile/models/payloads.dart';
import 'package:pharmacash_mobile/models/staff_user.dart';

part 'member_detail_state.dart';

/// One team member: details, access, password reset, sign out everywhere.
/// Actions return null on success or the failure, so the screen can show
/// the matching message.
class MemberDetailCubit extends Cubit<MemberDetailState> {
  MemberDetailCubit({required this._api, required this._id})
    : super(const MemberDetailState());

  final PharmaCashApiClient _api;
  final String _id;

  Future<void> load() async {
    if (_id.isEmpty) {
      emit(const MemberDetailState(status: MemberDetailStatus.notFound));
      return;
    }
    emit(state.copyWith(status: MemberDetailStatus.loading));
    try {
      final StaffUser member = await _api.users.get(_id);
      emit(MemberDetailState(status: MemberDetailStatus.ready, member: member));
    } on ApiException catch (error) {
      emit(
        MemberDetailState(
          status: error.statusCode == 404 || error.statusCode == 422
              ? MemberDetailStatus.notFound
              : MemberDetailStatus.failure,
          error: error,
        ),
      );
    }
  }

  Future<ApiException?> save(UpdateUserPayload payload) =>
      _update(MemberAction.saving, payload);

  Future<ApiException?> setActive({required bool active}) => _update(
    MemberAction.toggling,
    UpdateUserPayload(<String, dynamic>{'is_active': active}),
  );

  Future<ApiException?> resetPassword(String newPassword) =>
      _run(MemberAction.resetting, () async {
        await _api.users.resetPassword(_id, newPassword);
        return _api.users.get(_id);
      });

  Future<ApiException?> revokeSessions() =>
      _run(MemberAction.revoking, () async {
        await _api.users.revokeSessions(_id);
        return state.member;
      });

  Future<ApiException?> _update(
    MemberAction action,
    UpdateUserPayload payload,
  ) => _run(action, () => _api.users.update(_id, payload));

  Future<ApiException?> _run(
    MemberAction action,
    Future<StaffUser?> Function() call,
  ) async {
    if (state.action != MemberAction.none) return null;
    emit(state.copyWith(action: action));
    try {
      final StaffUser? member = await call();
      emit(state.copyWith(action: MemberAction.none, member: member));
      return null;
    } on ApiException catch (error) {
      emit(state.copyWith(action: MemberAction.none));
      return error;
    }
  }
}

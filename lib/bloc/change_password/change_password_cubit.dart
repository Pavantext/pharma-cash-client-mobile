import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/app/auth/session_controller.dart';
import 'package:pharmacash_mobile/models/session_context.dart';

part 'change_password_state.dart';

/// Replaces a temporary password (forced) or changes it from Me. The live
/// rule checklist is computed in the UI from utils/validation.dart.
class ChangePasswordCubit extends Cubit<ChangePasswordState> {
  ChangePasswordCubit({required this._session})
    : super(const ChangePasswordState());

  final SessionController _session;

  Future<void> submit({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (state.status == ChangePasswordStatus.submitting) return;
    emit(const ChangePasswordState(status: ChangePasswordStatus.submitting));
    try {
      final SessionContext session = await _session.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      emit(
        ChangePasswordState(
          status: ChangePasswordStatus.success,
          session: session,
        ),
      );
    } on ApiException catch (error) {
      emit(
        ChangePasswordState(status: ChangePasswordStatus.failure, error: error),
      );
    }
  }

  void clearError() {
    if (state.error != null) emit(const ChangePasswordState());
  }
}

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/api/pharmacash_api_client.dart';
import 'package:pharmacash_mobile/models/payloads.dart';
import 'package:pharmacash_mobile/models/staff_user.dart';
import 'package:pharmacash_mobile/utils/phone.dart';
import 'package:pharmacash_mobile/utils/validation.dart';

part 'add_member_state.dart';

/// Creates an employee with a temporary password; on success the sheet
/// switches to the share view.
class AddMemberCubit extends Cubit<AddMemberState> {
  AddMemberCubit({required this._api}) : super(const AddMemberState());

  final PharmaCashApiClient _api;

  Future<void> submit({
    required String fullName,
    required String phone,
    required String email,
    required UserRole role,
    required String password,
    required Set<String> branchIds,
  }) async {
    if (state.status == AddMemberStatus.submitting) return;
    final String? normalizedPhone = normalizeIndianMobile(phone);
    final Map<String, String> errors = <String, String>{
      if (validateName(fullName) case final String key) 'fullName': key,
      if (normalizedPhone == null) 'phone': 'phone',
      if (validateOptionalEmail(email) case final String key) 'email': key,
      if (!allRulesPass(passwordRules(password, phone: normalizedPhone)))
        'password': 'weakPassword',
      if (role == UserRole.staff && branchIds.isEmpty)
        'branches': 'branchesRequired',
    };
    if (errors.isNotEmpty) {
      emit(AddMemberState(fieldErrors: errors));
      return;
    }
    emit(const AddMemberState(status: AddMemberStatus.submitting));
    try {
      final StaffUser created = await _api.users.create(
        CreateUserPayload(
          fullName: fullName.trim(),
          phone: normalizedPhone!,
          email: emptyToNull(email)?.toLowerCase(),
          role: role,
          password: password,
          branchIds: branchIds.toList(),
        ),
      );
      emit(
        AddMemberState(
          status: AddMemberStatus.created,
          created: created,
          password: password,
        ),
      );
    } on ApiException catch (error) {
      emit(AddMemberState(status: AddMemberStatus.failure, error: error));
    }
  }

  void reset() => emit(const AddMemberState());
}

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/api/pharmacash_api_client.dart';
import 'package:pharmacash_mobile/models/branch.dart';
import 'package:pharmacash_mobile/models/payloads.dart';
import 'package:pharmacash_mobile/utils/phone.dart';
import 'package:pharmacash_mobile/utils/validation.dart';

part 'branch_form_state.dart';

/// Add or edit a branch (the code can only be set when creating).
class BranchFormCubit extends Cubit<BranchFormState> {
  BranchFormCubit({required this._api, this.editing})
    : super(const BranchFormState());

  final PharmaCashApiClient _api;

  /// Null when adding a new branch.
  final Branch? editing;

  Future<void> save({
    required String code,
    required String name,
    required String area,
    required String address,
    required String phone,
    required bool isMain,
    required bool isActive,
  }) async {
    if (state.status == BranchFormStatus.saving) return;
    final Branch? existing = editing;
    final Map<String, String> errors = <String, String>{
      if (existing == null)
        if (validateBranchCode(code) case final String key) 'code': key,
      if (validateName(name) case final String key) 'name': key,
      if (validateName(area) case final String key) 'area': key,
      if (validateOptionalPhone(phone) case final String key) 'phone': key,
    };
    if (errors.isNotEmpty) {
      emit(BranchFormState(fieldErrors: errors));
      return;
    }
    final String? normalizedPhone = phone.trim().isEmpty
        ? null
        : normalizeIndianMobile(phone);
    emit(const BranchFormState(status: BranchFormStatus.saving));
    try {
      final Branch saved = existing == null
          ? await _api.branches.create(
              CreateBranchPayload(
                code: code.trim().toUpperCase(),
                name: name.trim(),
                area: area.trim(),
                address: emptyToNull(address),
                phone: normalizedPhone,
                isMain: isMain,
              ),
            )
          : await _api.branches.update(
              existing.id,
              UpdateBranchPayload(
                name: name.trim(),
                area: area.trim(),
                address: emptyToNull(address),
                phone: normalizedPhone,
                isMain: isMain,
                isActive: isActive,
              ),
            );
      emit(BranchFormState(status: BranchFormStatus.saved, saved: saved));
    } on ApiException catch (error) {
      emit(BranchFormState(status: BranchFormStatus.failure, error: error));
    }
  }
}

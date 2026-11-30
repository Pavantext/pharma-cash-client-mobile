part of 'branch_form_cubit.dart';

enum BranchFormStatus { idle, saving, saved, failure }

final class BranchFormState extends Equatable {
  const BranchFormState({
    this.status = BranchFormStatus.idle,
    this.fieldErrors = const <String, String>{},
    this.error,
    this.saved,
  });

  final BranchFormStatus status;
  final Map<String, String> fieldErrors;
  final ApiException? error;
  final Branch? saved;

  @override
  List<Object?> get props => <Object?>[status, fieldErrors, error, saved];
}

part of 'add_member_cubit.dart';

enum AddMemberStatus { idle, submitting, created, failure }

final class AddMemberState extends Equatable {
  const AddMemberState({
    this.status = AddMemberStatus.idle,
    this.fieldErrors = const <String, String>{},
    this.error,
    this.created,
    this.password,
  });

  final AddMemberStatus status;

  /// Field → validation key (see utils/messages.dart validationMessage).
  final Map<String, String> fieldErrors;
  final ApiException? error;
  final StaffUser? created;

  /// The temporary password, for the share view.
  final String? password;

  @override
  List<Object?> get props => <Object?>[
    status,
    fieldErrors,
    error,
    created,
    password,
  ];
}

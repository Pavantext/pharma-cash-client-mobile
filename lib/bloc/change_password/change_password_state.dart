part of 'change_password_cubit.dart';

enum ChangePasswordStatus { idle, submitting, success, failure }

final class ChangePasswordState extends Equatable {
  const ChangePasswordState({
    this.status = ChangePasswordStatus.idle,
    this.error,
    this.session,
  });

  final ChangePasswordStatus status;
  final ApiException? error;

  /// The refreshed session after success.
  final SessionContext? session;

  @override
  List<Object?> get props => <Object?>[status, error, session];
}

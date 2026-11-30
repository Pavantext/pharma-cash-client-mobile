part of 'login_bloc.dart';

enum LoginStatus { initial, loading, success, failure }

final class LoginState extends Equatable {
  const LoginState({
    this.status = LoginStatus.initial,
    this.phoneError,
    this.passwordError,
    this.error,
    this.session,
  });

  final LoginStatus status;

  /// Validation keys (see utils/validation.dart).
  final String? phoneError;
  final String? passwordError;

  /// Server failure.
  final ApiException? error;

  /// Set on success (for the welcome message).
  final SessionContext? session;

  bool get hasErrors =>
      phoneError != null || passwordError != null || error != null;

  @override
  List<Object?> get props => <Object?>[
    status,
    phoneError,
    passwordError,
    error,
    session,
  ];
}

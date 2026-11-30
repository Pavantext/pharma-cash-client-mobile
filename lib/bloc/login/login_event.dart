part of 'login_bloc.dart';

sealed class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object?> get props => <Object?>[];
}

final class LoginSubmitted extends LoginEvent {
  const LoginSubmitted({required this.phone, required this.password});

  final String phone;
  final String password;

  @override
  List<Object?> get props => <Object?>[phone, password];
}

/// The Google sheet returned an ID token.
final class LoginGoogleTokenReceived extends LoginEvent {
  const LoginGoogleTokenReceived(this.idToken);

  final String idToken;

  @override
  List<Object?> get props => <Object?>[idToken];
}

/// Google sign-in failed before reaching our server.
final class LoginGoogleFailed extends LoginEvent {
  const LoginGoogleFailed();
}

/// Any field changed: clear old errors.
final class LoginFieldEdited extends LoginEvent {
  const LoginFieldEdited();
}

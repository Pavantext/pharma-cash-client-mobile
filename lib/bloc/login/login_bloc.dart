import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/app/auth/session_controller.dart';
import 'package:pharmacash_mobile/models/session_context.dart';
import 'package:pharmacash_mobile/utils/phone.dart';
import 'package:pharmacash_mobile/utils/validation.dart';

part 'login_event.dart';
part 'login_state.dart';

/// Phone + password and Google sign-in.
///
/// | Event | Resulting status |
/// |---|---|
/// | [LoginSubmitted] | invalid fields → initial with field errors; else loading → success \| failure |
/// | [LoginGoogleTokenReceived] | loading → success \| failure |
/// | [LoginGoogleFailed] | failure |
/// | [LoginFieldEdited] | errors cleared |
///
/// On success [SessionController] updates the app session and the router
/// takes over navigation.
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({required this._session}) : super(const LoginState()) {
    on<LoginSubmitted>(_onSubmitted);
    on<LoginGoogleTokenReceived>(_onGoogleToken);
    on<LoginGoogleFailed>(_onGoogleFailed);
    on<LoginFieldEdited>(_onFieldEdited);
  }

  final SessionController _session;

  Future<void> _onSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    if (state.status == LoginStatus.loading) return;
    final String? phoneError = validatePhone(event.phone);
    final String? passwordError = validateRequired(event.password);
    if (phoneError != null || passwordError != null) {
      emit(LoginState(phoneError: phoneError, passwordError: passwordError));
      return;
    }
    emit(const LoginState(status: LoginStatus.loading));
    try {
      final SessionContext context = await _session.loginWithPassword(
        phone: normalizeIndianMobile(event.phone)!,
        password: event.password,
      );
      emit(LoginState(status: LoginStatus.success, session: context));
    } on ApiException catch (error) {
      emit(LoginState(status: LoginStatus.failure, error: error));
    }
  }

  Future<void> _onGoogleToken(
    LoginGoogleTokenReceived event,
    Emitter<LoginState> emit,
  ) async {
    emit(const LoginState(status: LoginStatus.loading));
    try {
      final SessionContext context = await _session.loginWithGoogle(
        event.idToken,
      );
      emit(LoginState(status: LoginStatus.success, session: context));
    } on ApiException catch (error) {
      emit(LoginState(status: LoginStatus.failure, error: error));
    }
  }

  void _onGoogleFailed(LoginGoogleFailed event, Emitter<LoginState> emit) {
    emit(
      const LoginState(
        status: LoginStatus.failure,
        error: ApiException(statusCode: 401, code: 'google_failed'),
      ),
    );
  }

  void _onFieldEdited(LoginFieldEdited event, Emitter<LoginState> emit) {
    if (state.hasErrors) emit(const LoginState());
  }
}

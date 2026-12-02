import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/app/auth/customer_session_controller.dart';
import 'package:pharmacash_mobile/models/customer.dart';

part 'customer_login_state.dart';

/// Customer sign-in, driven by /customer-auth/config: a WhatsApp code, or
/// (activation mode) a code from the pharmacy + PIN, then PIN sign-in.
/// Success signs the customer session in and the router takes over.
class CustomerLoginCubit extends Cubit<CustomerLoginState> {
  CustomerLoginCubit({required this._controller, DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(const CustomerLoginState());

  final CustomerSessionController _controller;
  final DateTime Function() _now;

  Future<void> loadConfig() async {
    emit(const CustomerLoginState());
    try {
      final CustomerAuthConfig config = await _controller.api.auth.config();
      if (isClosed) return;
      emit(
        CustomerLoginState(
          status: CustomerLoginStatus.ready,
          config: config,
          // Without WhatsApp, returning customers sign in with their PIN.
          view: config.whatsapp
              ? CustomerLoginView.phone
              : CustomerLoginView.pin,
        ),
      );
    } on ApiException catch (error) {
      if (!isClosed) {
        emit(
          CustomerLoginState(status: CustomerLoginStatus.failure, error: error),
        );
      }
    }
  }

  void show(CustomerLoginView view) {
    if (state.working) return;
    emit(state.copyWith(view: view, error: null));
  }

  /// WhatsApp: send a code to [phone] (already +91…).
  Future<void> sendCode({required String phone, String? locale}) =>
      _run(() async {
        final OtpStart started = await _controller.requestOtp(
          phone: phone,
          locale: locale,
        );
        if (isClosed) return;
        emit(
          state.copyWith(
            view: CustomerLoginView.code,
            phone: phone,
            challenge: started,
            sentAt: _now(),
            working: false,
            error: null,
          ),
        );
      });

  Future<void> resend({String? locale}) async {
    final String? phone = state.phone;
    if (phone != null) await sendCode(phone: phone, locale: locale);
  }

  Future<void> verify({required String code, String? locale}) async {
    final OtpStart? challenge = state.challenge;
    if (challenge == null) return;
    await _run(
      () => _controller.verifyOtp(
        challengeId: challenge.challengeId,
        code: code,
        locale: locale,
      ),
    );
  }

  /// First time with a code from the pharmacy: sets the PIN too.
  Future<void> activate({
    required String phone,
    required String code,
    required String pin,
    String? locale,
  }) => _run(
    () => _controller.activate(
      phone: phone,
      code: code,
      pin: pin,
      locale: locale,
    ),
  );

  Future<void> pinLogin({required String phone, required String pin}) =>
      _run(() => _controller.pinLogin(phone: phone, pin: pin));

  Future<void> _run(Future<void> Function() call) async {
    if (state.working) return;
    emit(state.copyWith(working: true, error: null));
    try {
      await call();
      // Signed in: the router leaves this screen. If it is still here
      // (say a code was just sent), stop the spinner.
      if (!isClosed && state.working) emit(state.copyWith(working: false));
    } on ApiException catch (error) {
      if (!isClosed) emit(state.copyWith(working: false, error: error));
    }
  }
}

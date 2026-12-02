import 'dart:async';

import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/api/customer_api_client.dart';
import 'package:pharmacash_mobile/app/data/customer_session.dart';
import 'package:pharmacash_mobile/models/customer.dart';

/// Everything that starts, changes or ends a customer session.
class CustomerSessionController {
  CustomerSessionController({required this.api, required this.session}) {
    api
      ..onTokens = _onTokens
      ..onSessionEnded = _onSessionEnded;
  }

  final CustomerApiClient api;
  final CustomerSession session;

  /// On launch (or when switching to the customer side): swap the saved
  /// refresh token for a new session.
  Future<void> restore() async {
    final String? saved = await api.tokens.readRefreshToken();
    if (saved == null) {
      session.signOut();
      return;
    }
    session.markRestoring();
    try {
      final CustomerTokens tokens = await api.refresher.refresh();
      session.signIn(tokens.me);
    } on ApiException catch (error) {
      if (error.isNetwork || error.statusCode >= 500) {
        session.markUnreachable();
        return;
      }
      await api.tokens.clear();
      session.signOut();
    }
  }

  Future<OtpStart> requestOtp({required String phone, String? locale}) =>
      api.auth.requestOtp(phone: phone, locale: locale);

  Future<CustomerMe> verifyOtp({
    required String challengeId,
    required String code,
    String? locale,
  }) => _signIn(
    api.auth.verifyOtp(challengeId: challengeId, code: code, locale: locale),
  );

  Future<CustomerMe> activate({
    required String phone,
    required String code,
    required String pin,
    String? locale,
  }) => _signIn(
    api.auth.activate(phone: phone, code: code, pin: pin, locale: locale),
  );

  Future<CustomerMe> pinLogin({required String phone, required String pin}) =>
      _signIn(api.auth.pinLogin(phone: phone, pin: pin));

  Future<CustomerMe> reload() async {
    final CustomerMe me = await api.wallet.me();
    session.update(me);
    return me;
  }

  Future<CustomerMe> updateProfile({String? fullName, String? locale}) async {
    final CustomerMe me = await api.wallet.update(
      fullName: fullName,
      locale: locale,
    );
    session.update(me);
    return me;
  }

  Future<void> changePin({
    required String currentPin,
    required String newPin,
  }) => api.wallet.changePin(currentPin: currentPin, newPin: newPin);

  /// Sign out this device. Local data is wiped even if the call fails.
  Future<void> logout() async {
    try {
      await api.auth.logout(refreshToken: await api.tokens.readRefreshToken());
    } on ApiException {
      // Offline or already ended: signing out locally is what matters.
    } finally {
      await _endLocally();
    }
  }

  Future<CustomerMe> _signIn(Future<CustomerTokens> call) async {
    final CustomerTokens tokens = await api.adopt(await call);
    session.signIn(tokens.me);
    return tokens.me;
  }

  void _onTokens(CustomerTokens tokens) => session.update(tokens.me);

  void _onSessionEnded() => unawaited(_endLocally());

  Future<void> _endLocally() async {
    await api.tokens.clear();
    session.signOut();
  }
}

import 'dart:async';

import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/api/pharmacash_api_client.dart';
import 'package:pharmacash_mobile/app/data/app_session.dart';
import 'package:pharmacash_mobile/models/session_context.dart';

/// Everything that starts, changes or ends a session. Blocs call this; it
/// keeps [AppSession] (and therefore the router) up to date.
class SessionController {
  SessionController({required this.api, required this.session}) {
    api
      ..onTokens = _onTokens
      ..onSessionEnded = _onSessionEnded;
  }

  final PharmaCashApiClient api;
  final AppSession session;

  /// On launch: swap the saved refresh token for a new session.
  Future<void> restore() async {
    session.markRestoring();
    final String? saved = await api.tokens.readRefreshToken();
    if (saved == null) {
      session.signOut();
      return;
    }
    try {
      final TokenResponse tokens = await api.refresher.refresh();
      session.signIn(tokens.context);
    } on ApiException catch (error) {
      if (error.isNetwork || error.statusCode >= 500) {
        // Keep the token: we just couldn't check it. The splash offers a retry.
        session.markUnreachable();
        return;
      }
      await api.tokens.clear();
      session.signOut();
    }
  }

  Future<SessionContext> loginWithPassword({
    required String phone,
    required String password,
  }) async {
    final TokenResponse tokens = await api.adopt(
      await api.auth.login(phone: phone, password: password),
    );
    session.signIn(tokens.context);
    return tokens.context;
  }

  Future<SessionContext> loginWithGoogle(String idToken) async {
    final TokenResponse tokens = await api.adopt(
      await api.auth.loginWithGoogle(idToken: idToken),
    );
    session.signIn(tokens.context);
    return tokens.context;
  }

  Future<SessionContext> selectBranch(String branchId) async {
    final SessionContext context = await api.auth.selectBranch(branchId);
    session.update(context);
    return context;
  }

  Future<SessionContext> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await api.auth.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    return reload();
  }

  Future<SessionContext> reload() async {
    final SessionContext context = await api.auth.me();
    session.update(context);
    return context;
  }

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

  Future<void> logoutEverywhere() async {
    try {
      await api.auth.logoutEverywhere();
    } on ApiException {
      // Same as above.
    } finally {
      await _endLocally();
    }
  }

  void _onTokens(TokenResponse tokens) {
    session.update(tokens.context);
  }

  void _onSessionEnded() {
    unawaited(_endLocally());
  }

  Future<void> _endLocally() async {
    await api.tokens.clear();
    session.signOut();
  }
}

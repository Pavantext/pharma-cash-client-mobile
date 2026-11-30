import 'package:flutter/foundation.dart';

/// Build-time configuration, passed with `--dart-define` or
/// `--dart-define-from-file=config/dev.json`.
abstract final class ApiConfig {
  static const String _baseUrlOverride = String.fromEnvironment('API_BASE_URL');

  /// Google OAuth *web* client id used as the server client id. Empty hides
  /// the Google button.
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  /// The PharmaCash API, including the version prefix.
  static String get baseUrl {
    if (_baseUrlOverride.isNotEmpty) return _baseUrlOverride;
    // The Android emulator reaches the host machine through 10.0.2.2.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api/v1';
    }
    return 'http://localhost:8000/api/v1';
  }

  static bool get googleSignInEnabled =>
      !kIsWeb && googleServerClientId.isNotEmpty;

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 25);
}

/// Keys stored in Dio's `RequestOptions.extra`.
abstract final class ApiRequestExtra {
  /// Auth calls that must never trigger 401 → refresh → retry.
  static const String skipRefresh = 'pc.skipRefresh';

  /// Set on a request that was already replayed after a refresh.
  static const String retried = 'pc.retried';
}

abstract final class Endpoints {
  static const String login = '/auth/login';
  static const String google = '/auth/google';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String logoutAll = '/auth/logout-all';
  static const String me = '/auth/me';
  static const String selectBranch = '/auth/select-branch';
  static const String changePassword = '/auth/change-password';

  static const String users = '/users';
  static String user(String id) => '/users/${Uri.encodeComponent(id)}';
  static String resetPassword(String id) => '${user(id)}/reset-password';
  static String revokeSessions(String id) => '${user(id)}/revoke-sessions';

  static const String branches = '/branches';
  static String branch(String id) => '/branches/${Uri.encodeComponent(id)}';
}

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pharmacash_mobile/models/session_context.dart';

/// Where the long-lived refresh token is kept between app launches.
abstract interface class RefreshTokenStore {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> clear();
}

/// Keychain (iOS) / Keystore-backed storage (Android).
class SecureRefreshTokenStore implements RefreshTokenStore {
  SecureRefreshTokenStore({FlutterSecureStorage? storage, this.key = staffKey})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            iOptions: IOSOptions(
              // Never synced to iCloud or restored onto another device.
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
          );

  /// Staff and customer sessions are kept apart, each under its own key.
  static const String staffKey = 'pc.refresh_token';
  static const String customerKey = 'pc.customer_refresh_token';

  final String key;
  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: key);

  @override
  Future<void> write(String token) => _storage.write(key: key, value: token);

  @override
  Future<void> clear() => _storage.delete(key: key);
}

/// For tests.
class MemoryRefreshTokenStore implements RefreshTokenStore {
  MemoryRefreshTokenStore([this._token]);

  String? _token;

  @override
  Future<String?> read() async => _token;

  @override
  Future<void> write(String token) async => _token = token;

  @override
  Future<void> clear() async => _token = null;
}

/// The tokens of the current session. The access token is only ever held in
/// memory; the refresh token is written to [RefreshTokenStore] the moment the
/// server issues one (it rotates on every refresh).
class SessionTokens {
  SessionTokens({required this._store});

  final RefreshTokenStore _store;
  String? accessToken;

  Future<String?> readRefreshToken() => _store.read();

  Future<void> save(TokenResponse tokens) =>
      saveRaw(access: tokens.accessToken, refresh: tokens.refreshToken);

  Future<void> saveRaw({required String access, String? refresh}) async {
    if (refresh != null) await _store.write(refresh);
    accessToken = access;
  }

  Future<void> clear() async {
    accessToken = null;
    await _store.clear();
  }
}

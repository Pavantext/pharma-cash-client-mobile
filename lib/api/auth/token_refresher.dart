import 'package:pharmacash_mobile/models/session_context.dart';

typedef RefreshCall = Future<TokenResponse> Function();

/// Runs at most one refresh at a time: every caller that needs a new access
/// token while a refresh is in flight awaits the same future.
///
/// This matters because the server treats a refresh token presented twice as
/// stolen and ends the whole session.
class TokenRefresher {
  TokenRefresher(this._call);

  final RefreshCall _call;
  Future<TokenResponse>? _inFlight;

  Future<TokenResponse> refresh() {
    final Future<TokenResponse>? existing = _inFlight;
    if (existing != null) return existing;
    final Future<TokenResponse> started = _call().whenComplete(() {
      _inFlight = null;
    });
    _inFlight = started;
    return started;
  }
}

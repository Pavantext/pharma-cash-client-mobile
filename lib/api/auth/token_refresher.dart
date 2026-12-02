/// Runs at most one refresh at a time: every caller that needs a new access
/// token while a refresh is in flight awaits the same future.
///
/// This matters because the server treats a refresh token presented twice as
/// stolen and ends the whole session. Used for both staff and customer
/// sessions ([T] is the token response type).
class TokenRefresher<T> {
  TokenRefresher(this._call);

  final Future<T> Function() _call;
  Future<T>? _inFlight;

  Future<T> refresh() {
    final Future<T>? existing = _inFlight;
    if (existing != null) return existing;
    final Future<T> started = _call().whenComplete(() {
      _inFlight = null;
    });
    _inFlight = started;
    return started;
  }
}

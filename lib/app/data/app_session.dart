import 'package:flutter/foundation.dart';
import 'package:pharmacash_mobile/models/session_context.dart';

enum SessionStatus {
  /// Checking the saved refresh token on launch.
  restoring,

  /// Couldn't reach the server while restoring; the saved token is kept.
  unreachable,
  signedOut,
  signedIn,
}

/// The signed-in employee. The router listens to this to guard routes.
class AppSession extends ChangeNotifier {
  SessionStatus _status = SessionStatus.restoring;
  SessionContext? _context;

  SessionStatus get status => _status;
  SessionContext? get context => _context;
  bool get isRestoring =>
      _status == SessionStatus.restoring ||
      _status == SessionStatus.unreachable;

  void signIn(SessionContext context) {
    _context = context;
    _status = SessionStatus.signedIn;
    notifyListeners();
  }

  /// New data for the same session (branch chosen, password changed, …).
  void update(SessionContext context) {
    if (_status != SessionStatus.signedIn) return;
    if (_context == context) return;
    _context = context;
    notifyListeners();
  }

  void signOut() {
    if (_status == SessionStatus.signedOut && _context == null) return;
    _context = null;
    _status = SessionStatus.signedOut;
    notifyListeners();
  }

  void markRestoring() {
    _status = SessionStatus.restoring;
    notifyListeners();
  }

  void markUnreachable() {
    _status = SessionStatus.unreachable;
    notifyListeners();
  }
}

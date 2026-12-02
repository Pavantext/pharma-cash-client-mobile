import 'package:flutter/foundation.dart';
import 'package:pharmacash_mobile/app/data/app_session.dart';
import 'package:pharmacash_mobile/models/customer.dart';

/// The signed-in customer and their wallet. The router listens to this.
class CustomerSession extends ChangeNotifier {
  // Restoring until the controller has checked for a saved session.
  SessionStatus _status = SessionStatus.restoring;
  CustomerMe? _me;

  SessionStatus get status => _status;
  CustomerMe? get me => _me;
  bool get isRestoring =>
      _status == SessionStatus.restoring ||
      _status == SessionStatus.unreachable;

  void signIn(CustomerMe me) {
    _me = me;
    _status = SessionStatus.signedIn;
    notifyListeners();
  }

  /// Fresh wallet data for the same session.
  void update(CustomerMe me) {
    if (_status != SessionStatus.signedIn || _me == me) return;
    _me = me;
    notifyListeners();
  }

  void signOut() {
    if (_status == SessionStatus.signedOut && _me == null) return;
    _me = null;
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

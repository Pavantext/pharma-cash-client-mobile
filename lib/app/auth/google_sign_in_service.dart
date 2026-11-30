import 'package:google_sign_in/google_sign_in.dart';
import 'package:pharmacash_mobile/api/api_config.dart';

/// Gets a Google ID token for `POST /auth/google` (google_sign_in 7.x).
class GoogleSignInService {
  bool _initialized = false;

  bool get isAvailable => ApiConfig.googleSignInEnabled;

  /// The ID token, or null if the user closed the Google sheet.
  Future<String?> obtainIdToken() async {
    final GoogleSignIn google = GoogleSignIn.instance;
    if (!_initialized) {
      await google.initialize(serverClientId: ApiConfig.googleServerClientId);
      _initialized = true;
    }
    try {
      final GoogleSignInAccount account = await google.authenticate();
      return account.authentication.idToken;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }
}

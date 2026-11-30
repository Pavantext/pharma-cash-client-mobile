import 'package:pharmacash_mobile/api/api_base.dart';
import 'package:pharmacash_mobile/api/api_config.dart';
import 'package:pharmacash_mobile/models/session_context.dart';

/// `/auth/*` in mobile mode: tokens travel in JSON bodies.
class AuthApi extends ApiBase {
  const AuthApi({required super.dio});

  Future<TokenResponse> login({
    required String phone,
    required String password,
    String? branchId,
  }) async => TokenResponse.fromJson(
    await postMap(
      Endpoints.login,
      skipRefresh: true,
      body: <String, dynamic>{
        'phone': phone,
        'password': password,
        'branch_id': ?branchId,
      },
    ),
  );

  Future<TokenResponse> loginWithGoogle({required String idToken}) async =>
      TokenResponse.fromJson(
        await postMap(
          Endpoints.google,
          skipRefresh: true,
          body: <String, dynamic>{'id_token': idToken},
        ),
      );

  Future<TokenResponse> refresh({required String refreshToken}) async =>
      TokenResponse.fromJson(
        await postMap(
          Endpoints.refresh,
          skipRefresh: true,
          body: <String, dynamic>{'refresh_token': refreshToken},
        ),
      );

  Future<void> logout({String? refreshToken}) => postVoid(
    Endpoints.logout,
    skipRefresh: true,
    body: <String, dynamic>{'refresh_token': refreshToken},
  );

  Future<void> logoutEverywhere() => postVoid(Endpoints.logoutAll);

  Future<SessionContext> me() async =>
      SessionContext.fromJson(await getMap(Endpoints.me));

  Future<SessionContext> selectBranch(String branchId) async =>
      SessionContext.fromJson(
        await postMap(
          Endpoints.selectBranch,
          body: <String, dynamic>{'branch_id': branchId},
        ),
      );

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => postVoid(
    Endpoints.changePassword,
    body: <String, dynamic>{
      'current_password': currentPassword,
      'new_password': newPassword,
    },
  );
}

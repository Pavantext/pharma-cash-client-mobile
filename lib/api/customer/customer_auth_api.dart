import 'package:pharmacash_mobile/api/api_base.dart';
import 'package:pharmacash_mobile/api/api_config.dart';
import 'package:pharmacash_mobile/models/customer.dart';

/// `/customer-auth/*` in mobile mode: tokens travel in JSON bodies.
class CustomerAuthApi extends ApiBase {
  const CustomerAuthApi({required super.dio});

  Future<CustomerAuthConfig> config() async =>
      CustomerAuthConfig.fromJson(await getMap(Endpoints.customerAuthConfig));

  Future<OtpStart> requestOtp({required String phone, String? locale}) async =>
      OtpStart.fromJson(
        await postMap(
          Endpoints.customerOtpRequest,
          skipRefresh: true,
          body: <String, dynamic>{'phone': phone, 'locale': ?locale},
        ),
      );

  Future<CustomerTokens> verifyOtp({
    required String challengeId,
    required String code,
    String? locale,
  }) async => CustomerTokens.fromJson(
    await postMap(
      Endpoints.customerOtpVerify,
      skipRefresh: true,
      body: <String, dynamic>{
        'challenge_id': challengeId,
        'code': code,
        'locale': ?locale,
      },
    ),
  );

  Future<CustomerTokens> activate({
    required String phone,
    required String code,
    required String pin,
    String? locale,
  }) async => CustomerTokens.fromJson(
    await postMap(
      Endpoints.customerActivate,
      skipRefresh: true,
      body: <String, dynamic>{
        'phone': phone,
        'code': code,
        'pin': pin,
        'locale': ?locale,
      },
    ),
  );

  Future<CustomerTokens> pinLogin({
    required String phone,
    required String pin,
  }) async => CustomerTokens.fromJson(
    await postMap(
      Endpoints.customerPinLogin,
      skipRefresh: true,
      body: <String, dynamic>{'phone': phone, 'pin': pin},
    ),
  );

  Future<CustomerTokens> refresh({required String refreshToken}) async =>
      CustomerTokens.fromJson(
        await postMap(
          Endpoints.customerRefresh,
          skipRefresh: true,
          body: <String, dynamic>{'refresh_token': refreshToken},
        ),
      );

  Future<void> logout({String? refreshToken}) => postVoid(
    Endpoints.customerLogout,
    skipRefresh: true,
    body: <String, dynamic>{'refresh_token': refreshToken},
  );
}

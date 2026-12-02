import 'package:dio/dio.dart';
import 'package:pharmacash_mobile/api/api_config.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/api/auth/token_refresher.dart';
import 'package:pharmacash_mobile/api/auth/token_store.dart';
import 'package:pharmacash_mobile/api/customer/customer_auth_api.dart';
import 'package:pharmacash_mobile/api/customer/customer_wallet_api.dart';
import 'package:pharmacash_mobile/api/interceptors/auth_interceptor.dart';
import 'package:pharmacash_mobile/models/customer.dart';

/// HTTP for the customer side of the app. Completely separate from the staff
/// client: its own [Dio], its own refresh token (stored under its own key) and
/// its own single-flight refresh, so the two sessions never mix.
class CustomerApiClient {
  CustomerApiClient({
    required RefreshTokenStore refreshTokenStore,
    String? baseUrl,
    HttpClientAdapter? adapter,
  }) : tokens = SessionTokens(store: refreshTokenStore) {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl ?? ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        contentType: Headers.jsonContentType,
        headers: <String, dynamic>{'X-Client-Type': 'mobile'},
      ),
    );
    if (adapter != null) dio.httpClientAdapter = adapter;

    auth = CustomerAuthApi(dio: dio);
    wallet = CustomerWalletApi(dio: dio);
    refresher = TokenRefresher<CustomerTokens>(_refreshTokens);
    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        tokens: tokens,
        refresh: refresher.refresh,
        onSessionEnded: () => onSessionEnded?.call(),
      ),
    );
  }

  late final Dio dio;
  late final CustomerAuthApi auth;
  late final CustomerWalletApi wallet;
  late final TokenRefresher<CustomerTokens> refresher;
  final SessionTokens tokens;

  /// Called with every new token pair (sign-in, refresh).
  void Function(CustomerTokens tokens)? onTokens;

  /// Called when the server says the session is over.
  void Function()? onSessionEnded;

  /// Stores a freshly issued token pair; the refresh token is persisted first,
  /// since the previous one is already dead.
  Future<CustomerTokens> adopt(CustomerTokens issued) async {
    await tokens.saveRaw(
      access: issued.accessToken,
      refresh: issued.refreshToken,
    );
    onTokens?.call(issued);
    return issued;
  }

  Future<CustomerTokens> _refreshTokens() async {
    final String? stored = await tokens.readRefreshToken();
    if (stored == null) {
      throw const ApiException(statusCode: 401, code: 'missing_refresh_token');
    }
    return adopt(await auth.refresh(refreshToken: stored));
  }
}

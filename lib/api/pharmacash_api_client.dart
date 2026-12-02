import 'package:dio/dio.dart';
import 'package:pharmacash_mobile/api/api_config.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/api/auth/auth_api.dart';
import 'package:pharmacash_mobile/api/auth/token_refresher.dart';
import 'package:pharmacash_mobile/api/auth/token_store.dart';
import 'package:pharmacash_mobile/api/branches/branches_api.dart';
import 'package:pharmacash_mobile/api/counter/counter_api.dart';
import 'package:pharmacash_mobile/api/interceptors/auth_interceptor.dart';
import 'package:pharmacash_mobile/api/money/money_api.dart';
import 'package:pharmacash_mobile/api/users/users_api.dart';
import 'package:pharmacash_mobile/models/session_context.dart';

typedef TokensListener = void Function(TokenResponse tokens);

/// Single entry point for HTTP: one [Dio] with auth handling, and the feature
/// APIs on top of it.
class PharmaCashApiClient {
  PharmaCashApiClient({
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
        // Mobile mode: the refresh token comes back in the JSON body.
        headers: <String, dynamic>{'X-Client-Type': 'mobile'},
      ),
    );
    if (adapter != null) dio.httpClientAdapter = adapter;

    auth = AuthApi(dio: dio);
    users = UsersApi(dio: dio);
    branches = BranchesApi(dio: dio);
    money = MoneyApi(dio: dio);
    counter = CounterApi(dio: dio);
    refresher = TokenRefresher<TokenResponse>(_refreshTokens);

    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        tokens: tokens,
        refresh: refresher.refresh,
        onSessionEnded: _handleSessionEnded,
      ),
    );
  }

  late final Dio dio;
  late final AuthApi auth;
  late final UsersApi users;
  late final BranchesApi branches;
  late final MoneyApi money;
  late final CounterApi counter;
  late final TokenRefresher<TokenResponse> refresher;
  final SessionTokens tokens;

  /// Called with every new token pair (login, Google, refresh).
  TokensListener? onTokens;

  /// Called when the server says the session is over.
  void Function()? onSessionEnded;

  /// Stores a freshly issued token pair. The refresh token is persisted
  /// before anything else, since the previous one is already dead.
  Future<TokenResponse> adopt(TokenResponse issued) async {
    await tokens.save(issued);
    onTokens?.call(issued);
    return issued;
  }

  Future<TokenResponse> _refreshTokens() async {
    final String? stored = await tokens.readRefreshToken();
    if (stored == null) {
      throw const ApiException(statusCode: 401, code: 'missing_refresh_token');
    }
    return adopt(await auth.refresh(refreshToken: stored));
  }

  void _handleSessionEnded() {
    onSessionEnded?.call();
  }
}

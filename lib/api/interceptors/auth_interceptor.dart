import 'package:dio/dio.dart';
import 'package:pharmacash_mobile/api/api_config.dart';
import 'package:pharmacash_mobile/api/auth/token_store.dart';

/// Adds the bearer token, and on an expired access token refreshes once
/// (single-flight) and replays the request. Any other 401 means the session is
/// really over (revoked, account turned off, refresh token reused).
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this._dio,
    required this._tokens,
    required this._refresh,
    required this._onSessionEnded,
  });

  static const Set<String> refreshableCodes = <String>{
    'token_expired',
    'invalid_token',
    'not_authenticated',
  };

  final Dio _dio;
  final SessionTokens _tokens;

  /// Single-flight refresh (a [TokenRefresher]) that stores the new tokens.
  final Future<void> Function() _refresh;
  final void Function() _onSessionEnded;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final String? token = _tokens.accessToken;
    if (token != null && options.extra[ApiRequestExtra.skipRefresh] != true) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final RequestOptions options = err.requestOptions;
    final Response<dynamic>? response = err.response;
    if (response?.statusCode != 401 ||
        options.extra[ApiRequestExtra.skipRefresh] == true) {
      return handler.next(err);
    }

    final String? code = _code(response?.data);
    if (options.extra[ApiRequestExtra.retried] == true ||
        !refreshableCodes.contains(code)) {
      _onSessionEnded();
      return handler.next(err);
    }

    final Object? sent = options.headers['Authorization'];
    final String? current = _tokens.accessToken;
    // If another request already refreshed while this one was in the air,
    // just replay it with the new token instead of refreshing again.
    if (current == null || sent == 'Bearer $current') {
      try {
        await _refresh();
      } on Exception {
        _onSessionEnded();
        return handler.next(err);
      }
    }

    options.extra[ApiRequestExtra.retried] = true;
    options.headers['Authorization'] = 'Bearer ${_tokens.accessToken}';
    try {
      final Response<dynamic> replay = await _dio.fetch<dynamic>(options);
      return handler.resolve(replay);
    } on DioException catch (retryError) {
      return handler.next(retryError);
    }
  }

  static String? _code(Object? data) {
    if (data is Map<String, dynamic>) return data['code'] as String?;
    return null;
  }
}

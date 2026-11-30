import 'package:dio/dio.dart';
import 'package:pharmacash_mobile/api/api_config.dart';
import 'package:pharmacash_mobile/api/api_exception.dart';
import 'package:pharmacash_mobile/models/json.dart';

/// Shared request helpers for the feature APIs: every Dio failure leaves here
/// as an [ApiException].
abstract class ApiBase {
  const ApiBase({required this.dio});

  final Dio dio;

  static final Options _noRefresh = Options(
    extra: <String, dynamic>{ApiRequestExtra.skipRefresh: true},
  );

  Future<JsonMap> getMap(String path, {Map<String, dynamic>? query}) =>
      _guard(() => dio.get<JsonMap>(path, queryParameters: query));

  Future<List<JsonMap>> getList(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    try {
      final Response<List<dynamic>> response = await dio.get<List<dynamic>>(
        path,
        queryParameters: query,
      );
      return (response.data ?? <dynamic>[]).cast<JsonMap>();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<JsonMap> postMap(
    String path, {
    Object? body,
    bool skipRefresh = false,
  }) => _guard(
    () => dio.post<JsonMap>(
      path,
      data: body,
      options: skipRefresh ? _noRefresh : null,
    ),
  );

  Future<void> postVoid(
    String path, {
    Object? body,
    bool skipRefresh = false,
  }) async {
    try {
      await dio.post<void>(
        path,
        data: body,
        options: skipRefresh ? _noRefresh : null,
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<JsonMap> patchMap(String path, {Object? body}) =>
      _guard(() => dio.patch<JsonMap>(path, data: body));

  Future<JsonMap> _guard(Future<Response<JsonMap>> Function() call) async {
    try {
      final Response<JsonMap> response = await call();
      return response.data ?? <String, dynamic>{};
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}

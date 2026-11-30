import 'package:dio/dio.dart';

/// A failed API call, normalised from the server's `{detail, code}` body.
///
/// [statusCode] is 0 for network failures (offline, DNS, connection refused)
/// and 408 for timeouts.
class ApiException implements Exception {
  const ApiException({
    required this.statusCode,
    this.code,
    this.detail,
    this.retryAfterSeconds,
  });

  factory ApiException.fromDio(DioException error) {
    final Response<dynamic>? response = error.response;
    if (response == null) {
      final bool timedOut =
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout;
      return ApiException(
        statusCode: timedOut ? 408 : 0,
        code: 'network',
        detail: error.message,
      );
    }
    final int status = response.statusCode ?? -1;
    String? code;
    String? detail;
    final Object? data = response.data;
    if (data is Map<String, dynamic>) {
      code = data['code'] as String?;
      final Object? rawDetail = data['detail'];
      if (rawDetail is String) {
        detail = rawDetail;
      } else if (rawDetail is List<dynamic>) {
        detail = rawDetail
            .whereType<Map<String, dynamic>>()
            .map((Map<String, dynamic> issue) => issue['msg'] as String? ?? '')
            .join(', ');
      }
    }
    if (code == null && status == 422) code = 'validation_error';
    return ApiException(
      statusCode: status,
      code: code,
      detail: detail,
      retryAfterSeconds: int.tryParse(
        response.headers.value('retry-after') ?? '',
      ),
    );
  }

  final int statusCode;
  final String? code;
  final String? detail;
  final int? retryAfterSeconds;

  bool get isNetwork =>
      statusCode == 0 || statusCode == 408 || code == 'network';

  @override
  String toString() => 'ApiException($statusCode, $code, $detail)';
}

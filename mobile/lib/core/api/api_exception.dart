import 'package:dio/dio.dart';

/// Maps backend `ApiResponse` envelope failures and Dio transport errors to a
/// single typed exception screens can catch.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.code,
    this.statusCode,
    this.details,
  });

  final String message;
  final String? code;
  final int? statusCode;
  final Map<String, Object?>? details;

  /// Translate a [DioException] into a user-friendly [ApiException].
  factory ApiException.fromDio(DioException e) {
    final Response<Object?>? response = e.response;
    if (response != null) {
      final Object? data = response.data;
      if (data is Map<String, Object?>) {
        // Backend envelope: { "success": false, "error": { "code": "...", "message": "..." } }
        final Object? error = data['error'];
        if (error is Map<String, Object?>) {
          return ApiException(
            message: (error['message'] as String?) ?? 'Request failed',
            code: error['code'] as String?,
            statusCode: response.statusCode,
            details: error,
          );
        }
        final Object? message = data['message'];
        if (message is String) {
          return ApiException(
            message: message,
            statusCode: response.statusCode,
          );
        }
      }
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return const ApiException(
          message: 'Connection timed out. Please try again.',
          code: 'TIMEOUT',
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          message: 'Unable to reach VastuSetu. Check your internet.',
          code: 'OFFLINE',
        );
      case DioExceptionType.cancel:
        return const ApiException(message: 'Request cancelled', code: 'CANCEL');
      case DioExceptionType.badCertificate:
        return const ApiException(
          message: 'Secure connection failed.',
          code: 'TLS',
        );
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        return ApiException(
          message: e.message ?? 'Something went wrong',
          statusCode: e.response?.statusCode,
        );
    }
  }

  @override
  String toString() =>
      'ApiException(${code ?? statusCode ?? '-'}: $message)';
}

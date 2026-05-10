/// Mirrors the backend `ApiResponse<T>` envelope used by all VastuSetu
/// gateways:
///
/// ```json
/// { "success": true, "data": { ... }, "error": null, "meta": { ... } }
/// ```
class ApiResponse<T> {
  const ApiResponse({
    required this.success,
    this.data,
    this.error,
    this.meta,
  });

  final bool success;
  final T? data;
  final ApiError? error;
  final Map<String, Object?>? meta;

  factory ApiResponse.fromJson(
    Map<String, Object?> json,
    T Function(Object? data) parse,
  ) {
    return ApiResponse<T>(
      success: (json['success'] as bool?) ?? false,
      data: json['data'] == null ? null : parse(json['data']),
      error: json['error'] is Map<String, Object?>
          ? ApiError.fromJson(json['error']! as Map<String, Object?>)
          : null,
      meta: json['meta'] is Map<String, Object?>
          ? json['meta']! as Map<String, Object?>
          : null,
    );
  }
}

class ApiError {
  const ApiError({required this.code, required this.message, this.details});

  final String code;
  final String message;
  final Map<String, Object?>? details;

  factory ApiError.fromJson(Map<String, Object?> json) {
    return ApiError(
      code: (json['code'] as String?) ?? 'UNKNOWN',
      message: (json['message'] as String?) ?? 'Something went wrong',
      details: json['details'] is Map<String, Object?>
          ? json['details']! as Map<String, Object?>
          : null,
    );
  }
}

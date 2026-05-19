/// Wrapper for all API responses.
///
/// Maps directly to the JSON structure:
/// ```json
/// { "success": true, "data": {...}, "error": null }
/// ```
class ApiResponse<T> {
  const ApiResponse({
    required this.success,
    this.data,
    this.error,
    this.statusCode,
  });

  final bool success;
  final T? data;
  final String? error;
  final int? statusCode;

  /// Creates a successful response wrapping [data].
  factory ApiResponse.ok(T data, {int? statusCode}) => ApiResponse(
        success: true,
        data: data,
        statusCode: statusCode,
      );

  /// Creates a failed response with an [error] message.
  factory ApiResponse.fail(String error, {int? statusCode}) => ApiResponse(
        success: false,
        error: error,
        statusCode: statusCode,
      );

  /// Transforms the [data] field using [mapper].
  ApiResponse<R> map<R>(R Function(T data) mapper) {
    return ApiResponse<R>(
      success: success,
      data: data != null ? mapper(data as T) : null,
      error: error,
      statusCode: statusCode,
    );
  }

  @override
  String toString() =>
      'ApiResponse(success: $success, data: $data, error: $error)';
}

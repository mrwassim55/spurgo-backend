import 'package:dio/dio.dart';

/// Wraps every API response into a typed result.
/// Controllers always receive [ApiResult] — they never catch exceptions directly.
class ApiResult<T> {
  final T? data;
  final String? error;
  final int? statusCode;

  const ApiResult._({this.data, this.error, this.statusCode});

  factory ApiResult.success(T data, {int? statusCode}) =>
      ApiResult._(data: data, statusCode: statusCode);

  factory ApiResult.failure(String message, {int? statusCode}) =>
      ApiResult._(error: message, statusCode: statusCode);

  bool get isSuccess => error == null;
  bool get isFailure => error != null;
}

/// Converts a [DioException] into a human-readable message.
String dioErrorMessage(DioException e) {
  if (e.response != null) {
    final data = e.response?.data;
    if (data is Map && data.containsKey('message')) {
      final msg = data['message'];
      // NestJS often returns message as a list of validation errors
      if (msg is List) return msg.join(', ');
      return msg.toString();
    }
    return 'Server error (${e.response?.statusCode})';
  }
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.receiveTimeout:
      return 'Connection timed out. Please check your internet.';
    case DioExceptionType.connectionError:
      return 'Unable to reach the server. Please check your internet.';
    default:
      return 'An unexpected error occurred.';
  }
}

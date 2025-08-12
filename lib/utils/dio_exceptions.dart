import 'package:dio/dio.dart';

class DioExceptions implements Exception {
  final String message;
  DioExceptions(this.message);

  @override
  String toString() => message;

  static DioExceptions fromDioError(DioError error) {
    switch (error.type) {
      case DioErrorType.cancel:
        return DioExceptions("Request to server was cancelled");
      case DioErrorType.connectionTimeout:
      case DioErrorType.sendTimeout:
      case DioErrorType.receiveTimeout:
        return DioExceptions("Connection timeout with API server");
      case DioErrorType.badResponse:
        final status = error.response?.statusCode ?? 0;
        final data = error.response?.data;
        final msg = data is Map && data['message'] != null
            ? data['message']
            : error.response?.statusMessage ?? 'Received invalid status: $status';
        return DioExceptions(msg.toString());
      case DioExceptionType.unknown:
      default:
        return DioExceptions("Unexpected error occurred");
    }
  }
}

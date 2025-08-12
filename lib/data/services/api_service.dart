import 'dart:async';
import 'package:dio/dio.dart';
import '../../config/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  late final Dio dio;

  ApiService._internal() {
    dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(milliseconds: dioTimeout),
      receiveTimeout: const Duration(milliseconds: dioTimeout),
      headers: {'Content-Type': 'application/json'},
    ));

    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) async {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      return handler.next(options);
    }, onError: (e, handler) {
      return handler.next(e);
    }));
  }

  static final ApiService _instance = ApiService._internal();

  factory ApiService() => _instance;

  Future<Response> get(String path, {Map<String, dynamic>? queryParams}) async {
    try {
      final res = await dio.get(path, queryParameters: queryParams);
      return res;
    } on DioException catch (e) {
      throw Exception(_handleError(e));
    }
  }

  Future<Response> post(String path, {Map<String, dynamic>? body}) async {
    try {
      final res = await dio.post(path, data: body);
      return res;
    } on DioException catch (e) {
      throw Exception(_handleError(e));
    }
  }

  String _handleError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout) {
      return "Connection timeout";
    } else if (e.type == DioExceptionType.receiveTimeout) {
      return "Receive timeout";
    } else if (e.response != null) {
      return "Error: ${e.response?.data}";
    } else {
      return "Unexpected error: ${e.message}";
    }
  }
}

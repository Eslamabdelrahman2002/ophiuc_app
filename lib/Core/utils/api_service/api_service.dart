import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../failure/server_failure.dart';

class ApiService {
  final Dio _dio;

  static const String _baseUrl = 'http://192.168.1.30:4000/';

  ApiService(this._dio) {
    _dio.options.baseUrl = _baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 30); // Connection timeout
    _dio.options.receiveTimeout = const Duration(seconds: 30); // Receive timeout
    _dio.options.sendTimeout = const Duration(seconds: 30);   // Send timeout

    // Add Dio interceptor for logging requests and responses in debug mode
    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseHeader: true,
        responseBody: true,
        error: true,
      ));
    }
  }


  Future<Map<String, dynamic>?> get(String path, {String? token}) async {
    try {
      final response = await _dio.get(
        path,
        options: token != null ? Options(headers: {'Authorization': 'Bearer $token'}) : null,
      );
      return response.data;
    } on DioException catch (e) {
      // Convert DioException to a custom ServerFailure
      throw ServerFailure.fromDioException(e);
    }
  }


  Future<Map<String, dynamic>?> post(String path,
      {required dynamic data, String? token}) async {
    try {
      final response = await _dio.post(
        path,
        data: data, // Dynamic data type to handle Map or FormData
        options: token != null ? Options(headers: {'Authorization': 'Bearer $token'}) : null,
      );
      return response.data;
    } on DioException catch (e) {
      // Convert DioException to a custom ServerFailure
      throw ServerFailure.fromDioException(e);
    }
  }


  Future<Map<String, dynamic>?> put(String path,
      {required dynamic data, String? token}) async {
    try {
      final response = await _dio.put(
        path,
        data: data, // Dynamic data type to handle Map or FormData
        options: token != null ? Options(headers: {'Authorization': 'Bearer $token'}) : null,
      );
      return response.data;
    } on DioException catch (e) {
      // Convert DioException to a custom ServerFailure
      throw ServerFailure.fromDioException(e);
    }
  }


  Future<Map<String, dynamic>?> patch(String path,
      {required dynamic data, String? token}) async {
    try {
      final response = await _dio.patch(
        path,
        data: data, // Dynamic data type to handle Map or FormData
        options: token != null ? Options(headers: {'Authorization': 'Bearer $token'}) : null,
      );
      return response.data;
    } on DioException catch (e) {
      // Convert DioException to a custom ServerFailure
      throw ServerFailure.fromDioException(e);
    }
  }
}

import 'dart:io';

import 'package:dio/dio.dart';
import 'failure.dart';

/// Represents a failure that originates from the server.
class ServerFailure extends Failure {
  const ServerFailure(String message) : super(message);

  /// Factory constructor to create a ServerFailure from a DioException.
  factory ServerFailure.fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return const ServerFailure('Connection timeout with API server');
      case DioExceptionType.sendTimeout:
        return const ServerFailure('Send timeout in connection with API server');
      case DioExceptionType.receiveTimeout:
        return const ServerFailure('Receive timeout in connection with API server');
      case DioExceptionType.badResponse:
      // Handle specific HTTP status codes
        return ServerFailure.fromResponse(e.response?.statusCode, e.response?.data);
      case DioExceptionType.cancel:
        return const ServerFailure('Request to API server was cancelled');
      case DioExceptionType.connectionError: // Dio's new type for no internet
        return const ServerFailure('No internet connection');
      case DioExceptionType.unknown:
      // Check for underlying SocketException (no internet)
        if (e.error is SocketException) {
          return const ServerFailure('No internet connection');
        }
        return const ServerFailure('Unexpected error occurred');
      default:
        return const ServerFailure('Unexpected error occurred');
    }
  }

  /// Factory constructor to create a ServerFailure from an HTTP response status code and data.
  factory ServerFailure.fromResponse(int? statusCode, dynamic response) {
    String message = 'Unknown error'; // Default message

    // Try to extract a specific error message from the response body
    if (response is Map<String, dynamic> && response.containsKey('message')) {
      message = response['message'].toString();
    } else if (response != null) {
      message = response.toString(); // Use the raw response if no 'message' field
    }

    switch (statusCode) {
      case 400:
        return ServerFailure(message.isNotEmpty ? message : 'Bad request');
      case 401:
        return ServerFailure(message.isNotEmpty ? message : 'Unauthorized');
      case 403:
        return ServerFailure(message.isNotEmpty ? message : 'Forbidden');
      case 404:
        return ServerFailure(message.isNotEmpty ? message : 'Not found');
      case 409: // Conflict
        return ServerFailure(message.isNotEmpty ? message : 'Conflict occurred');
      case 422: // Unprocessable Entity (validation errors)
        return ServerFailure(message.isNotEmpty ? message : 'Validation error');
      case 500:
        return ServerFailure(message.isNotEmpty ? message : 'Internal server error');
      case 502:
        return ServerFailure(message.isNotEmpty ? message : 'Bad Gateway');
      case 503:
        return ServerFailure(message.isNotEmpty ? message : 'Service Unavailable');
      default:
      // For other unhandled status codes
        return ServerFailure('Received status code: $statusCode - $message');
    }
  }
}

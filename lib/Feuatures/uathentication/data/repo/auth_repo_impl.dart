import 'package:dartz/dartz.dart';
import 'package:graduation_project/Core/utils/api_service/api_service.dart';
import 'package:graduation_project/Feuatures/uathentication/data/model/patient_model.dart'; // Still needed for parsing PatientModel in UI
import 'package:graduation_project/Feuatures/uathentication/data/repo/auth_repo.dart'; // This is the updated interface

import '../../../../Core/utils/failure/failure.dart';
import '../../../../Core/utils/failure/server_failure.dart';

class AuthRepoImpl implements AuthRepo {
  final ApiService apiService;

  AuthRepoImpl(this.apiService);

  @override
  Future<Either<Failure, Map<String, dynamic>>> login(String email, String password) async { // Changed return type
    try {
      final data = {
        'email': email,
        'password': password,
      };
      final response = await apiService.post('api/patient/login', data: data);

      // Check if response is not null and contains both 'patient' and 'token'
      if (response != null && response.containsKey('patient') && response.containsKey('token')) {
        // Return the entire response map on success
        return right(response);
      } else {
        // If response is null or missing expected keys, return a failure with a clear message
        final errorMessage = response?['message'] ?? 'Login failed: Invalid response format or missing data.';
        return left(ServerFailure(errorMessage));
      }
    } catch (e) {
      // Catch any DioExceptions or other unexpected errors
      if (e is ServerFailure) {
        return left(e);
      }
      return left(ServerFailure('An unexpected error occurred during login: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> signup(Map<String, dynamic> data) async { // Changed return type
    try {
      final response = await apiService.post('api/patient/signup', data: data);

      // Check if response is not null and contains both 'patient' and 'token'
      if (response != null && response.containsKey('patient') && response.containsKey('token')) {
        // Return the entire response map on success
        return right(response);
      } else {
        // If response is null or missing expected keys, return a failure with a clear message
        final errorMessage = response?['message'] ?? 'Signup failed: Invalid response format or missing data.';
        return left(ServerFailure(errorMessage));
      }
    } catch (e) {
      // Catch any DioExceptions or other unexpected errors
      if (e is ServerFailure) {
        return left(e);
      }
      return left(ServerFailure('An unexpected error occurred during signup: ${e.toString()}'));
    }
  }
}

import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import 'package:graduation_project/Feuatures/uathentication/data/model/patient_model.dart';
import 'package:graduation_project/Feuatures/profile/date/repo/profile_repo.dart';

import '../../../../Core/utils/api_service/api_service.dart';
import '../../../../Core/utils/failure/failure.dart';
import '../../../../Core/utils/failure/server_failure.dart';

/// Concrete implementation of [ProfileRepo] using ApiService for network calls.
class ProfileRepoImpl implements ProfileRepo {
  final ApiService apiService;

  ProfileRepoImpl(this.apiService);

  @override
  Future<Either<Failure, PatientModel>> fetchUserProfile(String userId, String token) async {
    try {
      // apiService.get expects a path relative to its base URL.
      // If base URL is 'http://10.0.2.2:4000/api/patient/', then '$userId' completes the URL to /api/patient/{userId}.
      final response = await apiService.get('api/patient/$userId', token: token); // Use '$userId' directly as the path

      if (response != null && response.containsKey('patient')) {
        final patientJson = response['patient'];
        if (patientJson is Map<String, dynamic>) {
          final patient = PatientModel.fromJson(patientJson);
          return right(patient);
        } else {
          return left(ServerFailure('Invalid patient data format in fetch response.'));
        }
      } else {
        // Handle cases where 'patient' key is missing or response is null
        final errorMessage = response?['message'] ?? 'Failed to fetch user profile: Invalid response format.';
        return left(ServerFailure(errorMessage));
      }
    } on DioException catch (e) {
      // Convert DioException to a custom ServerFailure
      return left(ServerFailure.fromDioException(e));
    } catch (e) {
      // Catch any other unexpected errors
      if (e is Failure) { // Check if it's already a custom Failure
        return left(e);
      }
      return left(ServerFailure('An unexpected error occurred during profile fetch: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, PatientModel>> updateUserProfile(String userId, Map<String, dynamic> data, String token, {File? imageFile}) async {
    try {
      // If an imageFile is provided, it should be handled by a separate upload method
      // or by converting it to FormData here if the API expects it in the PUT request.
      // Assuming the backend handles image upload separately or expects a URL in 'data'.
      // If the API expects FormData for image, you'd need to adjust this.
      // For now, this method sends 'data' as a JSON payload.

      final response = await apiService.put('api/patient/$userId', data: data, token: token);

      if (response != null && response.containsKey('patient')) {
        final patientJson = response['patient'];
        if (patientJson is Map<String, dynamic>) {
          final patient = PatientModel.fromJson(patientJson);
          return right(patient);
        } else {
          return left(ServerFailure('Invalid patient data format in update response.'));
        }
      } else {
        final errorMessage = response?['message'] ?? 'Failed to update user profile: Invalid response format.';
        return left(ServerFailure(errorMessage));
      }
    } on DioException catch (e) {
      return left(ServerFailure.fromDioException(e));
    } catch (e) {
      if (e is Failure) {
        return left(e);
      }
      return left(ServerFailure('An unexpected error occurred during profile update: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, String>> uploadProfileImage(String userId, File imageFile, String token) async {
    try {
      String fileName = imageFile.path.split('/').last;

      // Prepare FormData for image upload
      FormData formData = FormData.fromMap({
        "img": await MultipartFile.fromFile(imageFile.path, filename: fileName),
      });

      // Send the PUT request to the image upload endpoint
      final response = await apiService.put(
        '$userId/image', // Assuming this is the correct endpoint for image upload
        data: formData,
        token: token,
      );

      if (response != null && response.containsKey('patient')) {
        final patientJson = response['patient'];
        if (patientJson is Map<String, dynamic> && patientJson.containsKey('img')) {
          // Extract the image URL from the returned patient model
          final imageUrl = PatientModel.fromJson(patientJson).img!;
          return right(imageUrl);
        } else {
          return left(ServerFailure('Image upload successful, but missing "img" URL in patient data.'));
        }
      } else if (response != null && response.containsKey('imageUrl')) {
        // Fallback for APIs that might return the URL directly under 'imageUrl'
        final imageUrl = response['imageUrl'] as String;
        return right(imageUrl);
      } else {
        final errorMessage = response?['message'] ?? 'Failed to upload image: Invalid response format.';
        return left(ServerFailure(errorMessage));
      }
    } on DioException catch (e) {
      return left(ServerFailure.fromDioException(e));
    } catch (e) {
      if (e is Failure) {
        return left(e);
      }
      return left(ServerFailure('An unexpected error occurred during image upload: ${e.toString()}'));
    }
  }
}

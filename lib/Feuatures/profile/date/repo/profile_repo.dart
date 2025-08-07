// lib/Feuatures/profile/date/repo/profile_repo.dart
import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:graduation_project/Core/utils/failure/failure.dart';
import 'package:graduation_project/Feuatures/uathentication/data/model/patient_model.dart';

/// Abstract class defining the contract for profile-related data operations.
abstract class ProfileRepo {
  /// Fetches the patient profile data.
  /// Expects a userId string to form the API path /api/patient/{userId}.
  /// Returns [PatientModel] on success or [Failure] on error.
  Future<Either<Failure, PatientModel>> fetchUserProfile(String userId, String token);

  /// Updates the patient profile data, optionally including an image file.
  /// Returns [PatientModel] on success or [Failure] on error.
  // Re-added 'token' parameter as it's required by the backend
  Future<Either<Failure, PatientModel>> updateUserProfile(String userId, Map<String, dynamic> data, String token, {File? imageFile});

/// Uploads a profile image for a specific user.
/// Returns the URL of the uploaded image on success or [Failure] on error.
/// The returned String is expected to be the full, accessible URL of the image.
// Kept commented out as it's handled by updateUserProfile
// Future<Either<Failure, String>> uploadProfileImage(String userId, File imageFile, String token);
}
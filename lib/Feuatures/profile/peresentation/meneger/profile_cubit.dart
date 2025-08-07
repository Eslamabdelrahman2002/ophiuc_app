// lib/Feuatures/profile/peresentation/meneger/profile_cubit.dart
import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:graduation_project/Feuatures/profile/peresentation/meneger/profile_state.dart';
import 'package:meta/meta.dart';

import 'package:graduation_project/Feuatures/uathentication/data/model/patient_model.dart';
import '../../../../Core/services/auth_preferences_service.dart';
import '../../date/repo/profile_repo.dart';

/// Cubit responsible for managing profile-related states and operations.
class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepo profileRepo;

  ProfileCubit(this.profileRepo) : super(ProfileInitial());

  PatientModel? _currentUserProfile;

  PatientModel? get currentUserProfile => _currentUserProfile;

  Future<void> fetchUserProfile() async {
    emit(ProfileLoading());
    try {
      final userSession = await AuthPreferencesService.getUserSession();
      final userId = userSession['userId'] as String?;
      final token = userSession['token'] as String?;

      if (userId == null || token == null) {
        emit(ProfileFailure('User not logged in or session expired.'));
        return;
      }

      final result = await profileRepo.fetchUserProfile(userId, token);

      result.fold(
            (failure) => emit(ProfileFailure(failure.message)),
            (patient) {
          _currentUserProfile = patient;
          emit(ProfileLoaded(patient));
        },
      );
    } catch (e) {
      emit(ProfileFailure('Failed to fetch profile: ${e.toString()}'));
    }
  }

  Future<void> updateUserProfile(Map<String, dynamic> data, {File? imageFile}) async {
    emit(ProfileUpdating());
    try {
      final userSession = await AuthPreferencesService.getUserSession();
      final userId = userSession['userId'] as String?;
      // Re-added token retrieval/passing as it's required by the backend
      final token = userSession['token'] as String?;

      if (userId == null || token == null) { // Check for both userId and token
        emit(ProfileFailure('User not logged in or session expired.'));
        return;
      }

      print('ProfileCubit: Attempting to update user profile data and potentially image with token...');
      // Re-added token parameter
      final result = await profileRepo.updateUserProfile(userId!, data, token!, imageFile: imageFile);

      result.fold(
            (failure) {
          print('ProfileCubit: Profile update failed: ${failure.message}');
          emit(ProfileFailure(failure.message));
        },
            (updatedPatient) {
          print('ProfileCubit: Profile updated successfully.');
          _currentUserProfile = updatedPatient;
          emit(ProfileUpdated(updatedPatient));
        },
      );
    } catch (e) {
      print('ProfileCubit: Unexpected error during profile update: ${e.toString()}');
      emit(ProfileFailure('Failed to update profile: ${e.toString()}'));
    }
  }

  void updateLocalProfile(PatientModel newProfile) {
    _currentUserProfile = newProfile;
    emit(ProfileLoaded(newProfile));
  }

  Future<void> logout() async {
    await AuthPreferencesService.clearUserSession();
    _currentUserProfile = null;
    emit(ProfileInitial());
  }
}
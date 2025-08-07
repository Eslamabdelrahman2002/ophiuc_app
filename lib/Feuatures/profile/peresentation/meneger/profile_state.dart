import 'package:flutter/material.dart'; // Needed for @immutable annotation

import '../../../uathentication/data/model/patient_model.dart'; // PatientModel

/// Base abstract class for all Profile states.
@immutable
abstract class ProfileState {}

/// Initial state of the profile cubit.
class ProfileInitial extends ProfileState {}

/// State indicating that profile data is currently being loaded.
class ProfileLoading extends ProfileState {}

/// State indicating that profile data has been successfully loaded.
class ProfileLoaded extends ProfileState {
  final PatientModel patient;
  ProfileLoaded(this.patient);
}

/// State indicating that profile data is currently being updated.
class ProfileUpdating extends ProfileState {}

/// State indicating that profile data has been successfully updated.
class ProfileUpdated extends ProfileState {
  final PatientModel patient;
  ProfileUpdated(this.patient);
}

/// State indicating that an operation related to the profile failed.
class ProfileFailure extends ProfileState {
  final String message;
  ProfileFailure(this.message);
}
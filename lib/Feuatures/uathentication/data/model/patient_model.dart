// patient_model.dart
import 'package:flutter/foundation.dart';

class PatientModel {
  final int? id;
  final String firstName;
  final String lastName;
  final String email;
  final String? phoneNumber;
  final String? medicalHistory;
  final int? age;
  final double height;
  final double weight;
  final String gender;
  final int? doctorId; // Changed from DoctorDoctorId to doctorId
  final String? img;
  final String? token;

  PatientModel({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phoneNumber,
    this.medicalHistory,
    this.age,
    required this.height,
    required this.weight,
    required this.gender,
    this.doctorId, // Changed here
    this.img,
    this.token,
  });

  /// Factory constructor to create a PatientModel from a JSON map.
  factory PatientModel.fromJson(Map<String, dynamic> json) {
    // Helper function to get value by trying both camelCase and snake_case keys
    T? _getValue<T>(Map<String, dynamic> json, String camelCaseKey, String snakeCaseKey) {
      if (json.containsKey(camelCaseKey)) {
        return json[camelCaseKey] as T?;
      } else if (json.containsKey(snakeCaseKey)) {
        return json[snakeCaseKey] as T?;
      }
      return null;
    }

    // Define your API root URL here. This should be the base URL
    // where your backend serves static files (e.g., 'http://192.168.1.16:4000').
    // Do NOT include '/api/patient/' or '/uploads/'.
    const String apiRootUrl = 'http://192.168.1.16:4000'; // Updated to match your backend IP

    String? rawImgPath = _getValue<String>(json, 'img', 'img'); // Get the raw image path from JSON
    String? fullImgUrl;
    if (rawImgPath != null && rawImgPath.isNotEmpty) {
      // Prepend the base URL to the image path if it's a relative path.
      // This creates a full, displayable URL for NetworkImage.
      if (!rawImgPath.startsWith('http://') && !rawImgPath.startsWith('https://')) {
        fullImgUrl = '$apiRootUrl$rawImgPath';
      } else {
        fullImgUrl = rawImgPath; // It's already a full URL
      }
    }

    return PatientModel(
      // Use helper to try both camelCase (from profile fetch) and snake_case (from login/signup)
      id: _getValue<int>(json, 'patientId', 'patient_id'),
      firstName: _getValue<String>(json, 'firstName', 'first_name') ?? '',
      lastName: _getValue<String>(json, 'lastName', 'last_name') ?? '',
      email: _getValue<String>(json, 'email', 'email') ?? '',
      phoneNumber: _getValue<String>(json, 'phoneNumber', 'phone_number'),
      medicalHistory: _getValue<String>(json, 'medicalHistory', 'medical_history'),
      age: _getValue<int>(json, 'age', 'age'),
      height: (_getValue<num>(json, 'height', 'height'))?.toDouble() ?? 0.0,
      weight: (_getValue<num>(json, 'weight', 'weight'))?.toDouble() ?? 0.0,
      gender: _getValue<String>(json, 'gender', 'gender') ?? '',
      doctorId: _getValue<int>(json, 'doctorId', 'doctorId'), // Changed key to 'doctorId' for consistency
      img: fullImgUrl, // Store the full URL for display
      token: _getValue<String>(json, 'token', 'token'),
    );
  }

  /// Converts the PatientModel instance to a JSON map.
  /// When sending the image back to the backend, we typically send the relative path.
  @override // Add override for clarity if extending another class
  Map<String, dynamic> toJson() {
    String? relativeImgPath;
    // If the 'img' field is a full URL from our API, convert it back to a relative path
    // before sending to the backend. This assumes your backend expects relative paths.
    if (img != null && img!.startsWith('http://192.168.1.16:4000')) { // Updated for consistency
      relativeImgPath = img!.substring('http://192.168.1.16:4000'.length); // Updated for consistency
    } else {
      relativeImgPath = img; // Already relative or null
    }

    return {
      if (id != null) 'patientId': id, // Using camelCase for sending data
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phoneNumber': phoneNumber,
      'medicalHistory': medicalHistory,
      'age': age,
      'height': height,
      'weight': weight,
      'gender': gender,
      if (doctorId != null) 'doctorId': doctorId, // Changed key to 'doctorId'
      'img': relativeImgPath, // Send relative path for updates
      if (token != null) 'token': token,
    };
  }

  /// Creates a new PatientModel instance with updated values.
  PatientModel copyWith({
    int? id,
    String? firstName,
    String? lastName,
    String? email,
    String? phoneNumber,
    String? medicalHistory,
    int? age,
    double? height,
    double? weight,
    String? gender,
    int? doctorId, // Parameter name corrected
    String? img,
    String? token,
  }) {
    return PatientModel(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      medicalHistory: medicalHistory ?? this.medicalHistory,
      age: age ?? this.age,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      gender: gender ?? this.gender,
      doctorId: doctorId ?? this.doctorId, // Assignment corrected
      img: img ?? this.img,
      token: token ?? this.token,
    );
  }
}
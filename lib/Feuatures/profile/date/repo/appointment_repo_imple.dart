// lib/Feuatures/profile/date/repo/appointment_repo_imple.dart
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../Core/utils/api_service/api_service.dart';
import '../../../../Core/utils/failure/server_failure.dart';
import '../models/appointment_model.dart';
import 'appointment_repo.dart';

class AppointmentRepoImpl implements AppointmentRepo {
  final ApiService apiService;

  AppointmentRepoImpl(this.apiService);

  // This method will now fetch ALL appointments and then filter
  @override
  Future<Either<ServerFailure, List<AppointmentModel>>> fetchMyAppointments({required String token}) async {
    try {
      final response = await apiService.get(
        'api/appointment', // Use the single endpoint from Postman
        token: token,
      );

      if (response == null || !response.containsKey('data') || !response['data'].containsKey('appointments')) {
        return left(ServerFailure('Invalid response format for appointments.'));
      }

      final List<AppointmentModel> allAppointments = (response['data']['appointments'] as List)
          .map((e) => AppointmentModel.fromJson(e as Map<String, dynamic>))
          .toList();

      // Filter upcoming appointments
      final List<AppointmentModel> upcomingAppointments = allAppointments.where((appointment) {
        return appointment.appointmentDateTime.isAfter(DateTime.now());
      }).toList();

      return right(upcomingAppointments); // Return only upcoming for this method
    } on DioException catch (e) {
      return left(ServerFailure.fromDioException(e));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }

  // This method will also fetch ALL appointments and then filter for past
  @override
  Future<Either<ServerFailure, List<AppointmentModel>>> fetchPastAppointments({required String token}) async {
    try {
      final response = await apiService.get(
        '/api/appointment', // Use the single endpoint from Postman
        token: token,
      );

      if (response == null || !response.containsKey('data') || !response['data'].containsKey('appointments')) {
        return left(ServerFailure('Invalid response format for past appointments.'));
      }

      final List<AppointmentModel> allAppointments = (response['data']['appointments'] as List)
          .map((e) => AppointmentModel.fromJson(e as Map<String, dynamic>))
          .toList();

      // Filter past appointments
      final List<AppointmentModel> pastAppointments = allAppointments.where((appointment) {
        return appointment.appointmentDateTime.isBefore(DateTime.now());
      }).toList();

      return right(pastAppointments); // Return only past for this method
    } on DioException catch (e) {
      return left(ServerFailure.fromDioException(e));
    } catch (e) {
      return left(ServerFailure(e.toString()));
    }
  }
}
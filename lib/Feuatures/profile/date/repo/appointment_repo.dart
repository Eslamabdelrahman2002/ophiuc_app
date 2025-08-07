// lib/Feuatures/profile/date/repo/appointment_repo.dart
import 'package:dartz/dartz.dart';
import '../../../../Core/utils/failure/server_failure.dart';
import '../models/appointment_model.dart';

abstract class AppointmentRepo {
  Future<Either<ServerFailure, List<AppointmentModel>>> fetchMyAppointments({required String token});
  Future<Either<ServerFailure, List<AppointmentModel>>> fetchPastAppointments({required String token});
}
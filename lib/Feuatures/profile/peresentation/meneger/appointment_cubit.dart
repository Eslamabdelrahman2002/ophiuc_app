// lib/Feuatures/profile/peresentation/meneger/appointment_cubit.dart
import 'package:bloc/bloc.dart';

import '../../date/repo/appointment_repo.dart';
import 'appointment_state.dart';

class AppointmentCubit extends Cubit<AppointmentState> {
  final AppointmentRepo appointmentRepo;

  AppointmentCubit(this.appointmentRepo) : super(AppointmentInitial());

  Future<void> fetchMyAppointments({required String token}) async {
    emit(AppointmentLoading());

    // Both will now call the same API endpoint internally in the repo
    final upcomingResult = await appointmentRepo.fetchMyAppointments(token: token);
    final pastResult = await appointmentRepo.fetchPastAppointments(token: token);

    upcomingResult.fold(
          (failure) => emit(AppointmentFailure(failure.errorMessage)),
          (upcomingAppointments) {
        pastResult.fold(
              (failure) => emit(AppointmentFailure(failure.errorMessage)),
              (pastAppointments) {
            emit(AppointmentSuccess(upcomingAppointments, pastAppointments));
          },
        );
      },
    );
  }
}
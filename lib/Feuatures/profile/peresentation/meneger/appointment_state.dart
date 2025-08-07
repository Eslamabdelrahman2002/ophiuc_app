// lib/Feuatures/profile/peresentation/meneger/appointment_state.dart
import 'package:equatable/equatable.dart';
import '../../date/models/appointment_model.dart';

abstract class AppointmentState extends Equatable {
  const AppointmentState();

  @override
  List<Object> get props => [];
}

class AppointmentInitial extends AppointmentState {}

class AppointmentLoading extends AppointmentState {}

class AppointmentSuccess extends AppointmentState {
  final List<AppointmentModel> upcomingAppointments;
  final List<AppointmentModel> pastAppointments; // Added

  const AppointmentSuccess(this.upcomingAppointments, this.pastAppointments); // Updated constructor

  @override
  List<Object> get props => [upcomingAppointments, pastAppointments];
}

class AppointmentFailure extends AppointmentState {
  final String errMessage;

  const AppointmentFailure(this.errMessage);

  @override
  List<Object> get props => [errMessage];
}
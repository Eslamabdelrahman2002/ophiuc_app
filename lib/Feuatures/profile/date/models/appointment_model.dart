// lib/Feuatures/profile/date/models/appointment_model.dart
class AppointmentModel {
  final String doctorName;
  final String doctorSpecialty;
  final DateTime appointmentDateTime;

  AppointmentModel({
    required this.doctorName,
    required this.doctorSpecialty,
    required this.appointmentDateTime,

  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    // Combine date and time strings from API into a single DateTime object
    // Example: "2025-07-05" and "15:00" -> "2025-07-05 15:00"
    final String dateString = json['date'] as String;
    final String timeString = json['time'] as String;
    final String dateTimeCombined = '$dateString $timeString';

    return AppointmentModel(
      doctorName: json['doctorName'] as String,
      doctorSpecialty: json['specialization'] as String,
      appointmentDateTime: DateTime.parse(dateTimeCombined),

    );
  }
}
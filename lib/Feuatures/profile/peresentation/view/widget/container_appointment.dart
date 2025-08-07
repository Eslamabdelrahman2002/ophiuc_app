import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../date/models/appointment_model.dart';

class ContainerAppointment extends StatelessWidget {
  final AppointmentModel appointment;

  const ContainerAppointment({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(.1),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          // Doctor Image - Using a placeholder for now
          // You might want to fetch the doctor's image based on doctorId from your API
          // Ensure 'assets/images/doctor_image.png' exists in your pubspec.yaml and project assets
          Image.asset(
            "assets/images/doctor_image.png", // Ensure this asset exists or use NetworkImage
            height: 120,
            width: 40,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(Icons.person, size: 60, color: Colors.white54); // Fallback icon
            },
          ),
          const SizedBox(width: 15),
          Expanded( // Use Expanded to allow text to take available space
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Dr.${appointment.doctorName}",
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w400,
                    fontSize: 16,
                    color: Colors.white, // Ensure text is visible on dark background
                  ),
                ),
                Text(
                  appointment.doctorSpecialty,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w400,
                    fontSize: 13,
                    color: Colors.white70, // Slightly subdued color
                  ),
                ),
                const SizedBox(height: 25),
                Row(
                  children: [
                    const FaIcon(FontAwesomeIcons.clock, size: 17, color: Colors.white54),
                    const SizedBox(width: 4),
                    Text(
                      "${appointment.appointmentDateTime.hour}:${appointment.appointmentDateTime.minute.toString().padLeft(2, '0')} ${appointment.appointmentDateTime.hour < 12 ? 'AM' : 'PM'}",
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 40),
                    const FaIcon(FontAwesomeIcons.calendarDays, size: 17, color: Colors.white54),
                    const SizedBox(width: 4),
                    Text(
                      "${appointment.appointmentDateTime.day}/${appointment.appointmentDateTime.month}/${appointment.appointmentDateTime.year}",
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),

              ],
            ),
          ),
        ],
      ),
    );
  }
}

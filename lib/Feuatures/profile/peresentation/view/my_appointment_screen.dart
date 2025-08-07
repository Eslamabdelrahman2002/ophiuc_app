import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:graduation_project/Feuatures/profile/peresentation/view/widget/app_bar_appointment.dart';
import 'package:graduation_project/Feuatures/profile/peresentation/view/widget/container_appointment.dart';
import '../../../../Core/utils/assets_images.dart';
import '../../../../Core/services/auth_preferences_service.dart';
import '../meneger/appointment_cubit.dart';
import '../meneger/appointment_state.dart';

class MyAppointmentScreen extends StatefulWidget {
  const MyAppointmentScreen({super.key});

  @override
  State<MyAppointmentScreen> createState() => _MyAppointmentScreenState();
}

class _MyAppointmentScreenState extends State<MyAppointmentScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch appointments when the widget initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchAppointmentsWithTokenCheck();
    });
  }

  Future<void> _fetchAppointmentsWithTokenCheck() async {
    final String? token = await AuthPreferencesService.getUserToken();
    if (token != null) {
      // Trigger the cubit to fetch appointments.
      // The cubit will now internally handle fetching from the single API endpoint
      // and then filtering into upcoming and past lists before emitting AppointmentSuccess.
      context.read<AppointmentCubit>().fetchMyAppointments(token: token);
    } else {
      // Handle case where token is not available (e.g., user not logged in)
      // This will display an error message to the user.
      context.read<AppointmentCubit>().emit(AppointmentFailure('Authentication required. Please log in.'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        width: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(Assets.background),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppBarAppointment(),
              const SizedBox(height: 45),
              // BlocBuilder for Upcoming Appointments
              BlocBuilder<AppointmentCubit, AppointmentState>(
                builder: (context, state) {
                  if (state is AppointmentLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is AppointmentSuccess) {
                    // Display Upcoming Appointments
                    if (state.upcomingAppointments.isNotEmpty) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Upcoming Appointment",
                            style: GoogleFonts.rubik(
                              fontSize: 20,
                              fontWeight: FontWeight.w400,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 25),
                          // Display the last upcoming appointment.
                          ContainerAppointment(appointment: state.upcomingAppointments.last),
                          const SizedBox(height: 35),
                        ],
                      );
                    } else {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20.0),
                        child: Text(
                          "No Upcoming Appointments",
                          style: GoogleFonts.rubik(
                            fontSize: 18,
                            fontWeight: FontWeight.w400,
                            color: Colors.white70,
                          ),
                        ),
                      );
                    }
                  } else if (state is AppointmentFailure) {
                    return Center(
                      child: Text(
                        state.errMessage,
                        style: const TextStyle(color: Colors.red, fontSize: 16),
                      ),
                    );
                  }
                  // Default case for initial or other states (e.g., if Cubit hasn't emitted anything yet)
                  return const SizedBox.shrink();
                },
              ),
              // Title for Past Appointments
              Text(
                "Past Appointment",
                style: GoogleFonts.rubik(
                  fontSize: 20,
                  fontWeight: FontWeight.w400,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 25),
              // BlocBuilder for Past Appointments
              Expanded( // Use Expanded to allow the ListView to take remaining space
                child:
                BlocBuilder<AppointmentCubit, AppointmentState>(
                  builder: (context, state) {
                    if (state is AppointmentLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is AppointmentSuccess) {
                      if (state.pastAppointments.isNotEmpty) {
                        return ListView.separated(
                          itemBuilder: (context, index) => ContainerAppointment(
                            appointment: state.pastAppointments[index],
                          ),
                          separatorBuilder: (context, index) => const SizedBox(height: 35),
                          itemCount: state.pastAppointments.length,
                        );
                      } else {
                        return Center(
                          child: Text(
                            "No Past Appointments",
                            style: GoogleFonts.rubik(
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              color: Colors.white70,
                            ),
                          ),
                        );
                      }
                    } else if (state is AppointmentFailure) {
                      return Center(
                        child: Text(
                          state.errMessage,
                          style: const TextStyle(color: Colors.red, fontSize: 16),
                        ),
                      );
                    }
                    // Default case for initial or other states
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
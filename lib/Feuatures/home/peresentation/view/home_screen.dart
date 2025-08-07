import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:graduation_project/Feuatures/report/peresentaion/view/repot_screen.dart';

import '../../../../Core/utils/api_service/socket_service.dart';
import '../../../../Core/utils/assets_images.dart';
import '../../../../Core/utils/service_locator.dart'; // Import service_locator
// Import SocketService
import '../../../../Core/utils/service_locator/service_locator.dart';
import '../../../chat/presentation/view/chat_screen.dart';
import '../../../profile/peresentation/meneger/profile_cubit.dart';
import '../../../profile/peresentation/meneger/profile_state.dart';
import '../../../profile/peresentation/view/profile_screen.dart';
import '../../../scan/view/scan_screen.dart';
import '../../../stats/peresentation/view/states_screen.dart';
import 'home_body.dart';
import 'package:graduation_project/Feuatures/uathentication/data/model/patient_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;
  late SocketService _socketService; // Declare SocketService instance

  @override
  void initState() {
    super.initState();
    // Fetch user profile when the widget initializes
    context.read<ProfileCubit>().fetchUserProfile();

    // Get SocketService instance from GetIt and connect
    _socketService = getIt.get<SocketService>();
    _socketService.connect(); // Establish socket connection
  }

  @override
  void dispose() {
    _socketService.disconnect(); // Disconnect socket when HomeScreen is disposed
    _socketService.dispose(); // Dispose the socket service
    super.dispose();
  }

  void navigation(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(Assets.background),
          fit: BoxFit.cover,
        ),
      ),
      child: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          PatientModel? patient;

          if (state is ProfileLoaded) {
            patient = state.patient;
          } else if (state is ProfileUpdated) {
            patient = state.patient;
          } else if (state is ProfileUpdating) {
            patient = context.read<ProfileCubit>().currentUserProfile;
          }

          if (state is ProfileLoading || patient == null) {
            return const Scaffold(
              backgroundColor: Colors.transparent,
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (state is ProfileFailure) {
            return Scaffold(
              backgroundColor: Colors.transparent,
              body: Center(
                child: Text(
                  'Error loading profile: ${state.message}',
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final List<Widget> pages = [
            HomeBody(patient: patient, socketService: _socketService), // Pass socketService
            ChatScreen(userName: patient.firstName),
            ScanScreen(),
            const StatesScreen(),
            const ProfileScreen(),
          ];

          return Scaffold(
            backgroundColor: Colors.transparent,
            body: pages[selectedIndex],
            floatingActionButton: selectedIndex == 1
                ? null
                : FloatingActionButton(
              onPressed: () {
                Get.to(() => const ReportScreen());
              },
              backgroundColor: const Color(0xFF3BBA8A),
              child: const Icon(Icons.bar_chart, color: Colors.white),
              tooltip: 'View Reports',
            ),
            floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
            bottomNavigationBar: SizedBox(
              height: 120,
              child: BottomAppBar(
                color: Colors.transparent,
                elevation: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    navItem(Icons.home, 'Home', 0),
                    navItem(Icons.chat, 'Chat', 1),
                    Container(
                      height: 70,
                      decoration: BoxDecoration(
                        color: const Color(0xFF3BBA8A).withOpacity(.7),
                        borderRadius: BorderRadius.circular(70),
                      ),
                      padding: const EdgeInsets.all(10),
                      child: IconButton(
                        icon: const Icon(Icons.qr_code_scanner, size: 30),
                        onPressed: () => navigation(2),
                      ),
                    ),
                    navItem(Icons.bar_chart, 'Stats', 3),
                    navItem(Icons.person_outline_outlined, 'Profile', 4),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget navItem(IconData icon, String label, int index) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Icon(icon),
          color: selectedIndex == index ? Colors.green : Colors.white,
          onPressed: () => navigation(index),
        ),
        Text(
          label,
          style: TextStyle(
            color: selectedIndex == index ? Colors.green : Colors.white,
          ),
        ),
      ],
    );
  }
}

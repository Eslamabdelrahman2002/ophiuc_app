import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // Import flutter_bloc
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart'; // Assuming GetX is used for navigation

import 'package:graduation_project/Feuatures/uathentication/data/model/patient_model.dart'; // PatientModel for direct use

// Import your custom widgets for the profile body
import 'package:graduation_project/Feuatures/profile/peresentation/view/widget/first_container.dart';
import 'package:graduation_project/Feuatures/profile/peresentation/view/widget/fourth_container.dart';
import 'package:graduation_project/Feuatures/profile/peresentation/view/widget/second_container.dart';
import 'package:graduation_project/Feuatures/profile/peresentation/view/widget/third_container.dart';
import '../../../../Core/utils/assets_images.dart'; // For background image asset
import '../meneger/profile_cubit.dart'; // Profile Cubit
import '../meneger/profile_state.dart'; // Profile States
import 'edit_profile.dart'; // EditProfileScreen

/// Widget representing the main body of the user profile screen.
class ProfileBody extends StatefulWidget {
  const ProfileBody({super.key});

  @override
  State<ProfileBody> createState() => _ProfileBodyState();
}

class _ProfileBodyState extends State<ProfileBody> {
  // Flag to prevent multiple loading dialogs
  bool _isDialogShowing = false;

  @override
  void initState() {
    super.initState();
    // Fetch profile data only if the cubit is in its initial state
    // This prevents re-fetching every time the widget rebuilds
    final cubit = context.read<ProfileCubit>();
    if (cubit.state is ProfileInitial) {
      cubit.fetchUserProfile();
    }
  }

  // This method can be called to explicitly refresh data,
  // for example, after returning from EditProfileScreen.
  Future<void> _refreshProfileData() async {
    final cubit = context.read<ProfileCubit>();
    // Only fetch if not already loading or updating to prevent re-triggering
    if (cubit.state is! ProfileLoading && cubit.state is! ProfileUpdating) {
      cubit.fetchUserProfile();
    }
  }

  // Centralized dialog management functions
  void _showLoadingDialog() {
    if (!_isDialogShowing) {
      _isDialogShowing = true;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator(color: Colors.white)),
      ).then((_) {
        // Ensure the flag is reset even if dialog is popped by system (e.g., back button)
        _isDialogShowing = false;
      });
    }
  }

  void _hideLoadingDialog() {
    if (_isDialogShowing && Navigator.of(context, rootNavigator: true).canPop()) {
      Navigator.of(context, rootNavigator: true).pop();
      _isDialogShowing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) async {
        // Show/hide loading dialog based on state
        if (state is ProfileLoading || state is ProfileUpdating) {
          _showLoadingDialog();
        } else {
          _hideLoadingDialog();
        }

        // Handle success/failure messages
        if (state is ProfileUpdated) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        } else if (state is ProfileFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        PatientModel? patient;
        // Determine which patient data to display based on the current state
        if (state is ProfileLoaded) {
          patient = state.patient;
        } else if (state is ProfileUpdated) {
          patient = state.patient;
        } else if (state is ProfileLoading || state is ProfileUpdating || state is ProfileInitial) {
          // While loading or initially, try to display the current cached profile
          // to avoid blank screen if data was loaded previously.
          patient = context.read<ProfileCubit>().currentUserProfile;
        }

        // If no patient data is available in any state, show an error/placeholder
        if (patient == null) {
          return Scaffold(
            body: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(Assets.background),
                  fit: BoxFit.cover,
                ),
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Colors.white), // Show loading indicator
                    SizedBox(height: 16),
                    Text(
                      'Loading profile data or data is missing. Please wait...',
                      style: TextStyle(color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // Display the actual profile content
        return Scaffold(
          body: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(Assets.background),
                fit: BoxFit.cover,
              ),
            ),
            child: SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),
                    Text(
                      "Account Settings",
                      style: GoogleFonts.rubik(
                        fontWeight: FontWeight.w400,
                        fontSize: 20,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: () async {
                        // Navigate to edit screen and await result
                        final result = await Get.to(() => EditProfileScreen(
                          initialProfile: patient!,
                        ));
                        // If result is true, it means an update occurred, so refresh
                        if (result == true) {
                          _refreshProfileData();
                        }
                      },
                      child: CircleAvatar(
                        radius: 60,
                        backgroundColor: const Color(0xFF30A77A).withOpacity(.3),
                        backgroundImage: (patient.img != null && patient.img!.startsWith('http'))
                            ? NetworkImage(patient.img!)
                            : null, // Only use NetworkImage if URL is valid
                        child: (patient.img == null || !patient.img!.startsWith('http'))
                            ? const FaIcon(
                          FontAwesomeIcons.images,
                          color: Colors.white,
                          size: 60,
                        )
                            : null, // Show placeholder icon if no valid image
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      "${patient.firstName ?? ''} ${patient.lastName ?? ''}",
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    Text(
                      "${patient.age ?? ''} years old",
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF494949).withOpacity(.9),
                      ),
                    ),
                    const SizedBox(height: 35),
                    FirstContainer(initialProfile: patient!),
                    const SizedBox(height: 35),
                    const SecondContainer(),
                    const SizedBox(height: 35),
                    const ThirdContainer(),
                    const SizedBox(height: 35),
                    const FourthContainer(),
                    const SizedBox(height: 35),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
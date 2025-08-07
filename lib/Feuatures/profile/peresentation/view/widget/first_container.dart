import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:graduation_project/Feuatures/uathentication/data/model/patient_model.dart'; // Import PatientModel
import '../edit_profile.dart'; // Import EditProfileScreen
import '../my_appointment_screen.dart'; // Import MyAppointmentScreen

class FirstContainer extends StatelessWidget {
  // final Function(File?) updateProfileImage; // REMOVED THIS CALLBACK
  // FIX: Changed initialProfile to be non-nullable (PatientModel)
  final PatientModel initialProfile; // Now non-nullable

  const FirstContainer({
    super.key,
    // required this.updateProfileImage, // REMOVED THIS FROM CONSTRUCTOR
    required this.initialProfile, // Still required and now non-nullable
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 19, right: 19, top: 25),
      margin: const EdgeInsets.symmetric(horizontal: 20),
      // Fixed height 150. Consider using flexible height if content varies.
      height: 150,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Colors.grey.withOpacity(.1),
      ),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                // Use onTap instead of navigationEdit for direct navigation
                onTap: () => navigationEdit(context),
                child: Text(
                  "Edit profile",
                  style: GoogleFonts.rubik(
                    fontWeight: FontWeight.w400,
                    fontSize: 20,
                  ),
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.navigate_next,
                color: Colors.white,
                size: 35,
              ),
            ],
          ),
          const SizedBox(height: 30),
          GestureDetector(
            onTap: () => navigationAppointment(context),
            child: Row(
              children: [
                Text(
                  "My Appointment",
                  style: GoogleFonts.rubik(
                    fontWeight: FontWeight.w400,
                    fontSize: 20,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.navigate_next,
                  color: Colors.white,
                  size: 35,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void navigationEdit(BuildContext context) {
    // No need for null check here, as ProfileBody ensures patient is non-null before passing.
    // If you ever use FirstContainer directly without such a guarantee, re-add the null check.

    // Pass the required initialProfile to EditProfileScreen (now guaranteed non-null after the check in ProfileBody)
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(
          // updateProfileImage: updateProfileImage, // REMOVED THIS PARAMETER
          initialProfile: initialProfile, // Now correctly PatientModel (non-nullable)
        ),
      ),
    );
  }

  void navigationAppointment(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MyAppointmentScreen(),
      ),
    );
  }
}
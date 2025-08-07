import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // Import BlocProvider
import 'package:graduation_project/Feuatures/profile/peresentation/view/profile_body.dart';

import '../meneger/profile_cubit.dart';

/// The main screen for displaying the user's profile.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Provide ProfileCubit to ProfileBody.
    // Using .value because ProfileCubit is assumed to be already created
    // higher up in the widget tree (e.g., in main.dart or a parent route).
    return BlocProvider.value(
      value: BlocProvider.of<ProfileCubit>(context),
      child: const Scaffold(
        backgroundColor: Color.fromARGB(255, 20, 20, 20), // Set a consistent background color
        body: ProfileBody(), // Display the ProfileBody content
      ),
    );
  }
}
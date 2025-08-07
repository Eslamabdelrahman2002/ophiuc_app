// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart'; // Assuming GetX for navigation
import 'package:get_it/get_it.dart'; // Import GetIt

// Core utilities
import 'package:graduation_project/Core/utils/cache_helper.dart';
import 'package:graduation_project/Core/utils/service_locator.dart'; // Import service_locator

// Feature Cubits
import 'package:graduation_project/Feuatures/uathentication/peresentation/manager/auth_cubit.dart';
import 'package:graduation_project/Feuatures/profile/peresentation/meneger/profile_cubit.dart';
import 'package:graduation_project/Feuatures/notification/peresentation/menager/notification_cubit.dart';
import 'package:graduation_project/Feuatures/profile/peresentation/meneger/appointment_cubit.dart';

// Initial Screen
import 'package:graduation_project/Feuatures/splash_screen/presentation/views/splash_view.dart';

import 'Core/utils/service_locator/service_locator.dart';

void main() async {
  // Ensure Flutter widgets are initialized before using plugins
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize CacheHelper for shared preferences
  await CacheHelper.init();

  // Setup GetIt service locator for all dependencies (Dio, ApiService, Repositories, Services)
  setupServiceLocator(); // This function registers all your dependencies

  // Run the main application widget
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Define the base text theme for dark mode
    final baseTextTheme = ThemeData.dark().textTheme;

    return MultiBlocProvider(
      providers: [
        // Provide AuthCubit, getting its AuthRepo dependency from GetIt
        BlocProvider(create: (_) => AuthCubit(getIt.get())),
        // Provide ProfileCubit, getting its ProfileRepo dependency from GetIt
        BlocProvider(create: (_) => ProfileCubit(getIt.get())), // This is line 51:56 in your previous log
        // Provide NotificationCubit, getting its NotificationRepo dependency from GetIt
        BlocProvider(create: (_) => NotificationCubit(getIt.get())),
        // Provide AppointmentCubit, getting its AppointmentRepo dependency from GetIt
        BlocProvider(create: (_) => AppointmentCubit(getIt.get())),
      ],
      child: GetMaterialApp(
        debugShowCheckedModeBanner: false, // Hide the debug banner
        theme: ThemeData(
          brightness: Brightness.dark, // Set overall theme brightness to dark
          scaffoldBackgroundColor: Colors.black, // Set scaffold background to black
          textTheme: baseTextTheme.apply(
            bodyColor: Colors.white, // Set default text color to white
            displayColor: Colors.white, // Set display text color to white
          ),
          primaryColor: Colors.white, // Set primary color for the app
          colorScheme: const ColorScheme.dark(
            primary: Colors.white, // Primary color in dark scheme
            onPrimary: Colors.black, // Color to be used on primary color
            background: Colors.black, // Background color in dark scheme
            onBackground: Colors.white, // Color to be used on background color
          ),
        ),
        home: const SplashView(), // Set SplashView as the initial screen
      ),
    );
  }
}

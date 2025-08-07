import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart'; // For navigation

import '../../../../../Core/my_text_field.dart';
import '../../../../../Core/services/auth_preferences_service.dart';
import '../../../../../Core/utils/assets_images.dart';
import '../../../../../Core/utils/label.dart';
import '../../../../../Core/utils/my_button.dart';
import '../../../../home/peresentation/view/home_screen.dart'; // This import needs to be valid
import '../../../../onboarder/peresentation/view/onboarding_view.dart';
import '../../../data/model/patient_model.dart';
import '../widgets/row_signup.dart';
import '../../manager/auth_cubit.dart';




// Placeholder for your actual home screen
class HomeViewPlaceholder extends StatelessWidget {
  final String userName;
  const HomeViewPlaceholder({Key? key, required this.userName}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Welcome, $userName!',
              style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                // Clear user session on logout
                await AuthPreferencesService.clearUserSession();
                // Navigate back to onboarding/login, clearing all previous routes
                // Assuming OnboardingView is in the root of your project
                Get.offAll(() => const OnboardingView()); // Navigate back to OnboardingView after logout
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent, // Button color
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10), // Rounded corners
                ),
              ),
              child: const Text(
                'Logout',
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class LoginBody extends StatefulWidget {
  const LoginBody({super.key});

  @override
  State<LoginBody> createState() => _LoginBodyState();
}

class _LoginBodyState extends State<LoginBody> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool _obscureText = true;
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials(); // Call to load saved credentials
  }

  // Load saved email and password if "Remember Me" was enabled
  Future<void> _loadSavedCredentials() async {
    final credentials = await AuthPreferencesService.getSavedCredentials();
    if (credentials['email'] != null) {
      emailController.text = credentials['email']!;
    }
    if (credentials['password'] != null) {
      passwordController.text = credentials['password']!;
      setState(() {
        _rememberMe = true; // Automatically check remember me if credentials are loaded
      });
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  void _handleLogin() {
    if (_formKey.currentState!.validate()) {
      final email = emailController.text.trim();
      final password = passwordController.text.trim();
      context.read<AuthCubit>().login(email, password);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) async { // Added 'async' keyword here
        if (state is AuthLoading) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => const Center(child: CircularProgressIndicator()),
          );
        } else {
          // Check if dialog is open before popping
          if (Navigator.of(context, rootNavigator: true).canPop()) {
            Navigator.of(context, rootNavigator: true).pop(); // Close loading dialog
          }
        }

        if (state is AuthFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message ?? "An unexpected error occurred."), // Null check for safety
              backgroundColor: Colors.red,
            ),
          );
        }

        if (state is AuthSuccess) {
          // Extract patient data and token from the responseData map
          final patientData = state.responseData['patient'] as Map<String, dynamic>;
          final token = state.responseData['token'] as String;
          final patient = PatientModel.fromJson(patientData); // Parse patient data

          // Save user session using AuthPreferencesService
          await AuthPreferencesService.saveUserSession(
            token: token,
            email: patient.email,
            password: _rememberMe ? passwordController.text : null, // Save password only if rememberMe is true
            userId: patient.id?.toString(), // Convert int? to String?
            firstName: patient.firstName, // FIX: Provide firstName
            lastName: patient.lastName,   // FIX: Provide lastName
            rememberMe: _rememberMe,
          );

          // Navigate to home screen, clearing all previous routes
          Get.offAll(() => HomeScreen()); // Navigate to HomeScreen
        }
      },
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(Assets.background),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  const Label(text: "Email address"),
                  const SizedBox(height: 8),
                  MyTextField(
                    text: "Email",
                    prefixIcon: Icons.email,
                    controller: emailController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please enter your email";
                      }
                      if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                        return "Enter a valid email";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  const Label(text: "Password"),
                  const SizedBox(height: 8),
                  MyTextField(
                    text: "Password",
                    prefixIcon: Icons.lock,
                    controller: passwordController,
                    obscureText: _obscureText,
                    suffixIcon:
                    _obscureText ? Icons.visibility : Icons.visibility_off,
                    onSuffixIconPressed: _togglePasswordVisibility,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please enter your password";
                      }
                      // Consider keeping this in sync with your backend's validation (e.g., 8 characters)
                      if (value.length < 6) {
                        return "Password must be at least 6 characters";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: <Widget>[
                      Checkbox(
                        value: _rememberMe,
                        onChanged: (value) {
                          setState(() {
                            _rememberMe = value ?? false;
                          });
                        },
                      ),
                      // Added text style for visibility in dark theme
                      const Text('Remember Me', style: TextStyle(color: Colors.white70)),
                    ],
                  ),
                  const SizedBox(height: 25),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: MyButton(
                      text: "Sign In",
                      function: _handleLogin,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const RowSignup(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}


// sign_up_body.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart' hide Transition;
import 'package:get/get.dart'; // For navigation

import '../../../../../Core/my_text_field.dart';
import '../../../../../Core/services/auth_preferences_service.dart';
import '../../../../../Core/utils/assets_images.dart';
import '../../../../../Core/utils/label.dart';
import '../../../../../Core/utils/my_button.dart';
import '../../../../onboarder/peresentation/view/onboarding_view.dart';
import '../../../data/model/patient_model.dart';
import '../../manager/auth_cubit.dart';
import 'package:graduation_project/Feuatures/uathentication/peresentation/view/login/login_screen.dart'; // Keep for navigation back to login if needed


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


class SignUpBody extends StatefulWidget {
  const SignUpBody({super.key});

  @override
  State<SignUpBody> createState() => _SignUpBodyState();
}

class _SignUpBodyState extends State<SignUpBody> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _ageController = TextEditingController(); // Added
  final _doctorIdController = TextEditingController(); // Added


  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _rememberMe = false; // Added rememberMe for potential future use or consistency
  String? _selectedGender;

  void _validateForm(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      if (_selectedGender == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a gender')),
        );
        return;
      }

      final data = {
        'firstName': _firstNameController.text.trim(),
        'lastName': _lastNameController.text.trim(),
        'email': _emailController.text.trim(),
        'password': _passwordController.text,
        'gender': mapGenderToApiValue(_selectedGender!),
        'height': double.tryParse(_heightController.text.trim()) ?? 0.0,
        'weight': double.tryParse(_weightController.text.trim()) ?? 0.0,
        'age': int.tryParse(_ageController.text.trim()), // Added
        'doctorId': int.tryParse(_doctorIdController.text.trim()), // Added
      };

      context.read<AuthCubit>().signup(data);
    }
  }

  String mapGenderToApiValue(String gender) {
    if (gender == 'Female') return '1';
    if (gender == 'Male') return '0';
    return ''; // Default or handle error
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

        if (state is AuthSuccess) {
          // Extract patient data and token from the responseData map
          final patientData = state.responseData['patient'] as Map<String, dynamic>;
          final token = state.responseData['token'] as String;
          final patient = PatientModel.fromJson(patientData); // Parse patient data

          // Save user session using AuthPreferencesService
          await AuthPreferencesService.saveUserSession(
            token: token,
            email: patient.email,
            // Only save password if remember me is explicitly checked for signup as well
            password: _rememberMe ? _passwordController.text : null,
            userId: patient.id?.toString(), // Convert int? to String?
            firstName: patient.firstName, // FIX: Provide firstName
            lastName: patient.lastName,   // FIX: Provide lastName
            rememberMe: _rememberMe,
          );

          ScaffoldMessenger.of(context).showSnackBar(
            // Use the parsed patient object
            SnackBar(content: Text('Signed up successfully! Welcome ${patient.firstName ?? 'User'}')),
          );
          // Navigate to LoginScreen after successful signup
          Get.offAll(() => const LoginScreen()); // Changed to Get.offAll for a clean navigation stack
        } else if (state is AuthFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message ?? "An unexpected error occurred during signup.")), // Null check for safety
          );
        }
      },
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(Assets.background),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  // First and Last Name
                  Row(
                    children: [
                      Expanded(
                        child: _buildLabeledTextField(
                          label: "First Name",
                          controller: _firstNameController,
                          icon: Icons.person,
                          validatorMsg: 'Please enter your first name',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildLabeledTextField(
                          label: "Last Name",
                          controller: _lastNameController,
                          icon: Icons.person,
                          validatorMsg: 'Please enter your last name',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Email
                  _buildLabeledTextField(
                    label: "Email Address",
                    controller: _emailController,
                    icon: Icons.email,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Please enter your email';
                      if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) return 'Enter a valid email';
                      return null;
                    },
                  ),

                  // Password
                  _buildPasswordField("Password", _passwordController, _obscurePassword, () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  }),

                  _buildPasswordField("Confirm Password", _confirmPasswordController, _obscureConfirmPassword, () {
                    setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
                  }, validator: (value) {
                    if (value != _passwordController.text) return 'Passwords do not match';
                    return null;
                  }),

                  // Gender
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Label(text: 'Gender'),
                      Radio<String>(
                        value: 'Male',
                        groupValue: _selectedGender,
                        onChanged: (value) => setState(() => _selectedGender = value),
                        activeColor: const Color(0xFF30A77A),
                      ),
                      const Label(text: "Male"),
                      Radio<String>(
                        value: 'Female',
                        groupValue: _selectedGender,
                        onChanged: (value) => setState(() => _selectedGender = value),
                        activeColor: const Color(0xFF30A77A),
                      ),
                      const Label(text: "Female"),
                    ],
                  ),

                  // Height & Weight
                  _buildLabeledTextField(
                    label: "Height (cm)",
                    controller: _heightController,
                    icon: Icons.height,
                    keyboardType: TextInputType.number,
                  ),
                  _buildLabeledTextField(
                    label: "Weight (kg)",
                    controller: _weightController,
                    icon: Icons.line_weight,
                    keyboardType: TextInputType.number,
                  ),
                  // Age
                  _buildLabeledTextField(
                    label: "Age",
                    controller: _ageController,
                    icon: Icons.calendar_today,
                    keyboardType: TextInputType.number,
                    validatorMsg: 'Please enter your age',
                  ),
                  // Doctor ID
                  _buildLabeledTextField(
                    label: "Doctor ID",
                    controller: _doctorIdController,
                    icon: Icons.local_hospital,
                    keyboardType: TextInputType.number,
                    validatorMsg: 'Please enter your doctor ID',
                  ),

                  // Remember Me
                  Row(
                    children: [
                      Checkbox(
                        value: _rememberMe,
                        onChanged: (value) => setState(() => _rememberMe = value ?? false),
                      ),
                      const Text('Remember Me', style: TextStyle(color: Colors.white70)), // Added style for visibility
                    ],
                  ),

                  // Sign Up Button
                  MyButton(
                    function: () => _validateForm(context),
                    text: "Sign Up",
                  ),
                  const SizedBox(height: 20),
                  // Assuming RowSignup is a shared widget and does not cause issues
                  // If it's specific to Login, you might need a different widget here.
                  // For now, it's kept as per your original provided code.
                  const LoginScreenRowSignup(), // Assuming you want a similar row for signup, replace with your actual widget.
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabeledTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    String? Function(String?)? validator,
    String? validatorMsg,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Label(text: label),
        const SizedBox(height: 8),
        MyTextField(
          text: label,
          prefixIcon: icon,
          controller: controller,
          keyboardType: keyboardType,
          validator: validator ??
                  (value) {
                if (value == null || value.isEmpty) return validatorMsg;
                return null;
              },
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildPasswordField(
      String label,
      TextEditingController controller,
      bool obscure,
      VoidCallback onToggle, {
        String? Function(String?)? validator,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Label(text: label),
        const SizedBox(height: 8),
        MyTextField(
          text: label,
          prefixIcon: Icons.lock,
          suffixIcon: obscure ? Icons.visibility : Icons.visibility_off,
          obscureText: obscure,
          controller: controller,
          validator: validator ??
                  (value) {
                if (value == null || value.isEmpty) return 'Enter your password';
                if (value.length < 6) return 'Password must be at least 6 characters';
                return null;
              },
          onSuffixIconPressed: onToggle,
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

// Assuming RowSignup is a widget that typically directs to login.
// Replaced with a more generic name for clarity within signup_body.dart
// You might need to adjust this widget based on its actual content and purpose.
class LoginScreenRowSignup extends StatelessWidget {
  const LoginScreenRowSignup({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "Already have an account? ",
          style: TextStyle(color: Colors.white70),
        ),
        TextButton(
          onPressed: () {
            // Navigate to the login screen
            Get.to(() => const LoginScreen(), transition: Transition.fade);
          },
          child: const Text(
            'Login',
            style: TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
import 'package:flutter/material.dart';
import 'package:get/get.dart'; // For navigation using GetX

import 'package:graduation_project/Feuatures/home/peresentation/view/home_screen.dart'; // Import your HomeScreen
import 'package:graduation_project/Feuatures/onboarder/peresentation/view/onboarding_view.dart';

import '../../../../Core/services/auth_preferences_service.dart';
import '../../../../Core/utils/assets_images.dart'; // Import OnboardingView

class SplashViewBody extends StatefulWidget {
  const SplashViewBody({super.key});

  @override
  State<SplashViewBody> createState() => _SplashViewBodyState();
}

class _SplashViewBodyState extends State<SplashViewBody>
    with SingleTickerProviderStateMixin {
  late AnimationController animationController;
  late Animation<Offset> slidingAnimationImage;

  @override
  void initState() {
    super.initState();
    animation();
    // Call navigation after animations or a delay
    _checkAuthenticationAndNavigate();
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: double.infinity,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(Assets.background), // Assuming Assets.background is available
          fit: BoxFit.cover,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 100),
            child: SlideTransition(
              position: slidingAnimationImage,
              child: Image.asset(
                Assets.logo, // Assuming Assets.logo is available
                height: 450,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void animation() {
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    slidingAnimationImage = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(animationController);

    animationController.forward();
  }

  // Modified navigation logic to check shared preferences
  void _checkAuthenticationAndNavigate() {
    Future.delayed(const Duration(seconds: 3), () async {
      final isLoggedIn = await AuthPreferencesService.isLoggedIn();
      String? userName = (await AuthPreferencesService.getUserSession())['firstName']; // Assuming firstName is saved

      if (isLoggedIn) {
        // If the user is logged in, navigate to the actual home screen
        Get.offAll(
              () => HomeScreen(), // Pass retrieved name or 'User'
          transition: Transition.fade,
          duration: const Duration(milliseconds: 300),
        );
      } else {
        // If the user is not logged in, proceed to the OnboardingView
        Get.offAll(
              () => const OnboardingView(),
          transition: Transition.fade,
          duration: const Duration(milliseconds: 300),
        );
      }
    });
  }
}

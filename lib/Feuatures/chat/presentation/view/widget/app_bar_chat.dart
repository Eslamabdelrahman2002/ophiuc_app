import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../home/peresentation/view/home_screen.dart';

class AppBarChat extends StatelessWidget {
  final String userName;

  const AppBarChat({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          IconButton(
            onPressed: () => navigation(userName),
            icon: const Icon(Icons.arrow_back_ios_new_outlined, color: Colors.black54),
          ),
          ClipOval(
            child: Image.asset(
              "assets/images/character.png",
              width: 40, // Adjusted size to match image
              height: 40, // Adjusted size to match image
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Dr. Mohamed",
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.w700,
                  fontSize: 14, // Adjusted font size
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF30A77A),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    "Online",
                    style: GoogleFonts.nunito(
                      fontSize: 10, // Adjusted font size
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF30A77A),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  void navigation(String userName) {
    Get.to(
          () => HomeScreen(),
      transition: Transition.fade,
      duration: const Duration(milliseconds: 300),
    );
  }
}
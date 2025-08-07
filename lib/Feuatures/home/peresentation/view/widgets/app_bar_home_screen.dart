// app_bar_home_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../Core/utils/assets_images.dart';
import '../../../../notification/peresentation/view/notification_screen.dart';


class AppBarHomeScreen extends StatelessWidget {
  final String userName;
  final String? profileImageUrl; // New field for the profile image URL

  const AppBarHomeScreen({
    super.key,
    required this.userName,
    this.profileImageUrl, // Make it optional
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 50, right: 18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ClipOval(
            child: profileImageUrl != null && profileImageUrl!.startsWith('http')
                ? Image.network( // Use NetworkImage for URL
              profileImageUrl!,
              width: 100,
              height: 100,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                // Fallback to local asset if network image fails to load
                return Image.asset(
                  Assets.character, // Your default character image
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                );
              },
            )
                : Image.asset( // Use local asset if no URL or invalid URL
              Assets.character, // Your default character image
              width: 100,
              height: 100,
              fit: BoxFit.cover,
            ),
          ),
          Text(
            userName,
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w600,
              fontSize: 18,
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(.1),
              borderRadius: BorderRadius.circular(50),
            ),
            child: IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const NotificationScreen()),
                );
              },
              icon: const Icon(Icons.notifications_none_outlined),
            ),
          ),
        ],
      ),
    );
  }
}
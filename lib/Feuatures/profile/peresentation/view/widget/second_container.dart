// lib/Feuatures/profile/peresentation/view/widget/second_container.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:graduation_project/Core/utils/cache_helper.dart'; // Import CacheHelper

class SecondContainer extends StatefulWidget {
  const SecondContainer({super.key});

  @override
  State<SecondContainer> createState() => _SecondContainerState();
}

class _SecondContainerState extends State<SecondContainer> {
  bool _notification = false; // Initial state

  @override
  void initState() {
    super.initState();
    _loadNotificationSetting();
  }

  // Load the saved notification setting
  void _loadNotificationSetting() async {
    _notification = await CacheHelper.getData(key: 'notifications_enabled') ?? false;
    setState(() {}); // Update UI after loading
  }

  void _saveNotificationSetting(bool value) async {
    print('DEBUG: Attempting to save notifications_enabled: $value');
    await CacheHelper.saveData(key: 'notifications_enabled', value: value);
    print('DEBUG: Saved notifications_enabled: $value');
    setState(() {
      _notification = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 19, right: 19, top: 5),
      margin: const EdgeInsets.symmetric(horizontal: 20),
      height: 70,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Colors.grey.withOpacity(.1),
      ),
      child: Row(
        children: [
          Text(
            "Notification",
            style: GoogleFonts.rubik(
              fontWeight: FontWeight.w400,
              fontSize: 20,
            ),
          ),
          const Spacer(),
          Switch(
            value: _notification,
            onChanged: (bool value) {
              _saveNotificationSetting(value); // Call save method
              // You might want to trigger a global event here
              // so other parts of the app, like NotificationBody,
              // can react without rebuilding the entire widget tree
              // For simplicity, we'll rely on NotificationBody's initState
              // and a manual refresh method for this example.
            },
            activeColor: Colors.white,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: Colors.grey.withOpacity(.1),
            activeTrackColor: const Color(0xFF5AA653).withOpacity(0.6),
          ),
        ],
      ),
    );
  }
}
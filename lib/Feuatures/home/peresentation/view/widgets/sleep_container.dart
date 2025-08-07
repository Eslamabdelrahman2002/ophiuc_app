import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async'; // Import for Timer
import 'package:graduation_project/Core/utils/cache_helper.dart'; // Import CacheHelper

class SleepContainer extends StatefulWidget {
  const SleepContainer({super.key});

  @override
  State<SleepContainer> createState() => _SleepContainerState();
}

class _SleepContainerState extends State<SleepContainer> {
  late DateTime _sleepStartTime;
  Timer? _timer;
  String _timeAgo = '0m ago';
  String _sleepDuration = '0 h 0';

  static const String _sleepStartTimeKey = 'sleep_start_time'; // Key for shared_preferences

  @override
  void initState() {
    super.initState();
    _loadSleepStartTime(); // Load the saved time
  }

  Future<void> _loadSleepStartTime() async {
    final int? savedTimestamp = await CacheHelper.getData(key: _sleepStartTimeKey);

    if (savedTimestamp != null) {
      _sleepStartTime = DateTime.fromMillisecondsSinceEpoch(savedTimestamp);
      print('DEBUG: Loaded sleep start time from CacheHelper: $_sleepStartTime');
    } else {
      // If no time is saved (e.g., first launch or previous session ended), start new timer
      _sleepStartTime = DateTime.now();
      _saveSleepStartTime(_sleepStartTime); // Save the new start time
      print('DEBUG: No sleep start time found, set to now and saved: $_sleepStartTime');
    }

    _updateTimes(); // Initial update based on loaded or new time
    _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
      _updateTimes();
    });
  }

  Future<void> _saveSleepStartTime(DateTime time) async {
    await CacheHelper.saveData(key: _sleepStartTimeKey, value: time.millisecondsSinceEpoch);
    print('DEBUG: Saved sleep start time to CacheHelper: $time');
  }

  void _updateTimes() {
    if (!mounted) return;

    final now = DateTime.now();
    final duration = now.difference(_sleepStartTime);

    if (duration.inDays > 0) {
      _timeAgo = '${duration.inDays}d ago';
    } else if (duration.inHours > 0) {
      _timeAgo = '${duration.inHours}h ago';
    } else {
      _timeAgo = '${duration.inMinutes}m ago';
    }

    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    _sleepDuration = '$hours h $minutes';

    setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    // Optional: You might want to save the final sleep duration here if the sleep session ends
    // or if the app is about to close. For continuous monitoring, saving _sleepStartTime
    // on app close might be more appropriate, but that requires lifecycle listeners.
    // For now, it continuously updates and saves implicitly by _loadSleepStartTime on next launch.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: Container(
        height: 120,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: Colors.grey.withOpacity(.1),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 9, left: 17.6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "sleep",
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    _timeAgo,
                    style: GoogleFonts.inter(
                      fontSize: 9,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF595959),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Text(
                        _sleepDuration,
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w600,
                          fontSize: 30,
                        ),
                      ),
                      Text(
                        " minute",
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w600,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.all(9.0),
                child: Image.asset("assets/images/Vector.png"),
              ),
            ),
            Positioned(
              bottom: 20,
              right: 22,
              child: Image.asset(
                "assets/images/SleepGraph.png",
                width: 105,
                height: 58,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
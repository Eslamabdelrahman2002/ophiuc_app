// sensors_container.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SensorsContainer extends StatelessWidget {
  const SensorsContainer({
    super.key,
    required this.title,
    required this.time,
    this.result, // Changed to dynamic to accept int or double
    this.imageSensor,
    this.measuringTool,
  });

  final String title;
  final int time; // Still int for "h ago"
  final dynamic result; // Can be int or double
  final String? imageSensor;
  final String? measuringTool;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 146,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Colors.grey.withOpacity(.1),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 15, left: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              "${time}h ago", // Time remains as 'Xh ago'
              style: GoogleFonts.inter(
                fontSize: 9,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF595959),
              ),
            ),
            const Spacer(),
            // Display content for all sensors: image and optional text
            Stack(
              alignment: Alignment.center, // Center the stack contents
              children: [
                // Ensure the image path is correct, display only if imageSensor is provided
                if (imageSensor != null)
                  Image.asset(
                    "assets/images/${imageSensor!}",
                    width: double.infinity,
                    height: 50,
                    fit: BoxFit.fill,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.error, color: Colors.red); // Fallback for image loading error
                    },
                  ),
                Positioned(
                  top: 13,
                  left: 13,
                  // Display result and measuringTool only if both are not null
                  child: (result != null && measuringTool != null)
                      ? Text(
                    "${result.toStringAsFixed(result is double ? 1 : 0)}\n${measuringTool}", // Format double to 1 decimal place
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                      : const SizedBox.shrink(), // Hide if values are null
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

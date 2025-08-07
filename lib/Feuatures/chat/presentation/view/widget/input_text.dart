import 'package:flutter/material.dart';

class InputText extends StatelessWidget {
  const InputText({
    super.key,
    required this.controller,
    required this.onSendPressed,
    required this.onCameraPressed, // Renamed to onAttachmentPressed to match icon
    required this.onMicPressed,
  });

  final TextEditingController controller;
  final VoidCallback onSendPressed;
  final VoidCallback onCameraPressed; // Changed to onAttachmentPressed
  final VoidCallback onMicPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 16), // Adjusted margin for bottom alignment
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(.2), // White background for input as per image
        borderRadius: BorderRadius.circular(25), // More rounded corners
        border: Border.all(color: Colors.grey.withOpacity(0.2), width: 1), // Subtle border
      ),
      child: Row(
        children: [

          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 5), // Less padding as icon is inside now
              child: TextField(
                controller: controller,
                decoration: const InputDecoration(
                  hintText: 'Message', // Hint text from image
                  hintStyle: TextStyle(color: Color(0xFFBABABA)),
                  border: InputBorder.none,
                ),
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.mic, color: Color(0xFFBABABA)), // Filled mic icon
            onPressed: onMicPressed,
          ),
          IconButton(
            icon: const Icon(
              Icons.send,
              color: Color(0xFF30A77A),
            ),
            onPressed: onSendPressed,
          ),
        ],
      ),
    );
  }
}
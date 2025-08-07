import 'package:flutter/material.dart';

class BackContainer extends StatelessWidget {
  const BackContainer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      // Enhanced styling for the container
      height: 48, // Fixed height for consistency
      width: 48, // Fixed width for consistency, making it a square
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.1),// Changed background to white for contrast
        borderRadius: BorderRadius.circular(12), // Slightly less rounded than full circle

      ),
      child: Center(
        child: ClipRRect( // Clip the IconButton itself for consistent rounded corners
          borderRadius: BorderRadius.circular(12),
          child: Material( // Use Material to enable splash effect
            color: Colors.transparent, // Make Material transparent
            child: InkWell( // InkWell for custom tap effect
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(12), // Match InkWell borderRadius
              child: const Padding(
                padding: EdgeInsets.all(8.0), // Add padding for better touch target
                child: Icon(
                  Icons.arrow_forward_ios, // Use 'arrow_back_ios_new' for a more modern look
                  color: Color(0xFF0C6745), // Maintain the original green color
                  size: 24, // Increase icon size for better visibility
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

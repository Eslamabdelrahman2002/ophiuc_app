import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ContainerComponentHome extends StatelessWidget {
  const ContainerComponentHome({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 163,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Stack(
          children: [
            Positioned(
              bottom: 0,
              // Removed redundant width calculation here, let the Container fill the space.
              // Or use Align to center it, but generally a direct child of Stack with fixed size handles this.
              // If you want it to always be 'width - 50', ensure the Stack itself is not trying to be bigger.
              child: Container(
                // Use a fixed width or let it expand within the Stack's implicit constraints.
                // Since it's inside Positioned(bottom: 0), it will align to the bottom
                // and take the full width of the Stack if no width is specified,
                // or the specified width.
                width: MediaQuery.of(context).size.width - 50, // Keep this if you need exact width
                height: 140,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  image: const DecorationImage(
                    image: AssetImage("assets/images/background_container.png"),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 35, left: 20, right: 20), // Adjusted padding to include right
                  child: Row(
                    children: [
                      // Use Flexible to allow the text to wrap and not overflow horizontally
                      Flexible( // Use Flexible instead of Padding + RichText directly
                        child: RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: "Your health is God’s\n gift to you, take care\n about it",
                                style: GoogleFonts.inter(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 18,
                                  color: Colors.white,
                                ),
                              ),
                              TextSpan(
                                text: "!",
                                style: GoogleFonts.inter(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 18,
                                  color: const Color(0xFF00FF55).withOpacity(.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10), // Small gap instead of Spacer if icons are not too far
                      // Removed the Spacer, as the flexible text will take space.
                      // If you want icons pushed far right, use a Spacer before them.

                      // Refine the Column for icons:
                      // Avoid large negative/absolute margins, use alignment or SizedBox for spacing
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end, // Align icons to the right
                        children: [
                          Container(
                            height: 24,
                            width: 24,
                            // Removed the large negative margin, use alignment or padding.
                            // If you need space from the right, the Row's padding handles it.
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.grey.withOpacity(.3),
                              image: const DecorationImage(
                                image: AssetImage("assets/images/Switch.png"),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10), // Reduced vertical spacing
                          Container(
                            height: 24,
                            width: 24,
                            // Removed the large negative margin
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.grey.withOpacity(.3),
                              image: const DecorationImage(
                                image: AssetImage("assets/images/heart.png"),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: SizedBox(
                height: 163,
                width: 120,
                child: Image.asset(
                  "assets/images/doctor.png",
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
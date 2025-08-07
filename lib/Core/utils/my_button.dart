import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MyButton extends StatelessWidget {
  const MyButton({
    super.key,
    required this.function,
    required this.text,
    this.isLoading = false, // أضفنا هذا الباراميتر
  });

  final VoidCallback function;
  final String text;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 57),
      decoration: BoxDecoration(
        color: const Color(0xFF30A77A).withOpacity(.7),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: TextButton(
          onPressed: isLoading ? null : function, // تعطيل الزر أثناء التحميل
          child: isLoading
              ? const CircularProgressIndicator(color: Colors.white) // مؤشر التحميل
              : Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
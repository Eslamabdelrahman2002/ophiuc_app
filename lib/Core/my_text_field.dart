import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Your MyTextField widget
class MyTextField extends StatelessWidget {
  const MyTextField({
    super.key,
    required this.text,
    this.prefixIcon,
    required this.controller,
    this.validator,
    this.suffixIcon,
    this.obscureText = false,
    this.onSuffixIconPressed,
    this.keyboardType,
    this.enabled = true,
    this.onChanged,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.autofocus = false,
    this.focusNode,
    this.textInputAction,
    this.onFieldSubmitted,
    this.onEditingComplete,
    this.onTap,
    this.readOnly = false,
    this.style,
    this.hintStyle,
    this.prefixIconColor,
    this.suffixIconColor,
    this.borderColor,
    this.focusedBorderColor,
    this.errorBorderColor,
    this.focusedErrorBorderColor,
    this.fillColor,
    this.contentPadding,
  });

  final String text;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final bool obscureText;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final VoidCallback? onSuffixIconPressed;
  final TextInputType? keyboardType;
  final bool enabled;
  final void Function(String)? onChanged;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final bool autofocus;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final void Function(String)? onFieldSubmitted;
  final VoidCallback? onEditingComplete;
  final VoidCallback? onTap;
  final bool readOnly;
  final TextStyle? style;
  final TextStyle? hintStyle;
  final Color? prefixIconColor;
  final Color? suffixIconColor;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final Color? errorBorderColor;
  final Color? focusedErrorBorderColor;
  final Color? fillColor;
  final EdgeInsetsGeometry? contentPadding;

  @override
  Widget build(BuildContext context) {
    final defaultTextColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.white;
    final defaultHintColor = defaultTextColor.withOpacity(0.19);
    final defaultBorderColor = const Color(0xFF373737).withOpacity(0.5);
    final defaultFillColor = Colors.grey.withOpacity(0.1);

    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      validator: validator,
      keyboardType: keyboardType,
      enabled: enabled,
      onChanged: onChanged,
      maxLines: maxLines,
      minLines: minLines,
      maxLength: maxLength,
      autofocus: autofocus,
      focusNode: focusNode,
      textInputAction: textInputAction,
      onFieldSubmitted: onFieldSubmitted,
      onEditingComplete: onEditingComplete,
      onTap: onTap,
      readOnly: readOnly,
      style: style ?? GoogleFonts.inter(
        color: defaultTextColor,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
      decoration: InputDecoration(
        fillColor: fillColor ?? defaultFillColor,
        filled: true,
        hintText: text,
        hintStyle: hintStyle ?? GoogleFonts.inter(
          fontWeight: FontWeight.w400,
          fontSize: 14,
          color: defaultHintColor,
        ),
        contentPadding: contentPadding ?? const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        prefixIcon: prefixIcon != null ? Icon(
          prefixIcon,
          color: prefixIconColor ?? defaultHintColor,
        ) : null,
        suffixIcon: suffixIcon != null ? IconButton(
          icon: Icon(
            suffixIcon,
            color: suffixIconColor ?? defaultHintColor,
          ),
          onPressed: enabled ? onSuffixIconPressed : null,
        ) : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: borderColor ?? defaultBorderColor,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: borderColor ?? defaultBorderColor,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: focusedBorderColor ?? defaultBorderColor,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: errorBorderColor ?? Colors.red,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: focusedErrorBorderColor ?? Colors.red,
            width: 2,
          ),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: defaultBorderColor.withOpacity(0.3),
          ),
        ),
        errorStyle: GoogleFonts.inter(
          color: Colors.red,
          fontSize: 12,
          fontWeight: FontWeight.w400,
        ),
        counterStyle: GoogleFonts.inter(
          color: defaultHintColor,
          fontSize: 12,
        ),
      ),
    );
  }
}

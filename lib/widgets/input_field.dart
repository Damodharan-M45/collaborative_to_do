import 'package:flutter/material.dart';
import 'package:collaborative_to_do/config/app_theme.dart';
import 'package:resize/resize.dart';

class InputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final int maxLines;
  final String? Function(String?)? validator;
  final double? fontSize;

  const InputField({
    super.key,
    required this.controller,
    required this.label,
    this.maxLines = 1,
    this.validator,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: AppTheme.primaryColor,
          fontSize: fontSize?.sp ?? 14.sp, // responsive
        ),
        filled: true,
        fillColor: AppTheme.backgroundColor,
        contentPadding: EdgeInsets.symmetric(
          vertical: 14.h, // responsive vertical padding
          horizontal: 16.w, // responsive horizontal padding
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.w), // responsive radius
          borderSide: BorderSide(
            color: AppTheme.primaryColor.withOpacity(0.5),
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.w),
          borderSide: BorderSide(color: AppTheme.primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.w),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.w),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
      ),
      style: TextStyle(
        fontSize: fontSize?.sp ?? 16.sp, // responsive input text
        color: AppTheme.textColor,
      ),
    );
  }
}

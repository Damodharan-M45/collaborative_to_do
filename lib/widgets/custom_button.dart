import 'package:flutter/material.dart';
import 'package:resize/resize.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final double? fontSize;
  final double? paddingVertical;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.fontSize,
    this.paddingVertical,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: (paddingVertical ?? 14).sp),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.sp),
          ),
        ),
        onPressed: onPressed,
        child: Text(text, style: TextStyle(fontSize: (fontSize ?? 16).sp)),
      ),
    );
  }
}

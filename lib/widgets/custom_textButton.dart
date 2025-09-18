import 'package:flutter/material.dart';
import 'package:resize/resize.dart';
import '../config/app_theme.dart';

class CustomTextButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final Color? color;
  final TextStyle? textStyle;
  final double? fontSize;
  final double? paddingHorizontal;
  final double? paddingVertical;

  const CustomTextButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.color,
    this.textStyle,
    this.fontSize,
    this.paddingHorizontal,
    this.paddingVertical,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color ?? AppTheme.primaryColor,
        padding: EdgeInsets.symmetric(
          horizontal: (paddingHorizontal ?? 16).w,
          vertical: (paddingVertical ?? 12).h,
        ),
        textStyle: textStyle ?? TextStyle(fontSize: (fontSize ?? 16).sp),
      ),
      child: Text(text),
    );
  }
}

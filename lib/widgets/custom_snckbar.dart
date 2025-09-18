import 'package:collaborative_to_do/config/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:resize/resize.dart';

void showCustomSnackBar(
  BuildContext context,
  String message, {
  bool isError = true,
  Duration duration = const Duration(seconds: 3),
}) {
  final color = isError ? AppTheme.errorColor : AppTheme.successColor;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message, style: TextStyle(fontSize: 14.sp)),
      backgroundColor: color,
      duration: duration,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.w)),
      behavior: SnackBarBehavior.floating,
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
    ),
  );
}

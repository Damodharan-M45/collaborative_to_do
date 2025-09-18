import 'package:flutter/material.dart';

void hideKeyboard(BuildContext context) {
  FocusScope.of(context).unfocus();
}

const String iconImage = "assets/images/todo.png";

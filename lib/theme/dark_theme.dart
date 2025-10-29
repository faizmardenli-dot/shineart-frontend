import 'package:shineart_user/utill/app_constants.dart';
import 'package:flutter/material.dart';

ThemeData dark = ThemeData(
  fontFamily: AppConstants.fontFamily,
  primaryColor: const Color.fromARGB(255, 229, 35, 42),
  secondaryHeaderColor: const Color(0xFFefe6fc),
  brightness: Brightness.dark,
  cardColor: const Color(0xFF29292D),
  hintColor: const Color(0xFFE7F6F8),
  focusColor: const Color(0xFFC3CAD9),
  indicatorColor: const Color(0xFF245BD1),
  shadowColor: Colors.black.withValues(alpha: 0.4),
  popupMenuTheme: const PopupMenuThemeData(color: Color(0xFF29292D), surfaceTintColor: Color(0xFF29292D)),
  dialogTheme: const DialogThemeData(surfaceTintColor: Colors.white10),
  colorScheme:  const ColorScheme.dark(
    primary: Color(0xFFE32329),
    error: Colors.redAccent,
  ),

);

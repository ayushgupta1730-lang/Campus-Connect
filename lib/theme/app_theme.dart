import 'package:flutter/material.dart';

class AppTheme {

  static const Color background = Color(0xFF0F172A);
  static const Color card = Color(0xFF1F2937);

  static const Color primaryBlue = Color(0xFF1D4ED8);
  static const Color cyanAccent = Color(0xFF06B6D4);

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: background,

    colorScheme: const ColorScheme.dark(
      primary: primaryBlue,
      secondary: cyanAccent,
    ),

    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}
import 'package:flutter/material.dart';

class SynergyTheme {
  static final ThemeData synergyLightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: const Color(0xFF1A6AB3), // Blue
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF1A6AB3),   // Blue
      secondary: Color(0xFF84B947), // Green
      background: Colors.white,
      surface: Color(0xFFF5F5F5),
      error: Colors.redAccent,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onBackground: Color(0xFF000000),
      onSurface: Color(0xFF333333),
    ),
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Color(0xFF1A6AB3), // Blue text/icons on AppBar
      elevation: 1,
      centerTitle: true,
    ),
    dividerColor: const Color(0xFFDDDDDD),
    iconTheme: const IconThemeData(
      color: Color(0xFF1A6AB3),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF1A6AB3), // Blue button background
        foregroundColor: Colors.white, // White button text
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        padding: const EdgeInsets.symmetric(vertical: 16.0),
      ),
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(
        color: Color(0xFF1A6AB3),
        fontWeight: FontWeight.bold,
      ),
      bodyMedium: TextStyle(
        color: Color(0xFF333333),
      ),
    ),
    useMaterial3: true,
  );
}
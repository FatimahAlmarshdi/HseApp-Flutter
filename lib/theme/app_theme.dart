import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class HSETheme {
  // Requested Palette
  static const Color primaryBlue = Color(0xFF0E4D89); // Top Color / Headings
  static const Color primaryGreen = Color(0xFF007946); // Bottom Color / Actions

  static const Color lightBackground = Color(0xFFF5F7F9);
  // Dark Background will be handled by the Gradient in ModernBackground,
  // but we define a fallback dark color here.
  static const Color darkBackground = Color(0xFF051C33); // Very dark blue

  static const Color surfaceLight = Colors.white;
  static const Color surfaceDark = Color(0xFF0A2A4A); // Dark Blue surface

  static const Color textDark = Color(0xFF0E4D89); // Blue Text for Light Mode
  static const Color textLight = Color(0xFFF5F5F5);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: primaryGreen,
      scaffoldBackgroundColor: lightBackground,
      fontFamily: 'Segoe UI',

      colorScheme: const ColorScheme.light(
        primary: primaryGreen,
        secondary: primaryBlue,
        surface: surfaceLight,
        background: lightBackground,
        onPrimary: Colors.white,
        onSurface: textDark,
        error: Color(0xFFD32F2F),
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: lightBackground,
        foregroundColor: primaryBlue,
        elevation: 0,
        centerTitle: true,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: TextStyle(
          color: primaryBlue,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          fontFamily: 'Segoe UI',
        ),
        iconTheme: IconThemeData(color: primaryBlue),
      ),

      cardTheme: CardThemeData(
        color: surfaceLight,
        elevation: 4,
        shadowColor: primaryBlue.withOpacity(0.1),
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          elevation: 4,
          shadowColor: primaryGreen.withOpacity(0.4),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),

      iconTheme: const IconThemeData(color: primaryGreen),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceLight,
        contentPadding: const EdgeInsets.all(20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primaryGreen, width: 2),
        ),
        prefixIconColor: primaryBlue,
        labelStyle: TextStyle(color: textDark.withOpacity(0.6)),
      ),

      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: primaryBlue,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: TextStyle(
          color: primaryBlue,
          fontWeight: FontWeight.bold,
        ),
        titleLarge: TextStyle(color: primaryBlue, fontWeight: FontWeight.bold),
        bodyLarge: TextStyle(color: primaryBlue),
        bodyMedium: TextStyle(
          color: Color(0xFF2C3E50),
        ), // Slightly darker for readibility
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: primaryGreen,
      scaffoldBackgroundColor:
          Colors.transparent, // Transparent to show gradient
      fontFamily: 'Segoe UI',

      colorScheme: const ColorScheme.dark(
        primary: primaryGreen,
        secondary: primaryBlue,
        surface: surfaceDark,
        background: Colors.transparent,
        onPrimary: Colors.white,
        onSurface: textLight,
        error: Color(0xFFEF5350),
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: textLight,
        elevation: 0,
        centerTitle: true,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: TextStyle(
          color: textLight,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          fontFamily: 'Segoe UI',
        ),
        iconTheme: IconThemeData(color: textLight),
      ),

      cardTheme: CardThemeData(
        color: surfaceDark.withOpacity(
          0.8,
        ), // Semi-transparent for glass effect integration
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.3),
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          elevation: 4,
          shadowColor: Colors.black.withOpacity(0.4),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),

      iconTheme: const IconThemeData(color: primaryGreen),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceDark,
        contentPadding: const EdgeInsets.all(20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primaryGreen, width: 2),
        ),
        prefixIconColor: primaryGreen,
        labelStyle: TextStyle(color: textLight.withOpacity(0.6)),
      ),
    );
  }
}

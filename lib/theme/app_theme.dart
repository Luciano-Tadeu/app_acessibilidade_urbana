import 'package:flutter/material.dart';

class AppTheme {
  // Paleta Tema Claro
  static const Color lightBgPrincipal = Color(0xFFF7FAFC);
  static const Color lightBgSurface = Color(0xFFFFFFFF);
  static const Color lightTextPrimary = Color(0xFF2D3748);
  static const Color lightTextSecondary = Color(0xFF4A5568);
  static const Color lightBrandPrimary = Color(0xFF1A365D);
  static const Color lightBrandHover = Color(0xFF2A4365);
  static const Color lightAlertAction = Color(0xFFF6AD55);
  static const Color lightAlertHover = Color(0xFFDD6B20);
  static const Color lightBorderLine = Color(0xFFE2E8F0);

  // Paleta Tema Escuro
  static const Color darkBgPrincipal = Color(0xFF121212);
  static const Color darkBgSurface = Color(0xFF1A202C);
  static const Color darkTextPrimary = Color(0xFFF7FAFC);
  static const Color darkTextSecondary = Color(0xFFA0AEC0);
  static const Color darkBrandPrimary = Color(0xFF3182CE);
  static const Color darkBrandHover = Color(0xFF63B3ED);
  static const Color darkAlertAction = Color(0xFFFBD38D);
  static const Color darkAlertHover = Color(0xFFF6AD55);
  static const Color darkBorderLine = Color(0xFF2D3748);

  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBgPrincipal,
      cardColor: lightBgSurface,
      colorScheme: const ColorScheme.light(
        primary: lightBrandPrimary,
        secondary: lightAlertAction,
        surface: lightBgSurface,
        onPrimary: Colors.white,
        onSurface: lightTextPrimary,
        outline: lightBorderLine,
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(
          color: lightTextPrimary,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
        titleMedium: TextStyle(
          color: lightTextPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
        bodyLarge: TextStyle(
          color: lightTextPrimary,
          fontSize: 16,
        ),
        bodyMedium: TextStyle(
          color: lightTextSecondary,
          fontSize: 14,
        ),
      ),
      useMaterial3: true,
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBgPrincipal,
      cardColor: darkBgSurface,
      colorScheme: const ColorScheme.dark(
        primary: darkBrandPrimary,
        secondary: darkAlertAction,
        surface: darkBgSurface,
        onPrimary: Colors.black,
        onSurface: darkTextPrimary,
        outline: darkBorderLine,
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(
          color: darkTextPrimary,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
        titleMedium: TextStyle(
          color: darkTextPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
        bodyLarge: TextStyle(
          color: darkTextPrimary,
          fontSize: 16,
        ),
        bodyMedium: TextStyle(
          color: darkTextSecondary,
          fontSize: 14,
        ),
      ),
      useMaterial3: true,
    );
  }
}

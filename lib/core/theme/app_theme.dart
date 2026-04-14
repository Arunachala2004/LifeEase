import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: const Color(0xFFF6F8F4),
    fontFamily: 'Poppins',
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF8FAE9A),
      onPrimary: Colors.white,
      secondary: Color(0xFFA9B8A9),
      onSecondary: Colors.white,
      error: Color(0xFFB42318),
      onError: Colors.white,
      surface: Color(0xFFFDFDFB),
      onSurface: Color(0xFF2E2E2E),
      primaryContainer: Color(0xFFE6EFE8),
      onPrimaryContainer: Color(0xFF31463A),
      secondaryContainer: Color(0xFFE8F0EA),
      onSecondaryContainer: Color(0xFF31463A),
      errorContainer: Color(0xFFFDDDD9),
      onErrorContainer: Color(0xFF5B1310),
      outline: Color(0xFFD1D8D1),
      outlineVariant: Color(0xFFE1E6E1),
      shadow: Color(0x33000000),
      surfaceTint: Color(0xFF8FAE9A),
      inverseSurface: Color(0xFF31463A),
      onInverseSurface: Color(0xFFE5F0F2),
      inversePrimary: Color(0xFF8BD7CA),
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        fontSize: 28,
        height: 1.1,
        letterSpacing: -0.5,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        height: 1.4,
      ),
      labelLarge: TextStyle(
        fontWeight: FontWeight.w600,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        backgroundColor: const Color(0xFF8FAE9A),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: Color(0xFFD1D8D1)),
        foregroundColor: const Color(0xFF2E2E2E),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    iconTheme: const IconThemeData(color: Color(0xFF2E2E2E)),
  );
}

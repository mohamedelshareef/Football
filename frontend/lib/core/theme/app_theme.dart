import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Colors
  static const Color primary = Color(0xFF00C2CC);
  static const Color backgroundLight = Color(0xFFF5F8F8);
  static const Color backgroundDark = Color(0xFF0F2223);
  static const Color surfaceDark = Color(0xFF1B2728);
  static const Color borderDark = Color(0xFF395456);
  static const Color textLight = Color(0xFF9ABABC);
  static const Color textWhite = Colors.white;
  static const Color error = Color(0xFFCF6679);
  static const Color success = Color(0xFF0BDA54);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, Color(0xFF0099A1)],
  );

  static const LinearGradient surfaceGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF26292d), Color(0xFF1c1f22)],
  );

  // Modern Dark Theme
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: backgroundDark,
      primaryColor: primary,
      fontFamily: GoogleFonts.manrope().fontFamily,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        surface: surfaceDark,
        onSurface: textWhite,
        onPrimary: backgroundDark,
      ),

      // Typography
      textTheme: TextTheme(
        displayLarge: GoogleFonts.epilogue(
          color: textWhite,
          fontWeight: FontWeight.bold,
          fontSize: 40,
          height: 1.1,
          letterSpacing: -1.0,
        ),
        displayMedium: GoogleFonts.epilogue(
          color: textWhite,
          fontWeight: FontWeight.bold,
          fontSize: 32,
        ),
        bodyLarge: GoogleFonts.manrope(
          color: textLight,
          fontSize: 18,
          fontWeight: FontWeight.normal,
        ),
        bodyMedium: GoogleFonts.manrope(color: textWhite, fontSize: 16),
        labelLarge: GoogleFonts.epilogue(
          // Button text
          color: backgroundDark,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),

      // Input Decoration (Bento Style)
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF121D1E),
        hintStyle: GoogleFonts.manrope(color: borderDark),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary),
        ),
      ),

      // Elevated Button (Glow Style Base)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: backgroundDark,
          textStyle: GoogleFonts.epilogue(fontWeight: FontWeight.bold),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }
}

extension BlurExtension on BoxDecoration {
  BoxDecoration withBlur({double radius = 0}) {
    return copyWith(
      boxShadow: [
        BoxShadow(
          color: color ?? Colors.transparent,
          blurRadius: radius,
          spreadRadius: radius / 2,
        ),
      ],
    );
  }
}

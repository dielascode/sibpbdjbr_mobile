import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,

      scaffoldBackgroundColor: const Color(0xFFF7F9FC),

      fontFamily: GoogleFonts.montserrat().fontFamily,

      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF12385F),
        brightness: Brightness.light,
      ),

      textTheme: GoogleFonts.montserratTextTheme(),

      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF7F9FC),
        foregroundColor: Color(0xFF25344B),
        elevation: 0,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(8),
          ),
        ),
      ),
    );
  }
}
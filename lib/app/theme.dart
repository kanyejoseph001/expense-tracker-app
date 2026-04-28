import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Brand
  static const navy = Color(0xFF1A2D6B);
  static const primary = Color(0xFF3D5AF1);

  // Background
  static const background = Color(0xFFF2F2F7);
  static const card = Color(0xFFFFFFFF);

  // Text
  static const textPrimary = Color(0xFF1A1A2E);
  static const textSecondary = Color(0xFF8A8A9A);

  // Semantic
  static const income = Color(0xFF00C853);
  static const expense = Color(0xFFE53935);
  static const badge = Color(0xFF2ECC71);

  // Misc
  static const yellow = Color(0xFFFFD95A);
  static const lightBlue = Color(0xFFDDE6FF);
  static const progressRed = Color(0xFFE53935);
}

class AppTheme {
  static ThemeData get light => ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: const ColorScheme.light(
          primary: AppColors.primary,
          secondary: AppColors.navy,
        ),
        textTheme: GoogleFonts.interTextTheme(),
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.card,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
          iconTheme: const IconThemeData(color: AppColors.navy),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        cardTheme: CardThemeData(
          color: AppColors.card,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
}
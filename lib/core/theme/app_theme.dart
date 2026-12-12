import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color primary = Color(0xFFC6F36A);
  static const Color secondary = Color(0xFF183B32);
  static const Color bgDark = Color(0xFF101310);
  static const Color surfaceDark = Color(0xFF1B211C);
  static const Color bgLight = Color(0xFFF6F8F3);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color textPrimaryDark = Color(0xFFF5F7F2);
  static const Color textSecondaryDark = Color(0xFFA2AA9F);
  static const Color textPrimaryLight = Color(0xFF1A1D1A);
  static const Color textSecondaryLight = Color(0xFF5A635A);
}

class AppTheme {
  /// Disable GoogleFonts in tests to avoid async font loading failures.
  static bool useGoogleFonts = true;

  static TextTheme _textTheme(TextTheme base, Color body, Color display) {
    if (!useGoogleFonts) {
      return base.apply(bodyColor: body, displayColor: display);
    }
    try {
      return GoogleFonts.plusJakartaSansTextTheme(base).apply(
        bodyColor: body,
        displayColor: display,
      );
    } catch (_) {
      return base.apply(bodyColor: body, displayColor: display);
    }
  }

  static TextStyle _titleStyle(Color color) {
    const fallback = TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w700,
    );
    if (!useGoogleFonts) return fallback.copyWith(color: color);
    try {
      return GoogleFonts.plusJakartaSans(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: color,
      );
    } catch (_) {
      return fallback.copyWith(color: color);
    }
  }

  static ThemeData lightTheme() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.surfaceLight,
      ),
      scaffoldBackgroundColor: AppColors.bgLight,
    );
    return base.copyWith(
      textTheme: _textTheme(base.textTheme, AppColors.textPrimaryLight, AppColors.textPrimaryLight),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.bgLight,
        foregroundColor: AppColors.textPrimaryLight,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: _titleStyle(AppColors.textPrimaryLight),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceLight,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  static ThemeData darkTheme() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.surfaceDark,
      ),
      scaffoldBackgroundColor: AppColors.bgDark,
    );
    return base.copyWith(
      textTheme: _textTheme(base.textTheme, AppColors.textPrimaryDark, AppColors.textPrimaryDark),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.bgDark,
        foregroundColor: AppColors.textPrimaryDark,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: _titleStyle(AppColors.textPrimaryDark),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceDark,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

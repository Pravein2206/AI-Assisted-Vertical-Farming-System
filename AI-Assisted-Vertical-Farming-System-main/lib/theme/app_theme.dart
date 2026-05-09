import 'package:flutter/material.dart';

class AppColors {
  // Primary palette — deep forest greens with bioluminescent accents
  static const Color primary = Color(0xFF1A7A4A);       // Forest green
  static const Color primaryDark = Color(0xFF0F5C35);   // Deep moss
  static const Color primaryLight = Color(0xFF2EAA6A);  // Leaf green
  static const Color accent = Color(0xFF56FFAB);        // Bioluminescent mint
  static const Color accentWarm = Color(0xFFFFD166);    // Warm amber (light sensor)
  static const Color accentBlue = Color(0xFF38BDF8);    // Water blue
  static const Color accentRed = Color(0xFFFF6B6B);     // Alert red
  static const Color accentOrange = Color(0xFFFF9F45);  // Warning orange

  // Dark mode surfaces
  static const Color darkBg = Color(0xFF0A110D);         // Near-black green
  static const Color darkSurface = Color(0xFF111B14);    // Dark card
  static const Color darkCard = Color(0xFF172119);       // Slightly lighter card
  static const Color darkBorder = Color(0xFF243329);     // Subtle border
  static const Color darkDivider = Color(0xFF1E2D22);    // Divider

  // Light mode surfaces
  static const Color lightBg = Color(0xFFF0F7F2);        // Soft mint-white
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFF5FAF6);
  static const Color lightBorder = Color(0xFFD4E8DA);

  // Text
  static const Color textPrimaryDark = Color(0xFFE8F5EC);
  static const Color textSecondaryDark = Color(0xFF7BAF8A);
  static const Color textPrimaryLight = Color(0xFF0D2016);
  static const Color textSecondaryLight = Color(0xFF4A7A5C);
}

class AppTheme {
  static ThemeData dark() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBg,
      primaryColor: AppColors.primary,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.darkSurface,
        error: AppColors.accentRed,
        onPrimary: Colors.white,
        onSecondary: AppColors.darkBg,
        onSurface: AppColors.textPrimaryDark,
      ),
      fontFamily: 'Helvetica',
      cardTheme: CardThemeData(
        color: AppColors.darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.darkBorder, width: 1),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimaryDark,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        iconTheme: IconThemeData(color: AppColors.textPrimaryDark),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(color: AppColors.textPrimaryDark, fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -1),
        displayMedium: TextStyle(color: AppColors.textPrimaryDark, fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.5),
        titleLarge: TextStyle(color: AppColors.textPrimaryDark, fontSize: 18, fontWeight: FontWeight.w700),
        titleMedium: TextStyle(color: AppColors.textPrimaryDark, fontSize: 16, fontWeight: FontWeight.w600),
        titleSmall: TextStyle(color: AppColors.textSecondaryDark, fontSize: 13, fontWeight: FontWeight.w500, letterSpacing: 0.5),
        bodyLarge: TextStyle(color: AppColors.textPrimaryDark, fontSize: 15),
        bodyMedium: TextStyle(color: AppColors.textSecondaryDark, fontSize: 13),
        labelLarge: TextStyle(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,
        indicatorColor: AppColors.primary.withValues(alpha: 0.3),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondaryDark),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.accent, size: 24);
          }
          return const IconThemeData(color: AppColors.textSecondaryDark, size: 22);
        }),
      ),
    );
  }

  static ThemeData light() {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lightBg,
      primaryColor: AppColors.primary,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.primaryLight,
        surface: AppColors.lightSurface,
        error: AppColors.accentRed,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.textPrimaryLight,
      ),
      fontFamily: 'Helvetica',
      cardTheme: CardThemeData(
        color: AppColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.lightBorder, width: 1),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimaryLight,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        iconTheme: IconThemeData(color: AppColors.textPrimaryLight),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(color: AppColors.textPrimaryLight, fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -1),
        displayMedium: TextStyle(color: AppColors.textPrimaryLight, fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.5),
        titleLarge: TextStyle(color: AppColors.textPrimaryLight, fontSize: 18, fontWeight: FontWeight.w700),
        titleMedium: TextStyle(color: AppColors.textPrimaryLight, fontSize: 16, fontWeight: FontWeight.w600),
        titleSmall: TextStyle(color: AppColors.textSecondaryLight, fontSize: 13, fontWeight: FontWeight.w500, letterSpacing: 0.5),
        bodyLarge: TextStyle(color: AppColors.textPrimaryLight, fontSize: 15),
        bodyMedium: TextStyle(color: AppColors.textSecondaryLight, fontSize: 13),
        labelLarge: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.lightSurface,
        indicatorColor: AppColors.primary.withValues(alpha: 0.12),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondaryLight),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.primary, size: 24);
          }
          return const IconThemeData(color: AppColors.textSecondaryLight, size: 22);
        }),
      ),
    );
  }
}

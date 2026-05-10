import 'package:flutter/material.dart';

// All app-wide constants in one file.
// Change API_BASE_URL here to switch between local dev and production.

class AppConstants {
  // For Android emulator: 10.0.2.2 maps to localhost on the host machine
  // For real device on same WiFi: use your computer's IP (e.g., 192.168.1.5)
  // For production: replace with your deployed server URL
  static const String apiBaseUrl = 'http://10.0.2.2:8080/api';

  // WebSocket URL for real-time job notifications
  static const String wsUrl = 'http://10.0.2.2:8080/ws';

  // Keys used with SharedPreferences to persist user session
  static const String tokenKey = 'jwt_token';
  static const String userIdKey = 'user_id';
  static const String userRoleKey = 'user_role';
  static const String userNameKey = 'user_name';

  static const String appName = 'ShramikLink';
  static const double platformFeePercent = 0.05; // 5%
}

// ShramikLink brand colors — teal/dark theme
class AppColors {
  static const Color primary = Color(0xFF00D1C1);       // Teal - main brand color
  static const Color primaryDark = Color(0xFF00A896);   // Darker teal
  static const Color background = Color(0xFF1A1F2E);    // Dark navy background
  static const Color surface = Color(0xFF242937);       // Card/surface color
  static const Color surfaceLight = Color(0xFF2E3447);  // Slightly lighter surface
  static const Color textPrimary = Color(0xFFFFFFFF);   // White text
  static const Color textSecondary = Color(0xFFB0B8CC); // Gray text
  static const Color textHint = Color(0xFF717177);      // Hint/placeholder text
  static const Color error = Color(0xFFFF4D4D);         // Red for errors
  static const Color success = Color(0xFF4CAF50);       // Green for success
  static const Color warning = Color(0xFFFFB300);       // Amber for warnings
  static const Color divider = Color(0xFF2E3447);       // Subtle dividers
}

// App-wide text styles using Google Fonts
// Poppins: headings (geometric, modern feel)
// NotoSans: body text (supports Hindi/Devanagari characters)
// Using system fonts — avoids network call on emulator
class AppTextStyles {
  static TextStyle headline1 = const TextStyle(
      fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary,
      fontFamily: 'sans-serif-medium');

  static TextStyle headline2 = const TextStyle(
      fontSize: 22, fontWeight: FontWeight.w600, color: AppColors.textPrimary,
      fontFamily: 'sans-serif-medium');

  static TextStyle headline3 = const TextStyle(
      fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary,
      fontFamily: 'sans-serif-medium');

  static TextStyle body = const TextStyle(
      fontSize: 14, fontWeight: FontWeight.normal, color: AppColors.textPrimary);

  static TextStyle bodySecondary = const TextStyle(
      fontSize: 14, fontWeight: FontWeight.normal, color: AppColors.textSecondary);

  static TextStyle caption = const TextStyle(
      fontSize: 12, fontWeight: FontWeight.normal, color: AppColors.textSecondary);

  static TextStyle button = const TextStyle(
      fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary,
      fontFamily: 'sans-serif-medium');

  static TextStyle price = const TextStyle(
      fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary,
      fontFamily: 'sans-serif-medium');
}

// Central MaterialTheme — applied to the whole app in main.dart
// All Flutter 3.x / Material 3 compatible API names used here
ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,

    // ColorScheme.dark: 'background' was deprecated in Flutter 3.18.
    // Use 'surface' for the scaffold background color instead,
    // and set scaffoldBackgroundColor separately (which overrides it).
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      surface: AppColors.surface,   // replaces deprecated 'background'
      error: AppColors.error,
    ),

    // Scaffold (screen) background — set explicitly so it's independent of colorScheme
    scaffoldBackgroundColor: AppColors.background,

    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: AppTextStyles.headline3,
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.black,
        minimumSize: const Size(double.infinity, 54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: AppTextStyles.button,
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceLight,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      hintStyle: const TextStyle(color: AppColors.textHint),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    ),

    // Flutter 3.7+: 'CardTheme' renamed to 'CardThemeData' for ThemeData
    cardTheme: CardThemeData(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
    ),

    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.surface,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textHint,
      type: BottomNavigationBarType.fixed,
    ),
  );
}

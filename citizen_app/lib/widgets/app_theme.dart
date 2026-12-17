/// widgets/app_theme.dart
/// ─────────────────────
/// Centralized colors and theme used throughout the app.

import 'package:flutter/material.dart';

class AppColors {
  static const primary     = Color(0xFF0D47A1); // Deep electric blue
  static const secondary   = Color(0xFFFFC107); // Amber / warning yellow
  static const accent      = Color(0xFF00BCD4); // Cyan
  static const danger      = Color(0xFFD32F2F); // Red
  static const success     = Color(0xFF2E7D32); // Green
  static const background  = Color(0xFFF5F7FF); // Very light blue-grey
  static const card        = Color(0xFFFFFFFF);
  static const textPrimary = Color(0xFF1A1A2E);
  static const textGrey    = Color(0xFF757575);
}

/// Returns a color for a given complaint status string
Color statusColor(String status) {
  switch (status) {
    case 'PENDING':        return Colors.orange;
    case 'ASSIGNED':       return Colors.blue;
    case 'IN_PROGRESS':    return Colors.purple;
    case 'RESOLVED':       return Colors.green;
    case 'SENT_TO_OFFICE': return Colors.teal;
    default:               return Colors.grey;
  }
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary:   AppColors.primary,
      secondary: AppColors.secondary,
    ),
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        elevation: 2,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDDE0F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDDE0F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.danger),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: AppColors.card,
    ),
  );
}

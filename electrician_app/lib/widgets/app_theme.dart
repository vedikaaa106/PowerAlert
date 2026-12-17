/// widgets/app_theme.dart
/// ─────────────────────────────────────────────
/// Electrician app uses a bold Orange/Amber theme
/// to visually separate it from the blue User app.

import 'package:flutter/material.dart';

class EColors {
  static const primary     = Color(0xFFE65100); // Deep Orange
  static const secondary   = Color(0xFFFFC107); // Amber
  static const accent      = Color(0xFFFF8F00); // Amber Dark
  static const success     = Color(0xFF2E7D32); // Green
  static const danger      = Color(0xFFC62828); // Red
  static const background  = Color(0xFFFFF8F5); // Warm off-white
  static const card        = Color(0xFFFFFFFF);
  static const textPrimary = Color(0xFF1C1B1F);
  static const textGrey    = Color(0xFF757575);
  static const online      = Color(0xFF2E7D32);
  static const offline     = Color(0xFFC62828);
}

Color jobStatusColor(String status) {
  switch (status) {
    case 'PENDING':   return Colors.orange;
    case 'ACCEPTED':  return Colors.blue;
    case 'COMPLETED': return Colors.green;
    case 'REJECTED':  return Colors.grey;
    default:          return Colors.grey;
  }
}

String jobStatusLabel(String status) {
  switch (status) {
    case 'PENDING':   return 'New Job';
    case 'ACCEPTED':  return 'In Progress';
    case 'COMPLETED': return 'Completed';
    case 'REJECTED':  return 'Missed';
    default:          return status;
  }
}

ThemeData buildElectricianTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: EColors.primary,
      primary:   EColors.primary,
      secondary: EColors.secondary,
    ),
    scaffoldBackgroundColor: EColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: EColors.primary,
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
        backgroundColor: EColors.primary,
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
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: EColors.primary, width: 2),
      ),
    ),
    cardTheme: CardTheme(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: EColors.card,
    ),
  );
}

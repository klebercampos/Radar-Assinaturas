import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryGreen = Color(0xFF1F9D63);
  static const Color scaffoldBackground = Color(0xFFF8FAFC);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color cardBorder = Color(0xFFE5E7EB);
  static const Color darkImpactCard = Color(0xFF1E2229);

  // KPI pastel cards
  static const Color kpiMonthlyBg = Color(0xFFECFDF5);
  static const Color kpiYearlyBg = Color(0xFFEFF6FF);
  static const Color kpiActiveBg = Color(0xFFF5F3FF);
  static const Color kpiImpactBg = Color(0xFFFEF2F2);
  static const Color kpiYearlyIcon = Color(0xFF3B82F6);
  static const Color kpiActiveIcon = Color(0xFF8B5CF6);
  static const Color kpiImpactIcon = Color(0xFFEF4444);
  static const Color kpiImpactValue = Color(0xFFDC2626);

  // Status semantic
  static const Color essencial = Color(0xFF16A34A);
  static const Color essencialBg = Color(0xFFDCFCE7);
  static const Color opcional = Color(0xFFF59E0B);
  static const Color opcionalBg = Color(0xFFFEF3C7);
  static const Color desperdicio = Color(0xFFEF4444);
  static const Color desperdicioBg = Color(0xFFFEE2E2);

  static const Color textMuted = Color(0xFF6B7280);
  static const Color textDark = Color(0xFF111827);
}

class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryGreen,
      primary: AppColors.primaryGreen,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.scaffoldBackground,
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        backgroundColor: AppColors.scaffoldBackground,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.cardSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.cardBorder),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primaryGreen, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.cardBorder),
    );
  }
}

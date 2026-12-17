import 'package:flutter/material.dart';

/// Approved SANAD visual palette (from docs/REVIEW-AND-CONCEPT.md).
class SanadColors {
  SanadColors._();

  static const Color navyBackground = Color(0xFF0B1F3A);
  static const Color cardSurface = Color(0xFF12294D);
  static const Color cardBorder = Color(0xFF1E3A63);
  static const Color primaryBlue = Color(0xFF1E88E5);
  static const Color neonCyan = Color(0xFF00C2FF);

  static const Color readyGreen = Color(0xFF22C55E);
  static const Color warningAmber = Color(0xFFF59E0B);
  static const Color dangerRed = Color(0xFFEF4444);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9FB3C8);
}

ThemeData buildSanadTheme() {
  const colorScheme = ColorScheme.dark(
    primary: SanadColors.primaryBlue,
    secondary: SanadColors.neonCyan,
    surface: SanadColors.cardSurface,
    error: SanadColors.dangerRed,
    onPrimary: SanadColors.textPrimary,
    onSecondary: SanadColors.navyBackground,
    onSurface: SanadColors.textPrimary,
    onError: SanadColors.textPrimary,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: SanadColors.navyBackground,
    cardColor: SanadColors.cardSurface,
    appBarTheme: const AppBarTheme(
      backgroundColor: SanadColors.navyBackground,
      foregroundColor: SanadColors.textPrimary,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: SanadColors.textPrimary,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: SanadColors.cardSurface,
      indicatorColor: SanadColors.primaryBlue.withOpacity(0.28),
      height: 70,
      labelTextStyle: MaterialStateProperty.resolveWith((states) {
        final isSelected = states.contains(MaterialState.selected);
        return TextStyle(
          color: isSelected ? SanadColors.neonCyan : SanadColors.textSecondary,
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        );
      }),
      iconTheme: MaterialStateProperty.resolveWith((states) {
        final isSelected = states.contains(MaterialState.selected);
        return IconThemeData(
          color: isSelected ? SanadColors.neonCyan : SanadColors.textSecondary,
          size: 26,
        );
      }),
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        color: SanadColors.textPrimary,
        fontSize: 24,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: TextStyle(
        color: SanadColors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: TextStyle(
        color: SanadColors.textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: TextStyle(
        color: SanadColors.textPrimary,
        fontSize: 15,
      ),
      bodyMedium: TextStyle(
        color: SanadColors.textSecondary,
        fontSize: 14,
      ),
    ),
  );
}

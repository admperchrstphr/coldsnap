import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// ColdSnap theme configuration
/// Provides a calm, friendly, professional look with lavender/ice cream aesthetics
class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => _buildTheme(ThemeMode.light);

  static ThemeData get darkTheme => _buildTheme(ThemeMode.dark);

  static ThemeData _buildTheme(ThemeMode mode) {
    final isDark = mode == ThemeMode.dark;
    final scaffoldBg = isDark ? AppColors.darkBackground : AppColors.softLavenderBackground;
    final surface = isDark ? AppColors.darkSurface : AppColors.white;
    final surfaceVariant = isDark ? AppColors.darkSurfaceVariant : AppColors.softLavender;
    final primary = isDark ? AppColors.darkThemePrimary : AppColors.primaryLavender;
    final onPrimary = isDark ? AppColors.darkBackground : AppColors.white;
    final onSurface = isDark ? AppColors.darkText : AppColors.primaryText;
    final onSecondary = isDark ? AppColors.darkText : AppColors.primaryText;
    final secondaryText = isDark ? AppColors.darkSecondaryText : AppColors.secondaryText;
    final divider = isDark ? AppColors.darkSurfaceVariant : AppColors.lightLavender;
    final inputFill = isDark ? AppColors.darkSurface : AppColors.white;
    final inputBorder = isDark ? AppColors.darkSurfaceVariant : AppColors.lightLavender;

    // Build text theme that adapts to light/dark
    final textTheme = _buildTextTheme(isDark, onSurface, secondaryText);

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Nunito',
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: scaffoldBg,
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: primary,
        secondary: surfaceVariant,
        surface: surface,
        error: AppColors.danger,
        onPrimary: onPrimary,
        onSecondary: onSecondary,
        onSurface: onSurface,
        onError: AppColors.white,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: onSurface,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.headlineMedium,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: BorderSide(color: primary, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: primary,
            width: 2,
          ),
        ),
        hintStyle: textTheme.bodySmall?.copyWith(color: secondaryText),
        labelStyle: textTheme.bodyMedium?.copyWith(color: secondaryText),
      ),
      dividerTheme: DividerThemeData(
        color: divider,
        thickness: 1,
      ),
    );
  }

  static TextTheme _buildTextTheme(bool isDark, Color onSurface, Color secondaryText) {
    final Color primaryTextColor = onSurface;
    final Color secondaryTextColor = secondaryText;

    return TextTheme(
      // Display styles
      displayLarge: GoogleFonts.nunito(
        fontSize: 57, fontWeight: FontWeight.w400, color: primaryTextColor,
      ),
      displayMedium: GoogleFonts.nunito(
        fontSize: 45, fontWeight: FontWeight.w400, color: primaryTextColor,
      ),
      displaySmall: GoogleFonts.nunito(
        fontSize: 36, fontWeight: FontWeight.w400, color: primaryTextColor,
      ),
      // Headline styles
      headlineLarge: GoogleFonts.nunito(
        fontSize: 32, fontWeight: FontWeight.w700, color: primaryTextColor,
      ),
      headlineMedium: GoogleFonts.nunito(
        fontSize: 28, fontWeight: FontWeight.w700, color: primaryTextColor,
      ),
      headlineSmall: GoogleFonts.nunito(
        fontSize: 24, fontWeight: FontWeight.w600, color: primaryTextColor,
      ),
      // Title styles
      titleLarge: GoogleFonts.nunito(
        fontSize: 22, fontWeight: FontWeight.w600, color: primaryTextColor,
      ),
      titleMedium: GoogleFonts.nunito(
        fontSize: 16, fontWeight: FontWeight.w600, color: primaryTextColor,
      ),
      titleSmall: GoogleFonts.nunito(
        fontSize: 14, fontWeight: FontWeight.w600, color: primaryTextColor,
      ),
      // Body styles
      bodyLarge: GoogleFonts.nunito(
        fontSize: 16, fontWeight: FontWeight.w400, color: primaryTextColor,
      ),
      bodyMedium: GoogleFonts.nunito(
        fontSize: 14, fontWeight: FontWeight.w400, color: primaryTextColor,
      ),
      bodySmall: GoogleFonts.nunito(
        fontSize: 12, fontWeight: FontWeight.w400, color: secondaryTextColor,
      ),
      // Label styles
      labelLarge: GoogleFonts.nunito(
        fontSize: 16, fontWeight: FontWeight.w600, color: primaryTextColor,
      ),
      labelMedium: GoogleFonts.nunito(
        fontSize: 14, fontWeight: FontWeight.w500, color: primaryTextColor,
      ),
      labelSmall: GoogleFonts.nunito(
        fontSize: 12, fontWeight: FontWeight.w500, color: secondaryTextColor,
      ),
    );
  }
}

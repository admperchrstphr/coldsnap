import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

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
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: onSurface,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTextStyles.pageTitle,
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
          textStyle: AppTextStyles.button,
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
          textStyle: AppTextStyles.button,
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
        hintStyle: AppTextStyles.bodySecondary.copyWith(color: secondaryText),
        labelStyle: AppTextStyles.body.copyWith(color: secondaryText),
      ),
      dividerTheme: DividerThemeData(
        color: divider,
        thickness: 1,
      ),
    );
  }
}

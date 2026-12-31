import 'package:flutter/material.dart';
import 'app_colors.dart';

/// ColdSnap theme configuration
/// Provides a calm, friendly, professional look with lavender/ice cream aesthetics
class AppTheme {
  AppTheme._();

  // Shared shape tokens so buttons and inputs feel like one family.
  static const double _controlRadius = 16;
  static const double _buttonHeight = 52;

  static ThemeData get lightTheme => _buildTheme(ThemeMode.light);

  static ThemeData get darkTheme => _buildTheme(ThemeMode.dark);

  static ThemeData _buildTheme(ThemeMode mode) {
    final isDark = mode == ThemeMode.dark;
    final scaffoldBg = isDark
        ? AppColors.darkBackground
        : AppColors.softLavenderBackground;
    final surface = isDark ? AppColors.darkSurface : AppColors.white;
    final surfaceVariant = isDark
        ? AppColors.darkSurfaceVariant
        : AppColors.softLavender;
    final primary = isDark
        ? AppColors.darkThemePrimary
        : AppColors.actionLavender;
    final onPrimary = isDark ? AppColors.darkBackground : AppColors.white;
    final onSurface = isDark ? AppColors.darkText : AppColors.primaryText;
    final onSecondary = isDark ? AppColors.darkText : AppColors.primaryText;
    final secondaryText = isDark
        ? AppColors.darkSecondaryText
        : AppColors.secondaryText;
    final divider = isDark
        ? AppColors.darkSurfaceVariant
        : AppColors.lightLavender;
    final inputFill = isDark ? AppColors.darkSurface : AppColors.white;
    final inputBorder = isDark
        ? AppColors.darkSurfaceVariant
        : AppColors.lightLavender;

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
        error: isDark ? AppColors.danger : AppColors.dangerText,
        onPrimary: onPrimary,
        onSecondary: onSecondary,
        onSurface: onSurface,
        onSurfaceVariant: secondaryText,
        onError: isDark ? AppColors.darkBackground : AppColors.white,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: onSurface,
        elevation: 0,
        // Keep the bar flat when content scrolls under it.
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w800,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          elevation: 0,
          minimumSize: const Size(0, _buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_controlRadius),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: BorderSide(color: primary, width: 1.5),
          minimumSize: const Size(0, _buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_controlRadius),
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
          borderRadius: BorderRadius.circular(_controlRadius),
          borderSide: BorderSide(color: inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_controlRadius),
          borderSide: BorderSide(color: inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_controlRadius),
          borderSide: BorderSide(color: primary, width: 2),
        ),
        hintStyle: textTheme.bodySmall?.copyWith(color: secondaryText),
        labelStyle: textTheme.bodyMedium?.copyWith(color: secondaryText),
      ),
      dividerTheme: DividerThemeData(color: divider, thickness: 1),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        elevation: 2,
        highlightElevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_controlRadius + 4),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_controlRadius),
        ),
      ),
    );
  }

  static TextTheme _buildTextTheme(
    bool isDark,
    Color onSurface,
    Color secondaryText,
  ) {
    final Color primaryTextColor = onSurface;
    final Color secondaryTextColor = secondaryText;

    return TextTheme(
      // Display styles
      displayLarge: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 57,
        fontWeight: FontWeight.w400,
        color: primaryTextColor,
      ),
      displayMedium: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 45,
        fontWeight: FontWeight.w400,
        color: primaryTextColor,
      ),
      displaySmall: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 36,
        fontWeight: FontWeight.w400,
        color: primaryTextColor,
      ),
      // Headline styles
      headlineLarge: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: primaryTextColor,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: primaryTextColor,
      ),
      headlineSmall: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: primaryTextColor,
      ),
      // Title styles
      titleLarge: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: primaryTextColor,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: primaryTextColor,
      ),
      titleSmall: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: primaryTextColor,
      ),
      // Body styles
      bodyLarge: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: primaryTextColor,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: primaryTextColor,
      ),
      bodySmall: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: secondaryTextColor,
      ),
      // Label styles
      labelLarge: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: primaryTextColor,
      ),
      labelMedium: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: primaryTextColor,
      ),
      labelSmall: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: secondaryTextColor,
      ),
    );
  }
}

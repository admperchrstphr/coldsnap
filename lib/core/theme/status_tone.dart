import 'package:flutter/material.dart';
import 'app_colors.dart';

/// The meaning behind a status color. Each tone has a soft background and a
/// text color that stays readable on it, in both light and dark themes.
enum StatusTone {
  success,
  warning,
  danger,
  neutral;

  Color background(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return switch (this) {
      success => isDark ? AppColors.darkSuccessSurface : AppColors.softMint,
      warning => isDark ? AppColors.darkWarningSurface : AppColors.softYellow,
      danger => isDark ? AppColors.darkDangerSurface : AppColors.softRed,
      neutral =>
        isDark ? AppColors.darkSurfaceVariant : AppColors.lightLavender,
    };
  }

  Color foreground(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return switch (this) {
      success => isDark ? AppColors.success : AppColors.successText,
      warning => isDark ? AppColors.warning : AppColors.warningText,
      danger => isDark ? AppColors.danger : AppColors.dangerText,
      neutral => isDark ? AppColors.darkText : AppColors.darkLavender,
    };
  }
}

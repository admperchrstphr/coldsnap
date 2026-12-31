import 'package:flutter/material.dart';

/// ColdSnap color palette
/// Soft, friendly, calm colors inspired by ice cream and frost aesthetics
class AppColors {
  AppColors._();

  // Primary lavender palette
  static const Color primaryLavender = Color(0xFF9B7EBD);
  static const Color darkLavender = Color(0xFF6F4E8C);

  // The brand lavender is too pale behind white text (about 3.4:1). This
  // slightly deeper shade passes 4.5:1, so buttons, links, and active icons
  // use it. Keep primaryLavender for decoration.
  static const Color actionLavender = Color(0xFF7F5FA6);
  static const Color lightLavender = Color(0xFFEDE7F6);

  // Background colors
  static const Color softLavenderBackground = Color(0xFFF8F6FC);
  static const Color cream = Color(0xFFFFF9F0);
  static const Color white = Color(0xFFFFFFFF);

  // Soft pastel accent colors
  static const Color softLavender = Color(0xFFCDB9E8);
  static const Color softPink = Color(0xFFF5D6E8);
  static const Color softBlue = Color(0xFFD7EAF7);
  static const Color softMint = Color(0xFFDDF2E5);
  static const Color softYellow = Color(0xFFFFF1C7);

  // Text colors
  static const Color primaryText = Color(0xFF2D2733);
  static const Color secondaryText = Color(0xFF6F6875);

  // Semantic colors
  static const Color success = Color(0xFF86C99A);
  static const Color warning = Color(0xFFF2C879);
  static const Color danger = Color(0xFFE99A9A);

  // Readable text on the pastel and white surfaces above
  static const Color successText = Color(0xFF2F6B43);
  static const Color warningText = Color(0xFF7A5410);
  static const Color dangerText = Color(0xFFA63A44);

  // Tinted status surfaces for the dark theme
  static const Color darkSuccessSurface = Color(0xFF24392C);
  static const Color darkWarningSurface = Color(0xFF40351F);
  static const Color darkDangerSurface = Color(0xFF45282D);
  static const Color softRed = Color(0xFFFBE3E3);

  // Dark theme colors
  static const Color darkBackground = Color(0xFF1A1620);
  static const Color darkSurface = Color(0xFF2A2433);
  static const Color darkSurfaceVariant = Color(0xFF352E40);
  static const Color darkText = Color(0xFFEDE7F6);
  static const Color darkSecondaryText = Color(0xFFB8B0C4);
  static const Color darkThemePrimary = Color(0xFFB89DD6);
}

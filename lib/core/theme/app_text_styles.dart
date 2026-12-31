import 'package:flutter/material.dart';

/// ColdSnap typography using Nunito (primary) and Quicksand (friendly accents)
///
/// These styles provide font family, size, and weight.
/// Colors are inherited from the app's Theme (textTheme) so they adapt to light/dark automatically.
/// Use like: Text('Title', style: AppTextStyles.pageTitle.merge(Theme.of(context).textTheme.headlineMedium))
class AppTextStyles {
  AppTextStyles._();

  // Page titles - prominent, friendly
  static const TextStyle pageTitle = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 28,
    fontWeight: FontWeight.w700,
  );

  // Section titles within pages
  static const TextStyle sectionTitle = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 20,
    fontWeight: FontWeight.w700,
  );

  // Product names, list items
  static const TextStyle productName = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  // Body text
  static const TextStyle body = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 14,
    fontWeight: FontWeight.w400,
  );

  // Secondary body text
  static const TextStyle bodySecondary = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 14,
    fontWeight: FontWeight.w400,
  );

  // Buttons
  static const TextStyle button = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  // Prices, quantities, numbers
  static const TextStyle number = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 18,
    fontWeight: FontWeight.w700,
  );

  // Friendly accents for headings or short labels (Quicksand)
  static const TextStyle friendlyAccent = TextStyle(
    fontFamily: 'Quicksand',
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  // Caption text
  static const TextStyle caption = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 12,
    fontWeight: FontWeight.w400,
  );
}

/// Softens a style for supporting text, using the current theme so it stays
/// readable in both light and dark mode.
extension MutedTextStyle on TextStyle {
  TextStyle muted(BuildContext context) =>
      copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
}

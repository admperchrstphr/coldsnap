import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'clay_icon.dart';

/// The ice cream picture for one product. The pastel behind it comes from the
/// name, so a product keeps the same color on every screen.
class ProductAvatar extends StatelessWidget {
  static const List<Color> _tints = [
    AppColors.softPink,
    AppColors.softBlue,
    AppColors.softMint,
    AppColors.softYellow,
    AppColors.lightLavender,
  ];

  final String name;
  final double size;

  const ProductAvatar({super.key, required this.name, this.size = 52});

  @override
  Widget build(BuildContext context) {
    final sum = name.toLowerCase().codeUnits.fold(0, (a, b) => a + b);
    return ClayIconTile(
      ClayIcons.iceCream,
      size: size,
      tint: _tints[sum % _tints.length],
    );
  }
}

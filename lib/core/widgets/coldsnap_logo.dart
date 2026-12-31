import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The ColdSnap logo: a popsicle snapped in two.
///
/// The drawing lives in `assets/brand/coldsnap_logo.svg`. After changing it,
/// run `flutter test tool/render_brand_test.dart` to refresh the app icons.
class ColdSnapLogo extends StatelessWidget {
  static const String assetPath = 'assets/brand/coldsnap_logo.svg';

  final double size;

  const ColdSnapLogo({super.key, this.size = 96});

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      assetPath,
      width: size,
      height: size,
      semanticsLabel: 'ColdSnap',
    );
  }
}

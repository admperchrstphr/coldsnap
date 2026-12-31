import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The ColdSnap claymorphism icon set.
///
/// Each value maps to an SVG in `assets/icons/`. To add a new icon, drop a
/// `clay_<name>.svg` file into that folder and add a value here.
enum ClayIcons {
  home('clay_home'),
  inventory('clay_inventory'),
  scan('clay_scan'),
  shipments('clay_shipments'),
  more('clay_more'),
  receipt('clay_receipt'),
  settings('clay_settings'),
  bell('clay_bell'),
  iceCream('clay_ice_cream'),
  user('clay_user'),
  camera('clay_camera'),
  gallery('clay_gallery'),
  add('clay_add'),
  logout('clay_logout'),
  store('clay_store'),
  success('clay_success'),
  warning('clay_warning'),
  snowflake('clay_snowflake');

  final String fileName;

  const ClayIcons(this.fileName);

  String get assetPath => 'assets/icons/$fileName.svg';
}

/// Shows one ColdSnap clay icon.
///
/// The icons keep their own pastel colors, so there is no `color` parameter.
/// Use [muted] for an inactive state (for example, unselected nav tabs).
class ClayIcon extends StatelessWidget {
  final ClayIcons icon;
  final double size;
  final bool muted;

  /// Read by screen readers. Leave null when a text label sits next to it.
  final String? semanticLabel;

  // Unselected icons stay recognizable but step back visually.
  static const double _mutedOpacity = 0.6;

  const ClayIcon(
    this.icon, {
    super.key,
    this.size = 24,
    this.muted = false,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final picture = SvgPicture.asset(
      icon.assetPath,
      width: size,
      height: size,
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );

    if (!muted) return picture;
    return Opacity(opacity: _mutedOpacity, child: picture);
  }
}

/// A clay icon sitting on a pale rounded tile.
///
/// Clay icons look muddy on mid-tone backgrounds, so the tile defaults to a
/// very light tint. Pass [tint] for a different pastel (e.g. mint for success).
class ClayIconTile extends StatelessWidget {
  final ClayIcons icon;
  final double size;
  final Color? tint;

  const ClayIconTile(this.icon, {super.key, this.size = 52, this.tint});

  // Icon fills ~72% of the tile so the clay shadow stays inside it.
  static const double _iconRatio = 0.72;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background =
        tint ??
        (isDark ? AppColors.darkSurfaceVariant : AppColors.lightLavender);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      alignment: Alignment.center,
      child: ClayIcon(icon, size: size * _iconRatio),
    );
  }
}

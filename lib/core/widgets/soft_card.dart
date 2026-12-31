import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// The standard ColdSnap surface: white, very rounded, with a soft
/// lavender-tinted shadow instead of Material's grey elevation.
///
/// Use it for list rows, action cards, and grouped content so every screen
/// shares one card look. Pass [onTap] to make the whole card tappable.
class SoftCard extends StatelessWidget {
  static const double radius = 22;

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  /// Overrides the surface color (e.g. a tinted selected state).
  final Color? color;

  const SoftCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderRadius = BorderRadius.circular(radius);

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: softShadow(isDark),
      ),
      child: Material(
        color: color ?? colorScheme.surface,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }

  /// Shared shadow so non-card surfaces (nav bar, hero) match the cards.
  static List<BoxShadow> softShadow(bool isDark) => [
    BoxShadow(
      color: isDark
          ? Colors.black.withValues(alpha: 0.35)
          : AppColors.darkLavender.withValues(alpha: 0.08),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];
}

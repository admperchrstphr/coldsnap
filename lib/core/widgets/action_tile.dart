import 'package:flutter/material.dart';
import '../theme/app_text_styles.dart';
import 'clay_icon.dart';
import 'soft_card.dart';

/// One tappable row on the More and Settings screens.
class ActionTile extends StatelessWidget {
  final ClayIcons icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  /// Replaces the arrow, for example with a switch.
  final Widget? trailing;
  final bool showChevron;

  const ActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    // Read out as one item, so a switch is announced with its title.
    return MergeSemantics(
      child: SoftCard(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        onTap: onTap,
        child: Row(
          children: [
            ClayIconTile(icon, size: 48),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.productName),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodySecondary.muted(context),
                  ),
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else if (showChevron)
              Icon(
                Icons.chevron_right_rounded,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
          ],
        ),
      ),
    );
  }
}

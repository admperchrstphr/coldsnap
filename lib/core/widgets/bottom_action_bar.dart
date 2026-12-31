import 'package:flutter/material.dart';
import 'soft_card.dart';

/// Holds a screen's main action at the bottom, within thumb reach.
/// Pass it to [Scaffold.bottomNavigationBar].
class BottomActionBar extends StatelessWidget {
  final Widget child;

  const BottomActionBar({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(SoftCard.radius),
        ),
        boxShadow: SoftCard.softShadow(isDark),
      ),
      child: SafeArea(
        top: false,
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    );
  }
}

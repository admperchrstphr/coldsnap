import 'package:flutter/material.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/inventory/presentation/inventory_screen.dart';
import '../../features/scan_receipt/presentation/scan_screen.dart';
import '../../features/shipments/presentation/shipments_screen.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../theme/app_colors.dart';
import 'action_tile.dart';
import 'clay_icon.dart';
import 'soft_card.dart';
import '../theme/app_text_styles.dart';

/// Main navigation shell with bottom navigation bar
/// Provides navigation between Home, Inventory, Scan, Shipments, and More tabs
class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    InventoryScreen(),
    ScanScreen(),
    ShipmentsScreen(),
    _MoreScreen(),
  ];

  // Order must match [_screens].
  static const List<({ClayIcons icon, String label})> _tabs = [
    (icon: ClayIcons.home, label: 'Home'),
    (icon: ClayIcons.inventory, label: 'Inventory'),
    (icon: ClayIcons.scan, label: 'Scan'),
    (icon: ClayIcons.shipments, label: 'Shipments'),
    (icon: ClayIcons.more, label: 'More'),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Android Back returns to Home first, and only then leaves the app.
    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onTabSelected(0);
      },
      child: Scaffold(
        body: _screens[_currentIndex],
        // Floating rounded bar: sits above the page with a soft shadow.
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(28),
              boxShadow: SoftCard.softShadow(isDark),
            ),
            child: Row(
              children: [
                for (var i = 0; i < _tabs.length; i++)
                  Expanded(
                    child: _NavItem(
                      icon: _tabs[i].icon,
                      label: _tabs[i].label,
                      isSelected: _currentIndex == i,
                      onTap: () => _onTabSelected(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onTabSelected(int index) {
    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
      });
    }
  }
}

/// Navigation item widget for the bottom nav bar
class _NavItem extends StatelessWidget {
  final ClayIcons icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            // Selected tab gets a pale lavender pill behind it.
            color: isSelected
                ? colorScheme.primary.withValues(alpha: 0.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: isSelected ? 1.0 : 0.9,
                duration: const Duration(milliseconds: 180),
                child: ClayIcon(icon, size: 30, muted: !isSelected),
              ),
              const SizedBox(height: 2),
              // Shrinks a long label when the phone uses large text.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    color: isSelected
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// More screen — account, settings, notifications, and log out.
class _MoreScreen extends StatelessWidget {
  const _MoreScreen();

  Future<void> _confirmLogOut(
    BuildContext context,
    AuthRepository authRepository,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You can sign back in any time.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    // AuthGate returns to LoginScreen automatically after sign-out.
    if (confirmed == true) await authRepository.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final AuthRepository authRepository = AuthRepository();
    final userEmail = authRepository.currentUser?.email ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            // Account summary
            SoftCard(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  const ClayIconTile(
                    ClayIcons.user,
                    size: 60,
                    tint: AppColors.softPink,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Signed in as',
                          style: AppTextStyles.bodySecondary.muted(context),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          userEmail.isNotEmpty ? userEmail : 'ColdSnap user',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.productName,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            Text('General', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 12),

            ActionTile(
              icon: ClayIcons.settings,
              title: 'Settings',
              subtitle: 'Business profile, theme, and export',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),
            ActionTile(
              icon: ClayIcons.bell,
              title: 'Notifications',
              subtitle: 'Products that need restocking',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NotificationsScreen(),
                  ),
                );
              },
            ),

            const SizedBox(height: 12),

            // Soft, non-alarming log out — confirmed in a dialog instead.
            ActionTile(
              icon: ClayIcons.logout,
              title: 'Log out',
              subtitle: 'Sign out of this device',
              showChevron: false,
              onTap: () => _confirmLogOut(context, authRepository),
            ),
          ],
        ),
      ),
    );
  }
}

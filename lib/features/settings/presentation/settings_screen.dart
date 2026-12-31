import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/status_tone.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/action_tile.dart';
import '../../../core/widgets/app_message.dart';
import '../../../core/widgets/clay_icon.dart';
import '../../inventory/data/product_repository.dart';
import '../data/inventory_csv_exporter.dart';
import 'business_profile_screen.dart';
import 'info_screen.dart';

/// Settings: business profile, dark mode, export, help, and privacy.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isExporting = false;

  void _open(Widget screen) {
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));
  }

  void _setDarkMode(bool isDark) {
    ThemeController.instance.setThemeMode(
      isDark ? ThemeMode.dark : ThemeMode.light,
    );
  }

  Future<void> _exportInventory() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    try {
      final products = await ProductRepository().watchProducts().first;
      if (!mounted) return;
      if (products.isEmpty) {
        showAppMessage(context, 'Add a product first, then export.');
        return;
      }
      await const InventoryCsvExporter().share(products);
    } catch (error) {
      debugPrint('Inventory export failed: $error');
      if (!mounted) return;
      showAppMessage(
        context,
        'The export did not work. Please try again.',
        tone: StatusTone.danger,
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Follows what is on screen, also when the phone's own theme decides.
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            ActionTile(
              icon: ClayIcons.store,
              title: 'Business profile',
              subtitle: 'Name and contact details on receipts',
              onTap: () => _open(const BusinessProfileScreen()),
            ),
            ActionTile(
              icon: ClayIcons.snowflake,
              title: 'Dark mode',
              subtitle: 'Easier on the eyes at night',
              onTap: () => _setDarkMode(!isDark),
              trailing: Switch(value: isDark, onChanged: _setDarkMode),
            ),
            ActionTile(
              icon: ClayIcons.inventory,
              title: 'Export inventory',
              subtitle: 'Share your products as a spreadsheet',
              onTap: _exportInventory,
              trailing: _isExporting
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : null,
            ),
            const SizedBox(height: 12),
            Text('About', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 12),
            ActionTile(
              icon: ClayIcons.iceCream,
              title: 'Help',
              subtitle: 'Short tips for daily tasks',
              onTap: () => _open(const InfoScreen.help()),
            ),
            ActionTile(
              icon: ClayIcons.user,
              title: 'Privacy',
              subtitle: 'What is stored, and where',
              onTap: () => _open(const InfoScreen.privacy()),
            ),
            const SizedBox(height: 8),
            Text(
              'ColdSnap ${AppConstants.appVersion}',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySecondary.muted(context),
            ),
          ],
        ),
      ),
    );
  }
}

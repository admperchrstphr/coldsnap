import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/theme_controller.dart';
import '../../auth/data/auth_repository.dart';
import '../../inventory/data/product_repository.dart';
import '../data/settings_repository.dart';

/// Settings screen — theme, notifications, account info, and app details.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SettingsRepository _settingsRepository = SettingsRepository();
  final AuthRepository _authRepository = AuthRepository();
  final ProductRepository _productRepository = ProductRepository();
  late final ThemeController _themeController;

  AppSettings? _settings;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _themeController = ThemeController.instance;
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await _settingsRepository.loadSettings();
    if (mounted) {
      setState(() {
        _settings = settings;
        _isLoading = false;
      });
    }
  }

  Future<void> _updateSetting(AppSettings Function(AppSettings) update) async {
    if (_settings == null) return;
    final newSettings = update(_settings!);
    setState(() => _settings = newSettings);
    await _saveSettings(newSettings);
  }

  Future<void> _saveSettings(AppSettings settings) async {
    await _settingsRepository.setDarkMode(settings.darkMode);
    await _settingsRepository.setPushNotifications(settings.pushNotifications);
    await _settingsRepository.setLowStockAlerts(settings.lowStockAlerts);
    await _settingsRepository.setShipmentReminders(settings.shipmentReminders);
    await _settingsRepository.setCurrency(settings.currency);
    await _settingsRepository.setLanguage(settings.language);
  }

  @override
  Widget build(BuildContext context) {
    final user = _authRepository.currentUser;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: colorScheme.surface,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryLavender,
              ),
            )
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  // Account section
                  if (user != null) _buildAccountSection(user),
                  if (user != null) const SizedBox(height: 24),

                  // Business Profile
                  if (user != null) _buildBusinessProfileSection(),
                  if (user != null) const SizedBox(height: 24),

                  // Appearance
                  _buildSectionTitle('Appearance'),
                  const SizedBox(height: 12),
                  _buildSettingCard(
                    icon: Icons.dark_mode_outlined,
                    title: 'Dark Mode',
                    subtitle: 'Use dark theme throughout the app',
                    trailing: Switch(
                      value: _themeController.themeMode == ThemeMode.dark,
                      onChanged: (value) async {
                        await _themeController.setThemeMode(
                          value ? ThemeMode.dark : ThemeMode.light,
                        );
                        _updateSetting((s) => s.copyWith(darkMode: value));
                      },
                      activeThumbColor: AppColors.primaryLavender,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Notifications
                  _buildSectionTitle('Notifications'),
                  const SizedBox(height: 12),
                  _buildSettingCard(
                    icon: Icons.notifications_active_outlined,
                    title: 'Push Notifications',
                    subtitle: 'Receive notifications from ColdSnap',
                    trailing: Switch(
                      value: _settings!.pushNotifications,
                      onChanged: (value) => _updateSetting(
                        (s) => s.copyWith(pushNotifications: value),
                      ),
                      activeThumbColor: AppColors.primaryLavender,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildSettingCard(
                    icon: Icons.warning_amber_rounded,
                    title: 'Low Stock Alerts',
                    subtitle: 'Get notified when products are running low',
                    trailing: Switch(
                      value: _settings!.lowStockAlerts,
                      onChanged: (value) => _updateSetting(
                        (s) => s.copyWith(lowStockAlerts: value),
                      ),
                      activeThumbColor: AppColors.primaryLavender,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildSettingCard(
                    icon: Icons.local_shipping_outlined,
                    title: 'Shipment Reminders',
                    subtitle: 'Reminders for pending shipments',
                    trailing: Switch(
                      value: _settings!.shipmentReminders,
                      onChanged: (value) => _updateSetting(
                        (s) => s.copyWith(shipmentReminders: value),
                      ),
                      activeThumbColor: AppColors.primaryLavender,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Preferences
                  _buildSectionTitle('Preferences'),
                  const SizedBox(height: 12),
                  _buildSettingCard(
                    icon: Icons.currency_exchange_rounded,
                    title: 'Currency',
                    subtitle: 'Display currency for prices',
                    trailing: DropdownButton<String>(
                      value: _settings!.currency,
                      underline: const SizedBox(),
                      icon: const Icon(
                        Icons.keyboard_arrow_down,
                        color: AppColors.secondaryText,
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'PHP',
                          child: Text('Philippine Peso (PHP)'),
                        ),
                        DropdownMenuItem(
                          value: 'USD',
                          child: Text('US Dollar (USD)'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          _updateSetting((s) => s.copyWith(currency: value));
                        }
                      },
                      style: AppTextStyles.body,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildSettingCard(
                    icon: Icons.language_outlined,
                    title: 'Language',
                    subtitle: 'App language',
                    trailing: DropdownButton<String>(
                      value: _settings!.language,
                      underline: const SizedBox(),
                      icon: const Icon(
                        Icons.keyboard_arrow_down,
                        color: AppColors.secondaryText,
                      ),
                      items: const [
                        DropdownMenuItem(value: 'en', child: Text('English')),
                        DropdownMenuItem(value: 'fil', child: Text('Filipino')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          _updateSetting((s) => s.copyWith(language: value));
                        }
                      },
                      style: AppTextStyles.body,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildSettingCard(
                    icon: Icons.download_rounded,
                    title: 'Export Inventory',
                    subtitle: 'Download inventory as CSV file',
                    trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.secondaryText),
                    onTap: _exportInventory,
                  ),

                  const SizedBox(height: 24),

                  // About
                  _buildSectionTitle('About'),
                  const SizedBox(height: 12),
                  _buildSettingCard(
                    icon: Icons.info_outline_rounded,
                    title: 'Version',
                    subtitle: '0.1.0',
                    onTap: () {},
                  ),
                  const SizedBox(height: 12),
                  _buildSettingCard(
                    icon: Icons.help_outline_rounded,
                    title: 'Help & Support',
                    subtitle: 'Contact us or view FAQ',
                    onTap: _showHelpDialog,
                  ),
                  const SizedBox(height: 12),
                  _buildSettingCard(
                    icon: Icons.privacy_tip_outlined,
                    title: 'Privacy Policy',
                    subtitle: 'How we handle your data',
                    onTap: _showPrivacyDialog,
                  ),

                  const SizedBox(height: 32),

                  // Logout button (also in More screen, but accessible here too)
                  if (user != null)
                    SizedBox(
                      height: 52,
                      child: OutlinedButton(
                        onPressed: () async {
                          await _authRepository.signOut();
                        },
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: AppColors.danger,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.logout_rounded,
                              color: AppColors.danger,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Log Out',
                              style: AppTextStyles.button.copyWith(
                                color: AppColors.danger,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 16),

                  // Reset settings
                  TextButton(
                    onPressed: () => _showResetDialog(),
                    child: Text(
                      'Reset All Settings',
                      style: AppTextStyles.bodySecondary.copyWith(
                        color: AppColors.secondaryText,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _buildAccountSection(User user) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.softLavender,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: AppColors.primaryLavender,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Signed in as', style: AppTextStyles.bodySecondary),
                const SizedBox(height: 2),
                Text(user.email ?? 'Unknown', style: AppTextStyles.productName),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppTextStyles.sectionTitle.copyWith(
        color: AppColors.primaryLavender,
      ),
    );
  }

  /// Build business profile section with editable fields
  Widget _buildBusinessProfileSection() {
    final nameController = TextEditingController(text: _settings!.businessName);
    final emailController = TextEditingController(text: _settings!.businessEmail);
    final phoneController = TextEditingController(text: _settings!.businessPhone);
    final addressController = TextEditingController(text: _settings!.businessAddress);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.lightLavender.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.softLavender,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.business_rounded,
                    color: AppColors.primaryLavender,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Business Profile',
                  style: AppTextStyles.productName,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Used on receipts and shipments',
              style: AppTextStyles.bodySecondary,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Business Name',
                hintText: 'e.g., ColdSnap Ice Cream',
                prefixIcon: const Icon(Icons.storefront_rounded, color: AppColors.secondaryText),
              ),
              style: AppTextStyles.body,
              onFieldSubmitted: (_) => _saveBusinessProfile(
                name: nameController.text,
                email: emailController.text,
                phone: phoneController.text,
                address: addressController.text,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                hintText: 'business@example.com',
                prefixIcon: const Icon(Icons.email_outlined, color: AppColors.secondaryText),
              ),
              style: AppTextStyles.body,
              keyboardType: TextInputType.emailAddress,
              onFieldSubmitted: (_) => _saveBusinessProfile(
                name: nameController.text,
                email: emailController.text,
                phone: phoneController.text,
                address: addressController.text,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: phoneController,
              decoration: InputDecoration(
                labelText: 'Phone',
                hintText: '+63 9XX XXX XXXX',
                prefixIcon: const Icon(Icons.phone_outlined, color: AppColors.secondaryText),
              ),
              style: AppTextStyles.body,
              keyboardType: TextInputType.phone,
              onFieldSubmitted: (_) => _saveBusinessProfile(
                name: nameController.text,
                email: emailController.text,
                phone: phoneController.text,
                address: addressController.text,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: addressController,
              decoration: InputDecoration(
                labelText: 'Address',
                hintText: '123 Ice Cream St, Manila, Philippines',
                prefixIcon: const Icon(Icons.location_on_outlined, color: AppColors.secondaryText),
                alignLabelWithHint: true,
              ),
              style: AppTextStyles.body,
              maxLines: 2,
              onFieldSubmitted: (_) => _saveBusinessProfile(
                name: nameController.text,
                email: emailController.text,
                phone: phoneController.text,
                address: addressController.text,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _saveBusinessProfile(
                  name: nameController.text,
                  email: emailController.text,
                  phone: phoneController.text,
                  address: addressController.text,
                ),
                icon: const Icon(Icons.save_rounded, size: 20),
                label: const Text('Save Profile'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveBusinessProfile({
    required String name,
    required String email,
    required String phone,
    required String address,
  }) async {
    await _settingsRepository.setBusinessProfile(
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      address: address.trim(),
    );
    await _loadSettings();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Business profile saved'),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Export inventory as CSV and share
  Future<void> _exportInventory() async {
    final user = _authRepository.currentUser;
    if (user == null) return;

    try {
      final products = await _productRepository.watchProducts().first;
      if (products.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('No inventory to export'),
            backgroundColor: AppColors.warning,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      // Build CSV
      final csvHeaders = ['Name', 'Quantity', 'Price', 'Category', 'Stock Status'];
      final csvRows = products.map((p) {
        return [
          '"${p.name}"',
          p.quantity.toString(),
          p.price.toStringAsFixed(2),
          p.category ?? '',
          p.stockStatus.name,
        ].join(',');
      }).join('\n');

      final csvContent = '${csvHeaders.join(",")}\n$csvRows';
      final bytes = utf8.encode(csvContent);

      // Share the CSV file
      await SharePlus.instance.share(
        ShareParams(
          text: 'ColdSnap Inventory Export\n${DateTime.now().toString().split('.')[0]}',
          files: [XFile.fromData(bytes, name: 'coldsnap_inventory_${DateTime.now().toIso8601String().split('T')[0]}.csv', mimeType: 'text/csv')],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Export failed: $e'),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildSettingCard({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.lightLavender.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.softLavender,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.primaryLavender, size: 22),
        ),
        title: Text(title, style: AppTextStyles.productName),
        subtitle: Text(subtitle, style: AppTextStyles.bodySecondary),
        trailing:
            trailing ??
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: AppColors.secondaryText,
            ),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.softLavender,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.help_outline_rounded,
                color: AppColors.primaryLavender,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Text('Help & Support', style: AppTextStyles.sectionTitle),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Welcome to ColdSnap Help!',
                style: AppTextStyles.productName,
              ),
              const SizedBox(height: 12),
              _buildHelpItem('Getting Started', 'ColdSnap helps you manage ice cream inventory, scan supply receipts, and create shipments with automatic receipts.'),
              _buildHelpItem('Inventory', 'View all products with quantities, prices, and stock status. Tap a product to see details.'),
              _buildHelpItem('Scan Receipt', 'Take a photo of a supply receipt. ColdSnap uses AI to extract product names, quantities, and prices. Review before saving to inventory.'),
              _buildHelpItem('Create Shipment', 'Select a customer, choose products and quantities, review the total, then generate a professional receipt.'),
              _buildHelpItem('Shipments', 'View all past shipments with details and re-share receipts.'),
              _buildHelpItem('Settings', 'Customize dark mode, notifications, business profile (shown on receipts), and export inventory as CSV.'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.softBlue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.email_outlined, color: AppColors.primaryLavender, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Need more help? Email us at support@coldsnap.app',
                        style: AppTextStyles.body.copyWith(color: AppColors.primaryText),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Close',
              style: AppTextStyles.button.copyWith(color: AppColors.primaryLavender),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpItem(String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(description, style: AppTextStyles.bodySecondary),
        ],
      ),
    );
  }

  void _showPrivacyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.softLavender,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.privacy_tip_outlined,
                color: AppColors.primaryLavender,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Text('Privacy Policy', style: AppTextStyles.sectionTitle),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Your privacy matters to us.',
                style: AppTextStyles.productName,
              ),
              const SizedBox(height: 12),
              _buildPrivacySection('Data We Collect', [
                'Email address (for authentication)',
                'Business profile (name, email, phone, address) — stored locally on your device',
                'Inventory data (product names, quantities, prices) — stored in your private Firestore database',
                'Shipment records — stored in your private Firestore database',
                'Receipt images (temporarily for OCR processing)',
              ]),
              _buildPrivacySection('How We Use Your Data', [
                'Authenticate you and secure your account',
                'Store and sync your inventory across devices',
                'Generate professional receipts with your business info',
                'Process receipt images using Google Generative AI (Gemini) — images are not stored after processing',
              ]),
              _buildPrivacySection('Data Storage & Security', [
                'All data is stored in Firebase (Google Cloud) with industry-standard encryption',
                'Each user\'s data is isolated — you only see your own data',
                'Business profile is stored locally via SharedPreferences',
                'No data is shared with third parties except for OCR processing (Google AI)',
              ]),
              _buildPrivacySection('Your Rights', [
                'Export your inventory data anytime (CSV export in Settings)',
                'Delete your account and all data from the app',
                'Request data deletion by contacting support',
              ]),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.softLavender,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, color: AppColors.primaryLavender, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'By using ColdSnap, you agree to this privacy policy.',
                        style: AppTextStyles.body.copyWith(color: AppColors.primaryText),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Close',
              style: AppTextStyles.button.copyWith(color: AppColors.primaryLavender),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacySection(String title, List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        ...items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('•  ', style: AppTextStyles.bodySecondary),
              Expanded(child: Text(item, style: AppTextStyles.bodySecondary)),
            ],
          ),
        )),
        const SizedBox(height: 12),
      ],
    );
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Reset Settings', style: AppTextStyles.sectionTitle),
        content: Text(
          'This will restore all settings to their default values. Are you sure?',
          style: AppTextStyles.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: AppTextStyles.button.copyWith(
                color: AppColors.secondaryText,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              // Capture context before async operations
              final messenger = ScaffoldMessenger.of(context);
              Navigator.pop(context);
              await _settingsRepository.resetSettings();
              await _loadSettings();
              if (!mounted) return;
              messenger.showSnackBar(
                SnackBar(
                  content: const Text('Settings reset to defaults'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            child: Text(
              'Reset',
              style: AppTextStyles.button.copyWith(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }
}

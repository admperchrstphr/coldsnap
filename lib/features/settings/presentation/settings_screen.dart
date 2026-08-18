import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../auth/data/auth_repository.dart';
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

  AppSettings? _settings;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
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

    return Scaffold(
      backgroundColor: AppColors.softLavenderBackground,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: AppColors.softLavenderBackground,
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

                  // Appearance
                  _buildSectionTitle('Appearance'),
                  const SizedBox(height: 12),
                  _buildSettingCard(
                    icon: Icons.dark_mode_outlined,
                    title: 'Dark Mode',
                    subtitle: 'Use dark theme throughout the app',
                    trailing: Switch(
                      value: _settings!.darkMode,
                      onChanged: (value) =>
                          _updateSetting((s) => s.copyWith(darkMode: value)),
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
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Help & Support coming soon'),
                          backgroundColor: AppColors.primaryLavender,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildSettingCard(
                    icon: Icons.privacy_tip_outlined,
                    title: 'Privacy Policy',
                    subtitle: 'How we handle your data',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Privacy Policy coming soon'),
                          backgroundColor: AppColors.primaryLavender,
                        ),
                      );
                    },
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

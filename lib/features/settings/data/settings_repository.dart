import 'package:shared_preferences/shared_preferences.dart';

/// Saves the business profile on this phone with SharedPreferences.
///
/// The light or dark theme is saved separately by `ThemeController`.
class SettingsRepository {
  static const String _keyBusinessName = 'business_name';
  static const String _keyBusinessEmail = 'business_email';
  static const String _keyBusinessPhone = 'business_phone';
  static const String _keyBusinessAddress = 'business_address';

  Future<AppSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings(
      businessName: prefs.getString(_keyBusinessName) ?? '',
      businessEmail: prefs.getString(_keyBusinessEmail) ?? '',
      businessPhone: prefs.getString(_keyBusinessPhone) ?? '',
      businessAddress: prefs.getString(_keyBusinessAddress) ?? '',
    );
  }

  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBusinessName, settings.businessName);
    await prefs.setString(_keyBusinessEmail, settings.businessEmail);
    await prefs.setString(_keyBusinessPhone, settings.businessPhone);
    await prefs.setString(_keyBusinessAddress, settings.businessAddress);
  }
}

/// Business details printed on every receipt.
class AppSettings {
  final String businessName;
  final String businessEmail;
  final String businessPhone;
  final String businessAddress;

  const AppSettings({
    this.businessName = '',
    this.businessEmail = '',
    this.businessPhone = '',
    this.businessAddress = '',
  });
}

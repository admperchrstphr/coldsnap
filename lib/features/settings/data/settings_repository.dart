import 'package:shared_preferences/shared_preferences.dart';

/// Repository for managing app settings using SharedPreferences.
/// Stores user preferences locally (theme, notifications, etc.).
class SettingsRepository {
  static const String _keyDarkMode = 'dark_mode';
  static const String _keyPushNotifications = 'push_notifications';
  static const String _keyLowStockAlerts = 'low_stock_alerts';
  static const String _keyShipmentReminders = 'shipment_reminders';
  static const String _keyCurrency = 'currency';
  static const String _keyLanguage = 'language';

  // Business profile keys
  static const String _keyBusinessName = 'business_name';
  static const String _keyBusinessEmail = 'business_email';
  static const String _keyBusinessPhone = 'business_phone';
  static const String _keyBusinessAddress = 'business_address';

  /// Load all settings from SharedPreferences.
  Future<AppSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings(
      darkMode: prefs.getBool(_keyDarkMode) ?? false,
      pushNotifications: prefs.getBool(_keyPushNotifications) ?? true,
      lowStockAlerts: prefs.getBool(_keyLowStockAlerts) ?? true,
      shipmentReminders: prefs.getBool(_keyShipmentReminders) ?? true,
      currency: prefs.getString(_keyCurrency) ?? 'PHP',
      language: prefs.getString(_keyLanguage) ?? 'en',
      businessName: prefs.getString(_keyBusinessName) ?? '',
      businessEmail: prefs.getString(_keyBusinessEmail) ?? '',
      businessPhone: prefs.getString(_keyBusinessPhone) ?? '',
      businessAddress: prefs.getString(_keyBusinessAddress) ?? '',
    );
  }

  /// Save dark mode preference.
  Future<void> setDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDarkMode, value);
  }

  /// Save push notifications preference.
  Future<void> setPushNotifications(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyPushNotifications, value);
  }

  /// Save low stock alerts preference.
  Future<void> setLowStockAlerts(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLowStockAlerts, value);
  }

  /// Save shipment reminders preference.
  Future<void> setShipmentReminders(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyShipmentReminders, value);
  }

  /// Save currency preference.
  Future<void> setCurrency(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCurrency, value);
  }

  /// Save language preference.
  Future<void> setLanguage(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguage, value);
  }

  /// Save business name.
  Future<void> setBusinessName(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBusinessName, value);
  }

  /// Save business email.
  Future<void> setBusinessEmail(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBusinessEmail, value);
  }

  /// Save business phone.
  Future<void> setBusinessPhone(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBusinessPhone, value);
  }

  /// Save business address.
  Future<void> setBusinessAddress(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBusinessAddress, value);
  }

  /// Save all business profile fields at once.
  Future<void> setBusinessProfile({
    required String name,
    required String email,
    required String phone,
    required String address,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBusinessName, name);
    await prefs.setString(_keyBusinessEmail, email);
    await prefs.setString(_keyBusinessPhone, phone);
    await prefs.setString(_keyBusinessAddress, address);
  }

  /// Reset all settings to defaults.
  Future<void> resetSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyDarkMode);
    await prefs.remove(_keyPushNotifications);
    await prefs.remove(_keyLowStockAlerts);
    await prefs.remove(_keyShipmentReminders);
    await prefs.remove(_keyCurrency);
    await prefs.remove(_keyLanguage);
    await prefs.remove(_keyBusinessName);
    await prefs.remove(_keyBusinessEmail);
    await prefs.remove(_keyBusinessPhone);
    await prefs.remove(_keyBusinessAddress);
  }
}

/// App settings model.
class AppSettings {
  final bool darkMode;
  final bool pushNotifications;
  final bool lowStockAlerts;
  final bool shipmentReminders;
  final String currency;
  final String language;

  // Business profile
  final String businessName;
  final String businessEmail;
  final String businessPhone;
  final String businessAddress;

  const AppSettings({
    required this.darkMode,
    required this.pushNotifications,
    required this.lowStockAlerts,
    required this.shipmentReminders,
    required this.currency,
    required this.language,
    this.businessName = '',
    this.businessEmail = '',
    this.businessPhone = '',
    this.businessAddress = '',
  });

  AppSettings copyWith({
    bool? darkMode,
    bool? pushNotifications,
    bool? lowStockAlerts,
    bool? shipmentReminders,
    String? currency,
    String? language,
    String? businessName,
    String? businessEmail,
    String? businessPhone,
    String? businessAddress,
  }) {
    return AppSettings(
      darkMode: darkMode ?? this.darkMode,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      lowStockAlerts: lowStockAlerts ?? this.lowStockAlerts,
      shipmentReminders: shipmentReminders ?? this.shipmentReminders,
      currency: currency ?? this.currency,
      language: language ?? this.language,
      businessName: businessName ?? this.businessName,
      businessEmail: businessEmail ?? this.businessEmail,
      businessPhone: businessPhone ?? this.businessPhone,
      businessAddress: businessAddress ?? this.businessAddress,
    );
  }
}

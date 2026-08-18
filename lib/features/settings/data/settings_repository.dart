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

  /// Reset all settings to defaults.
  Future<void> resetSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyDarkMode);
    await prefs.remove(_keyPushNotifications);
    await prefs.remove(_keyLowStockAlerts);
    await prefs.remove(_keyShipmentReminders);
    await prefs.remove(_keyCurrency);
    await prefs.remove(_keyLanguage);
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

  const AppSettings({
    required this.darkMode,
    required this.pushNotifications,
    required this.lowStockAlerts,
    required this.shipmentReminders,
    required this.currency,
    required this.language,
  });

  AppSettings copyWith({
    bool? darkMode,
    bool? pushNotifications,
    bool? lowStockAlerts,
    bool? shipmentReminders,
    String? currency,
    String? language,
  }) {
    return AppSettings(
      darkMode: darkMode ?? this.darkMode,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      lowStockAlerts: lowStockAlerts ?? this.lowStockAlerts,
      shipmentReminders: shipmentReminders ?? this.shipmentReminders,
      currency: currency ?? this.currency,
      language: language ?? this.language,
    );
  }
}

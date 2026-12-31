import 'dart:io';

import 'package:coldsnap/core/constants/app_constants.dart';
import 'package:coldsnap/features/settings/data/inventory_csv_exporter.dart';
import 'package:coldsnap/features/settings/data/settings_repository.dart';
import 'package:coldsnap/models/product.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Settings shows the version from pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version: ([\d.]+)',
      multiLine: true,
    ).firstMatch(pubspec)![1];
    expect(AppConstants.appVersion, version);
  });

  test('CSV export quotes commas and quotes, and disarms formulas', () {
    final csv = const InventoryCsvExporter().buildCsv(const [
      Product(id: '1', name: 'Tub, 12" Piña', quantity: 3, price: 99.5),
      Product(id: '2', name: '=1+1', quantity: 20, price: 1, category: 'Bar'),
    ]);
    expect(csv.split('\r\n'), [
      'Name,Quantity,Price,Category,Stock status',
      '"Tub, 12"" Piña",3,99.50,,Low stock',
      "'=1+1,20,1.00,Bar,In stock",
    ]);
  });

  test('business profile is saved and loaded', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = SettingsRepository();
    await repository.saveSettings(
      const AppSettings(businessName: 'Frosty', businessPhone: '0917'),
    );
    final loaded = await repository.loadSettings();
    expect(loaded.businessName, 'Frosty');
    expect(loaded.businessPhone, '0917');
    expect(loaded.businessEmail, '');
  });
}

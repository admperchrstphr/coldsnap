import 'dart:convert';
import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

import '../../../models/product.dart';

/// Turns the inventory into a CSV file that opens in Excel or Google Sheets.
class InventoryCsvExporter {
  const InventoryCsvExporter();

  static const List<String> _headers = [
    'Name',
    'Quantity',
    'Price',
    'Category',
    'Stock status',
  ];

  String buildCsv(List<Product> products) {
    final rows = [
      _headers,
      for (final product in products)
        [
          product.name,
          '${product.quantity}',
          product.price.toStringAsFixed(2),
          product.category ?? '',
          switch (product.stockStatus) {
            StockStatus.inStock => 'In stock',
            StockStatus.lowStock => 'Low stock',
            StockStatus.outOfStock => 'Out of stock',
          },
        ],
    ];
    return rows.map((row) => row.map(_escape).join(',')).join('\r\n');
  }

  /// Opens the system share sheet with the CSV file attached.
  Future<void> share(List<Product> products) async {
    final date = DateTime.now().toIso8601String().split('T').first;
    final fileName = 'coldsnap_inventory_$date.csv';
    // The leading mark tells Excel the file is UTF-8, so "ñ" stays readable.
    final bytes = Uint8List.fromList(
      utf8.encode('\u{FEFF}${buildCsv(products)}'),
    );
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: 'text/csv')],
        fileNameOverrides: [fileName],
      ),
    );
  }

  static String _escape(String value) {
    var safe = value;
    // Spreadsheets run text that starts like a formula, so mark it as text.
    if (RegExp(r'^[=+\-@]').hasMatch(safe)) safe = "'$safe";
    if (!RegExp('[",\r\n]').hasMatch(safe)) return safe;
    return '"${safe.replaceAll('"', '""')}"';
  }
}

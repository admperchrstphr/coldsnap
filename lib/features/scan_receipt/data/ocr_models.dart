// Shared OCR models used across all OCR providers

/// Unified product format for OCR review screen compatibility
class LegacyExtractedProduct {
  final String name;
  final int quantity;
  final double? price;
  final double confidence;
  final String rawText;

  LegacyExtractedProduct({
    required this.name,
    required this.quantity,
    this.price,
    required this.confidence,
    this.rawText = '',
  });
}

/// Product extracted from receipt by any OCR provider
abstract class BaseExtractedProduct {
  String get name;
  int get quantity;
  double? get price;
  double get confidence;

  LegacyExtractedProduct toLegacy();
}
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'ocr_models.dart';

/// On-device OCR service using Google ML Kit Text Recognition
///
/// Completely free, unlimited, works offline. Less accurate than AI
/// but good fallback when API quotas are exhausted.
class MlKitOcrService {
  TextRecognizer? _textRecognizer;
  bool _initialized = false;

  /// Initialize the ML Kit text recognizer
  void initialize() {
    if (_initialized) return;
    _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    _initialized = true;
    debugPrint('ML Kit OCR service initialized');
  }

  /// Process a receipt image and extract text using ML Kit
  Future<MlKitOcrResult> processReceipt(File imageFile) async {
    if (!_initialized) {
      throw StateError('MlKitOcrService not initialized. Call initialize() first.');
    }

    try {
      final inputImage = InputImage.fromFile(imageFile);
      final recognizedText = await _textRecognizer!.processImage(inputImage);

      // Parse the extracted text to find products
      final products = _parseReceiptText(recognizedText.text);

      return MlKitOcrResult(
        products: products,
        rawText: recognizedText.text,
        success: products.isNotEmpty,
        error: products.isEmpty ? 'No products detected in text' : null,
      );
    } catch (e) {
      debugPrint('ML Kit OCR Error: $e');
      return MlKitOcrResult(
        products: [],
        rawText: '',
        success: false,
        error: e.toString(),
      );
    }
  }

  /// Parse raw receipt text to extract product information
  List<MlKitExtractedProduct> _parseReceiptText(String text) {
    final products = <MlKitExtractedProduct>[];
    final lines = text.split('\n');

    // Common receipt patterns
    final patterns = [
      // "Product Name x 10" or "Product Name 10"
      RegExp(r'^(.+?)\s+[xX×]\s*(\d+)$'),
      // "Product Name - 5" or "Product Name 5"
      RegExp(r'^(.+?)\s[-–—]\s*(\d+)$'),
      // "Product Name qty: 8" or "Product Name qty 8"
      RegExp(r'^(.+?)\s+qty[:\s]+(\d+)$', caseSensitive: false),
      // "Product Name 3 @ 12.50" or "Product Name 3 \@ \$12.50"
      RegExp(r'^(.+?)\s+(\d+)\s*[@\$]\s*([\d.]+)$'),
      // "Product Name 5 boxes" or "Product Name 5 pcs"
      RegExp(r'^(.+?)\s+(\d+)\s+(boxes?|pcs?|pieces?|items?|kg|g|L|ml)$', caseSensitive: false),
      // "Product Name 5" (just number at end)
      RegExp(r'^(.+?)\s+(\d+)$'),
    ];

    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;

      // Skip common non-product lines
      if (_isNoiseLine(trimmed)) continue;

      for (final pattern in patterns) {
        final match = pattern.firstMatch(trimmed);
        if (match != null) {
          final name = match.group(1)?.trim() ?? '';
          final quantity = int.tryParse(match.group(2) ?? '') ?? 0;
          // Only pattern 4 (index 3) has a 3rd capture group for price
          final price = (patterns.indexOf(pattern) == 3 && match.group(3) != null)
              ? double.tryParse(match.group(3)!)
              : null;

          if (name.isNotEmpty && quantity > 0 && quantity < 1000) {
            products.add(MlKitExtractedProduct(
              name: name,
              quantity: quantity,
              price: price,
              confidence: 0.6, // ML Kit confidence is generally lower
            ));
            break; // Found a match, move to next line
          }
        }
      }
    }

    return products;
  }

  /// Check if a line is likely noise (header, footer, total, etc.)
  bool _isNoiseLine(String line) {
    final lower = line.toLowerCase();
    final noiseKeywords = [
      'total', 'subtotal', 'tax', 'vat', 'discount', 'change',
      'cash', 'credit', 'debit', 'card', 'receipt', 'invoice',
      'date', 'time', 'cashier', 'register', 'store', 'shop',
      'thank you', 'thanks', 'welcome', 'visit again',
      'tel', 'phone', 'address', 'website', 'email',
      'items', 'qty', 'quantity', 'price', 'amount',
    ];

    for (final keyword in noiseKeywords) {
      if (lower.contains(keyword) && line.length < 50) {
        return true;
      }
    }
    return false;
  }

  /// Close the text recognizer
  void dispose() {
    _textRecognizer?.close();
    _initialized = false;
    _textRecognizer = null;
  }
}

/// Result of ML Kit OCR processing
class MlKitOcrResult {
  final List<MlKitExtractedProduct> products;
  final String rawText;
  final bool success;
  final String? error;

  MlKitOcrResult({
    required this.products,
    required this.rawText,
    required this.success,
    this.error,
  });

  bool get hasProducts => products.isNotEmpty;
}

/// Product extracted from receipt by ML Kit
class MlKitExtractedProduct {
  final String name;
  final int quantity;
  final double? price;
  final double confidence;

  MlKitExtractedProduct({
    required this.name,
    required this.quantity,
    this.price,
    required this.confidence,
  });

  /// Convert to the unified format for OCR review screen
  LegacyExtractedProduct toLegacy() {
    return LegacyExtractedProduct(
      name: name,
      quantity: quantity,
      price: price,
      confidence: confidence,
    );
  }
}
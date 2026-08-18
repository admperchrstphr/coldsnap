import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:firebase_ai/firebase_ai.dart';

/// AI-powered OCR service using Firebase AI (Vertex AI + Google AI Studio) via Gemini
///
/// This uses your Firebase project credentials (no separate API key needed).
/// Two backends supported:
/// 1. Vertex AI (initialize()) - requires billing enabled on Firebase project
/// 2. Google AI Studio / Gemini Developer API (initializeWithGoogleAi()) - uses Firebase project's API key, no billing needed
///
/// Initialize at app startup with [initialize()] or [initializeWithGoogleAi()].
class VertexAiOcrService {
  GenerativeModel? _model;
  bool _initialized = false;

  /// Initialize the service using Firebase AI (Vertex AI backend)
  /// Call this once after Firebase.initializeApp()
  /// Requires: Firebase project with Vertex AI API enabled, App Check, billing enabled
  void initialize() {
    if (_initialized) return;

    final vertexAI = FirebaseAI.vertexAI();
    _model = vertexAI.generativeModel(
      model: 'gemini-3.6-flash',
      generationConfig: GenerationConfig(
        temperature: 0.1,
        maxOutputTokens: 4096,
        responseMimeType: 'application/json',
      ),
    );
    _initialized = true;
  }

  /// Initialize with Google AI Studio (Gemini Developer API backend)
  /// Call this once after Firebase.initializeApp()
  /// Uses Firebase project's API key (from google-services.json / GoogleService-Info.plist)
  /// No billing required, but subject to Gemini Developer API limits
  void initializeWithGoogleAi() {
    if (_initialized) return;

    final googleAI = FirebaseAI.googleAI();
    _model = googleAI.generativeModel(
      model: 'gemini-3.6-flash',
      generationConfig: GenerationConfig(
        temperature: 0.1,
        maxOutputTokens: 4096,
        responseMimeType: 'application/json',
      ),
    );
    _initialized = true;
  }

  /// Process a receipt image and extract products with quantities and prices
  /// Returns list of extracted products with confidence scores
  Future<VertexAiOcrResult> processReceipt(File imageFile) async {
    if (!_initialized) {
      throw StateError(
        'VertexAiOcrService not initialized. Call initialize() first.',
      );
    }

    try {
      final bytes = await imageFile.readAsBytes();
      final prompt = _buildExtractionPrompt();

      final response = await _model!.generateContent([
        Content.multi([TextPart(prompt), InlineDataPart('image/jpeg', bytes)]),
      ]);

      final text = response.text;
      if (text == null || text.isEmpty) {
        return VertexAiOcrResult(
          products: [],
          rawText: '',
          success: false,
          error: 'No response from AI',
        );
      }

      return _parseResponse(text);
    } catch (e) {
      debugPrint('Firebase AI OCR Error: $e');
      return VertexAiOcrResult(
        products: [],
        rawText: '',
        success: false,
        error: e.toString(),
      );
    }
  }

  /// Build the prompt for structured receipt extraction
  String _buildExtractionPrompt() {
    return '''
You are an expert at reading ice cream supplier receipts. Extract all products from this receipt image.

Return a JSON object with this exact structure:
{
  "products": [
    {
      "name": "Product name as shown on receipt",
      "quantity": number,
      "price": number or null,
      "unit": "boxes|pcs|pieces|items|kg|g|L|ml or null",
      "confidence": "0.0 to 1.0"
    }
  ],
  "rawText": "Full text extracted from receipt"
}

Rules:
1. Look for product names, quantities, and prices
2. Common formats: 'Chocolate Ice Cream x 10', 'Vanilla - 5 boxes', 'Strawberry qty: 8', 'Mango Sorbet 3 @ \$12.50'
3. Quantity is required, price is optional (null if not found)
4. Unit is optional (null if not specified)
5. Confidence: 1.0 = certain, 0.5 = unsure, 0.0 = guess
6. Ignore headers, footers, totals, taxes, dates, store info
7. Only include actual ice cream products
8. If no products found, return empty products array
''';
  }

  /// Parse the AI response into structured result
  VertexAiOcrResult _parseResponse(String jsonText) {
    try {
      final Map<String, dynamic> data = jsonDecode(jsonText);
      final List<dynamic> productsJson = data['products'] ?? [];
      final String rawText = data['rawText'] as String? ?? '';

      final products = productsJson
          .map((json) {
            // Handle confidence as either String or num
            double confidence = 0.5;
            final confValue = json['confidence'];
            if (confValue is num) {
              confidence = confValue.toDouble();
            } else if (confValue is String) {
              confidence = double.tryParse(confValue) ?? 0.5;
            }

            return VertexExtractedProduct(
              rawText: '',
              name: json['name'] as String? ?? '',
              quantity: (json['quantity'] as num?)?.toInt() ?? 0,
              price: (json['price'] as num?)?.toDouble(),
              unit: json['unit'] as String?,
              confidence: confidence,
            );
          })
          .where((p) => p.name.isNotEmpty && p.quantity > 0)
          .toList();

      return VertexAiOcrResult(
        products: products,
        rawText: rawText,
        success: true,
      );
    } catch (e) {
      debugPrint('Failed to parse AI response: $e');
      debugPrint('Response: $jsonText');
      return VertexAiOcrResult(
        products: [],
        rawText: '',
        success: false,
        error: 'Failed to parse AI response: $e',
      );
    }
  }

  /// Close the model (cleanup)
  void dispose() {
    _initialized = false;
    _model = null;
  }
}

/// Result of Firebase AI OCR processing
class VertexAiOcrResult {
  final List<VertexExtractedProduct> products;
  final String rawText;
  final bool success;
  final String? error;

  VertexAiOcrResult({
    required this.products,
    required this.rawText,
    required this.success,
    this.error,
  });

  bool get hasProducts => products.isNotEmpty;
}

/// Product extracted from receipt by Firebase AI
class VertexExtractedProduct {
  final String name;
  final int quantity;
  final double? price;
  final String? unit;
  final double confidence;
  final String rawText;

  VertexExtractedProduct({
    required this.name,
    required this.quantity,
    this.price,
    this.unit,
    required this.confidence,
    this.rawText = '',
  });

  /// Convert to the existing ExtractedProduct format for compatibility
  /// with the OCR review screen (now includes price)
  LegacyExtractedProduct toLegacy() {
    return LegacyExtractedProduct(
      rawText: rawText,
      name: name,
      quantity: quantity,
      price: price,
      confidence: confidence,
    );
  }

  /// Check if this extraction is reliable
  bool get isReliable => confidence >= 0.7;

  /// Create a copy with updated fields
  VertexExtractedProduct copyWith({
    String? name,
    int? quantity,
    double? price,
    String? unit,
    double? confidence,
    String? rawText,
  }) {
    return VertexExtractedProduct(
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      unit: unit ?? this.unit,
      confidence: confidence ?? this.confidence,
      rawText: rawText ?? this.rawText,
    );
  }
}

/// Legacy product format used by the OCR review screen
/// (now includes price for editing in review screen)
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

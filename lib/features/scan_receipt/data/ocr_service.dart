import 'dart:io';
import 'package:flutter/foundation.dart';
import 'vertex_ai_ocr_service.dart';
import '../../../core/constants/app_constants.dart';

/// Unified OCR service using Firebase AI
///
/// Supports two backends:
/// - Google AI Studio (Gemini Developer API) - no billing needed, uses Firebase project's API key
/// - Firebase AI (Vertex AI) - requires billing + App Check, uses Firebase credentials
///
/// Switch between backends using [AppConstants.useVertexAi]
class OcrService {
  final VertexAiOcrService _vertexAiService = VertexAiOcrService();
  bool _initialized = false;

  /// Initialize the OCR service
  /// Call this once after Firebase.initializeApp()
  void initialize() {
    if (_initialized) return;

    if (AppConstants.useVertexAi) {
      debugPrint('Initializing Firebase AI (Vertex AI) OCR service...');
      _vertexAiService.initialize();
    } else {
      debugPrint('Initializing Firebase AI (Google AI Studio) OCR service...');
      _vertexAiService.initializeWithGoogleAi();
    }
    _initialized = true;
  }

  /// Process a receipt image and extract products
  /// Returns a unified result that works with the existing OCR review screen
  Future<UnifiedOcrResult> processReceipt(File imageFile) async {
    if (!_initialized) {
      throw StateError('OcrService not initialized. Call initialize() first.');
    }

    try {
      final result = await _vertexAiService.processReceipt(imageFile);
      return UnifiedOcrResult(
        products: result.products.map((p) => p.toLegacy()).toList(),
        rawText: result.rawText,
        success: result.success,
        error: result.error,
      );
    } catch (e) {
      debugPrint('OCR Error: $e');
      return UnifiedOcrResult(
        products: [],
        rawText: '',
        success: false,
        error: e.toString(),
      );
    }
  }

  /// Dispose of resources
  void dispose() {
    _vertexAiService.dispose();
    _initialized = false;
  }
}

/// Unified OCR result compatible with existing OCR review screen
class UnifiedOcrResult {
  final List<LegacyExtractedProduct> products;
  final String rawText;
  final bool success;
  final String? error;

  UnifiedOcrResult({
    required this.products,
    required this.rawText,
    required this.success,
    this.error,
  });

  bool get hasProducts => products.isNotEmpty;
}

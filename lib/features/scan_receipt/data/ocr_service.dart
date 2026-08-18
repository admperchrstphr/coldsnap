import 'dart:io';
import 'package:flutter/foundation.dart';
import 'ml_kit_ocr_service.dart';
import 'vertex_ai_ocr_service.dart';
import 'ocr_models.dart';
import '../../../core/constants/app_constants.dart';

/// OCR Provider types in order of preference
enum OcrProvider {
  /// Google AI Studio (Gemini 1.5 Flash) - primary, best accuracy
  googleAI,
  /// Google AI Studio (Gemini 1.5 Flash-8B) - fallback, higher rate limits
  googleAIFlash8B,
  /// ML Kit on-device - free, unlimited, works offline
  mlKit,
}

/// Unified OCR service with automatic provider fallback
class OcrService {
  final VertexAiOcrService _vertexAiService = VertexAiOcrService();
  final MlKitOcrService _mlKitService = MlKitOcrService();
  bool _initialized = false;
  OcrProvider _currentProvider = OcrProvider.googleAI;

  /// Initialize the OCR service with primary provider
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
    debugPrint('OCR Service initialized with primary provider: $_currentProvider');
  }

  /// Initialize ML Kit as fallback (can be called anytime)
  void initializeMlKitFallback() {
    _mlKitService.initialize();
  }

  /// Process a receipt image with automatic provider fallback
  Future<UnifiedOcrResult> processReceipt(File imageFile) async {
    if (!_initialized) {
      throw StateError('OcrService not initialized. Call initialize() first.');
    }

    // Try providers in order until one succeeds
    final providers = [
      OcrProvider.googleAI,
      OcrProvider.googleAIFlash8B,
      OcrProvider.mlKit,
    ];

    Exception? lastError;
    for (final provider in providers) {
      try {
        debugPrint('Attempting OCR with provider: $provider');
        final result = await _processWithProvider(imageFile, provider);
        if (result.success) {
          debugPrint('OCR succeeded with provider: $provider');
          _currentProvider = provider;
          return result;
        } else {
          debugPrint('OCR failed with provider $provider: ${result.error}');
          lastError = Exception(result.error);
        }
      } catch (e) {
        debugPrint('OCR error with provider $provider: $e');
        lastError = e is Exception ? e : Exception(e.toString());
        // Continue to next provider
      }
    }

    // All providers failed
    debugPrint('All OCR providers failed. Last error: $lastError');
    return UnifiedOcrResult(
      products: [],
      rawText: '',
      success: false,
      error: 'All OCR providers failed. Last error: ${lastError?.toString() ?? 'Unknown'}',
    );
  }

  /// Process with a specific provider
  Future<UnifiedOcrResult> _processWithProvider(File imageFile, OcrProvider provider) async {
    switch (provider) {
      case OcrProvider.googleAI:
        return _processWithVertexAi(imageFile, useGoogleAI: true, model: 'gemini-1.5-flash');
      case OcrProvider.googleAIFlash8B:
        return _processWithVertexAi(imageFile, useGoogleAI: true, model: 'gemini-1.5-flash-8b');
      case OcrProvider.mlKit:
        return _processWithMlKit(imageFile);
    }
  }

  /// Process using Vertex AI (Google AI Studio or Vertex AI backend)
  Future<UnifiedOcrResult> _processWithVertexAi(
    File imageFile, {
    required bool useGoogleAI,
    required String model,
  }) async {
    try {
      // Re-initialize with specific model if needed
      if (useGoogleAI) {
        _vertexAiService.initializeWithGoogleAi(model: model);
      } else {
        _vertexAiService.initialize(model: model);
      }

      final result = await _vertexAiService.processReceipt(imageFile);
      return UnifiedOcrResult(
        products: result.products.map((p) => p.toLegacy()).toList(),
        rawText: result.rawText,
        success: result.success,
        error: result.error,
      );
    } catch (e) {
      return UnifiedOcrResult(
        products: [],
        rawText: '',
        success: false,
        error: e.toString(),
      );
    }
  }

  /// Process using ML Kit on-device OCR
  Future<UnifiedOcrResult> _processWithMlKit(File imageFile) async {
    try {
      final result = await _mlKitService.processReceipt(imageFile);
      return UnifiedOcrResult(
        products: result.products.map((p) => p.toLegacy()).toList(),
        rawText: result.rawText,
        success: result.success,
        error: result.error,
      );
    } catch (e) {
      return UnifiedOcrResult(
        products: [],
        rawText: '',
        success: false,
        error: e.toString(),
      );
    }
  }

  /// Get the last successful provider
  OcrProvider get lastSuccessfulProvider => _currentProvider;

  /// Dispose of resources
  void dispose() {
    _vertexAiService.dispose();
    _mlKitService.dispose();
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
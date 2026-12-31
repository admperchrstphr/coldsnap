import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../../core/constants/app_constants.dart';
import 'ml_kit_ocr_service.dart';
import 'vertex_ai_ocr_service.dart';

/// Which engine produced the scan results.
enum OcrSource {
  /// Gemini via Firebase AI. Best accuracy, needs internet and quota.
  ai,

  /// Google ML Kit on the phone. Works offline; results need a closer look.
  onDevice,
}

/// Reads a supply receipt photo and returns products for the review screen.
///
/// Tries the AI scanner first. If it fails for any reason (no internet,
/// quota used up, timeout, unreadable response) or finds nothing, the
/// on-device ML Kit scanner runs instead, so scanning keeps working.
///
/// Nothing here touches inventory: results always go to the review screen.
class OcrService {
  final VertexAiOcrService _aiService = VertexAiOcrService();
  final MlKitOcrService _onDeviceService = MlKitOcrService();
  bool _initialized = false;

  /// Call once before [processReceipt] (Firebase must be initialized).
  void initialize() {
    if (_initialized) return;
    if (AppConstants.useAiOcr) {
      if (AppConstants.useVertexAi) {
        _aiService.initialize();
      } else {
        _aiService.initializeWithGoogleAi();
      }
    }
    _initialized = true;
  }

  Future<UnifiedOcrResult> processReceipt(File imageFile) async {
    if (!_initialized) {
      throw StateError('OcrService not initialized. Call initialize() first.');
    }

    String? aiFailure;
    if (AppConstants.useAiOcr) {
      final aiResult = await _aiService.processReceipt(imageFile);
      if (aiResult.success && aiResult.hasProducts) {
        return UnifiedOcrResult(
          products: aiResult.products.map((p) => p.toLegacy()).toList(),
          rawText: aiResult.rawText,
          success: true,
          source: OcrSource.ai,
        );
      }
      aiFailure = aiResult.error ?? 'AI found no products';
      // Logged so a failing phone can be diagnosed with `adb logcat`.
      debugPrint('AI OCR unavailable, using on-device OCR. Reason: $aiFailure');
    }

    final onDevice = await _onDeviceService.processReceipt(imageFile);
    if (onDevice.products.isNotEmpty) {
      return UnifiedOcrResult(
        products: onDevice.products,
        rawText: onDevice.rawText,
        success: true,
        source: OcrSource.onDevice,
        aiFailureReason: aiFailure,
      );
    }

    return UnifiedOcrResult(
      products: const [],
      rawText: onDevice.rawText,
      success: false,
      source: OcrSource.onDevice,
      error: _friendlyError(onDevice),
      aiFailureReason: aiFailure,
    );
  }

  /// Short message for the user. Technical details stay in the logs.
  String _friendlyError(MlKitOcrResult onDevice) {
    if (onDevice.error != null && onDevice.rawText.isEmpty) {
      return 'Something went wrong reading the photo. Please try again.';
    }
    if (onDevice.rawText.trim().isEmpty) {
      return 'No text found. Try a brighter, closer photo of the receipt.';
    }
    return 'We couldn\'t find any products. Try a clearer photo '
        'with the whole receipt in view.';
  }

  void dispose() {
    _aiService.dispose();
    _onDeviceService.dispose();
    _initialized = false;
  }
}

/// OCR result consumed by the scan and review screens.
class UnifiedOcrResult {
  final List<LegacyExtractedProduct> products;
  final String rawText;
  final bool success;
  final String? error;
  final OcrSource source;

  /// Why the AI scanner was skipped, for debugging only (never shown raw).
  final String? aiFailureReason;

  UnifiedOcrResult({
    required this.products,
    required this.rawText,
    required this.success,
    required this.source,
    this.error,
    this.aiFailureReason,
  });

  bool get hasProducts => products.isNotEmpty;
}

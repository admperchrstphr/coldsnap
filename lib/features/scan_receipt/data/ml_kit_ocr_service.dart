import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../domain/receipt_text_parser.dart';
import 'vertex_ai_ocr_service.dart';

/// Backup OCR that runs fully on the phone using Google ML Kit.
///
/// Why it exists: the AI scanner needs internet and a free-tier quota shared
/// by every phone running the app. ML Kit is Google's trained on-device text
/// recognition model: free, offline, unlimited. It only reads text, so
/// [ReceiptTextParser] turns that text into products.
class MlKitOcrService {
  final ReceiptTextParser _parser;
  TextRecognizer? _recognizer;

  MlKitOcrService({ReceiptTextParser parser = const ReceiptTextParser()})
    : _parser = parser;

  // Created on first use so screens that never fall back pay nothing.
  TextRecognizer get _textRecognizer =>
      _recognizer ??= TextRecognizer(script: TextRecognitionScript.latin);

  Future<MlKitOcrResult> processReceipt(File imageFile) async {
    try {
      final recognized = await _textRecognizer.processImage(
        InputImage.fromFilePath(imageFile.path),
      );

      final lines = <OcrTextLine>[
        for (final block in recognized.blocks)
          for (final line in block.lines)
            OcrTextLine(
              text: line.text,
              left: line.boundingBox.left,
              top: line.boundingBox.top,
              right: line.boundingBox.right,
              bottom: line.boundingBox.bottom,
            ),
      ];

      final rows = _parser.buildRows(lines);
      final items = _parser.parseLines(rows);

      return MlKitOcrResult(
        products: items
            .map(
              (item) => LegacyExtractedProduct(
                name: item.name,
                quantity: item.quantity,
                price: item.unitPrice,
                confidence: item.confidence,
                rawText: item.sourceLine,
              ),
            )
            .toList(),
        // Row-joined text reads like the receipt, which helps when reviewing.
        rawText: rows.join('\n'),
      );
    } catch (e) {
      debugPrint('ML Kit OCR error: $e');
      return MlKitOcrResult(products: const [], rawText: '', error: '$e');
    }
  }

  void dispose() {
    _recognizer?.close();
    _recognizer = null;
  }
}

class MlKitOcrResult {
  final List<LegacyExtractedProduct> products;
  final String rawText;
  final String? error;

  const MlKitOcrResult({
    required this.products,
    required this.rawText,
    this.error,
  });
}

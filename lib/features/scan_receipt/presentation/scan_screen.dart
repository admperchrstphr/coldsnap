import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/ocr_service.dart';
import 'ocr_review_screen.dart';

/// Scan screen - scan supply receipts to update inventory
/// Uses camera to capture receipt and AI (Google AI Studio or Vertex AI) for OCR
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final ImagePicker _picker = ImagePicker();
  final OcrService _ocrService = OcrService();
  bool _isProcessing = false;
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    _ocrService.initialize();
  }

  Future<void> _pickFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 60,
      );
      if (image != null) {
        final compressed = await _compressImage(File(image.path));
        setState(() => _selectedImage = compressed);
        await _processReceipt(compressed);
      }
    } catch (e) {
      _showError('Failed to capture image: $e');
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 60,
      );
      if (image != null) {
        final compressed = await _compressImage(File(image.path));
        setState(() => _selectedImage = compressed);
        await _processReceipt(compressed);
      }
    } catch (e) {
      _showError('Failed to pick image: $e');
    }
  }

  /// Compress and resize image to reduce upload size while keeping OCR accuracy
  Future<File> _compressImage(File file) async {
    final bytes = await file.readAsBytes();
    final image = img.decodeImage(bytes);
    if (image == null) return file;

    // Resize to max 1024px on longest side (maintain aspect ratio), then compress to 60% quality
    final maxDimension = 1024;
    final width = image.width;
    final height = image.height;
    final resized = width > height
        ? img.copyResize(image, width: maxDimension)
        : img.copyResize(image, height: maxDimension);
    final compressed = img.encodeJpg(resized, quality: 60);
    final outFile = File('${file.path}_compressed.jpg');
    await outFile.writeAsBytes(compressed);
    return outFile;
  }

  Future<void> _processReceipt(File imageFile) async {
    setState(() => _isProcessing = true);

    try {
      final result = await _ocrService.processReceipt(imageFile);

      if (mounted) {
        if (!result.success || result.products.isEmpty) {
          setState(() => _isProcessing = false);
          _showError(
            result.error ??
                'Could not detect any products. Try again with a clearer image.',
          );
          return;
        }

        setState(() => _isProcessing = false);

        // Navigate to OCR review screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OcrReviewScreen(
              extractedProducts: result.products,
              receiptImage: imageFile,
              rawText: result.rawText,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        _showError('Failed to process receipt: $e');
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.danger),
    );
  }

  @override
  void dispose() {
    _ocrService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Receipt')),
      body: _isProcessing
          ? _buildProcessingState()
          : _selectedImage != null
          ? _buildImagePreview()
          : _buildInitialState(),
    );
  }

  Widget _buildInitialState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.softLavender,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.receipt_long_rounded,
                size: 50,
                color: AppColors.primaryLavender,
              ),
            ),
            const SizedBox(height: 24),
            Text('Scan a Supply Receipt', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 8),
            Text(
              'Take a photo of your supplier receipt and we\'ll\nextract the products automatically.',
              style: AppTextStyles.bodySecondary,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: _pickFromCamera,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Take Photo'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickFromGallery,
              icon: const Icon(Icons.photo_library),
              label: const Text('Choose from Gallery'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProcessingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 24),
          Text('Processing receipt...', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 8),
          Text(
            'Extracting product information',
            style: AppTextStyles.bodySecondary,
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    return Column(
      children: [
        Expanded(
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.lightLavender,
              borderRadius: BorderRadius.circular(16),
              image: DecorationImage(
                image: FileImage(_selectedImage!),
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _selectedImage = null),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retake'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _processReceipt(_selectedImage!),
                  icon: const Icon(Icons.check),
                  label: const Text('Process'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

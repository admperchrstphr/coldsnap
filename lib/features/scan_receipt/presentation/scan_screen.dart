import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/clay_icon.dart';
import '../../../core/widgets/soft_card.dart';
import '../data/ocr_service.dart';
import 'ocr_review_screen.dart';

/// Scan screen - scan supply receipts to update inventory
/// Uses camera to capture receipt; [OcrService] reads it with AI and falls
/// back to on-device ML Kit when AI is unavailable.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  // The picker resizes natively (fast, low memory). Decoding full-size
  // 50–200 MP photos in Dart froze or crashed low-RAM phones.
  // 2048 px keeps small receipt print readable for both OCR engines.
  static const double _maxImageDimension = 2048;
  static const int _imageQuality = 85;

  final ImagePicker _picker = ImagePicker();
  final OcrService _ocrService = OcrService();
  bool _isProcessing = false;
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    _ocrService.initialize();
  }

  Future<void> _pickFromCamera() => _pickImage(ImageSource.camera);

  Future<void> _pickFromGallery() => _pickImage(ImageSource.gallery);

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: _maxImageDimension,
        maxHeight: _maxImageDimension,
        imageQuality: _imageQuality,
      );
      if (image == null || !mounted) return;
      final file = File(image.path);
      setState(() => _selectedImage = file);
      await _processReceipt(file);
    } catch (e) {
      debugPrint('Image pick failed: $e');
      _showError(
        source == ImageSource.camera
            ? "Couldn't open the camera. Check camera permission and try again."
            : "Couldn't open that photo. Please choose another one.",
      );
    }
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
        final saved = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (context) => OcrReviewScreen(
              extractedProducts: result.products,
              receiptImage: imageFile,
              rawText: result.rawText,
              scannedOnDevice: result.source == OcrSource.onDevice,
            ),
          ),
        );
        if (saved == true) _finishScan();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        debugPrint('Receipt processing failed: $e');
        _showError('Something went wrong. Please try again.');
      }
    }
  }

  /// Clears the saved receipt so the same stock cannot be added twice, then
  /// returns Home when this screen was opened from there.
  void _finishScan() {
    if (!mounted) return;
    setState(() => _selectedImage = null);
    if (Navigator.canPop(context)) Navigator.pop(context);
  }

  void _showError(String message) {
    if (!mounted) return;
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
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          const SizedBox(height: 12),
          const Center(
            child: ClayIconTile(
              ClayIcons.receipt,
              size: 128,
              tint: AppColors.cream,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Scan a supply receipt',
            style: AppTextStyles.sectionTitle.copyWith(fontSize: 22),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'We read the products for you. You check them before anything is saved.',
            style: AppTextStyles.bodySecondary.merge(
              textTheme.bodySmall?.copyWith(fontSize: 14),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: _SourceCard(
                  icon: ClayIcons.camera,
                  label: 'Take photo',
                  highlighted: true,
                  onTap: _pickFromCamera,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SourceCard(
                  icon: ClayIcons.gallery,
                  label: 'From gallery',
                  onTap: _pickFromGallery,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          const _ScanSteps(),
        ],
      ),
    );
  }

  Widget _buildProcessingState() {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ClayIconTile(
              ClayIcons.receipt,
              size: 112,
              tint: AppColors.cream,
            ),
            const SizedBox(height: 28),
            const SizedBox(
              width: 160,
              child: LinearProgressIndicator(
                minHeight: 6,
                borderRadius: BorderRadius.all(Radius.circular(6)),
              ),
            ),
            const SizedBox(height: 20),
            Text('Reading your receipt…', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 6),
            Text(
              'This usually takes a few seconds.',
              style: AppTextStyles.bodySecondary.merge(
                textTheme.bodySmall?.copyWith(fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(SoftCard.radius),
                image: DecorationImage(
                  image: FileImage(_selectedImage!),
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => setState(() => _selectedImage = null),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Retake'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _processReceipt(_selectedImage!),
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Read it'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Big tappable card for choosing where the receipt photo comes from.
class _SourceCard extends StatelessWidget {
  final ClayIcons icon;
  final String label;
  final VoidCallback onTap;

  /// The recommended choice gets a lavender tint.
  final bool highlighted;

  const _SourceCard({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SoftCard(
      onTap: onTap,
      color: highlighted ? colorScheme.primary.withValues(alpha: 0.14) : null,
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 12),
      child: Column(
        children: [
          ClayIcon(icon, size: 64),
          const SizedBox(height: 12),
          Text(
            label,
            style: AppTextStyles.button.copyWith(
              fontWeight: FontWeight.w700,
              color: highlighted ? colorScheme.primary : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// Three short steps so the user knows nothing is saved without review.
class _ScanSteps extends StatelessWidget {
  const _ScanSteps();

  static const List<String> _steps = [
    'Snap the whole receipt, flat and well lit',
    'Check and fix the products we found',
    'Confirm to update your inventory',
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SoftCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('How it works', style: AppTextStyles.friendlyAccent),
          const SizedBox(height: 12),
          for (var i = 0; i < _steps.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: i == _steps.length - 1 ? 0 : 10),
              child: Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${i + 1}',
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _steps[i],
                      style: AppTextStyles.body.merge(textTheme.bodyMedium),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

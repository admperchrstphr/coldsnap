import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/status_tone.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_message.dart';
import '../../../core/widgets/clay_icon.dart';
import '../../../core/widgets/quantity_stepper.dart';
import '../../../core/widgets/soft_card.dart';
import '../../../core/widgets/state_message.dart';
import '../../../core/widgets/status_badge.dart';
import '../../inventory/data/product_repository.dart';
import '../data/vertex_ai_ocr_service.dart';

/// OCR Review screen - review and correct AI-extracted products
/// User can edit product names and quantities before saving to inventory
class OcrReviewScreen extends StatefulWidget {
  final List<LegacyExtractedProduct> extractedProducts;
  final File receiptImage;
  final String rawText;

  /// True when the offline backup scanner was used; its results are less
  /// reliable, so the screen asks the user to double-check them.
  final bool scannedOnDevice;

  /// Replaced by tests; the app uses the signed-in user's inventory.
  final ProductRepository? repository;

  const OcrReviewScreen({
    super.key,
    this.repository,
    required this.extractedProducts,
    required this.receiptImage,
    required this.rawText,
    this.scannedOnDevice = false,
  });

  @override
  State<OcrReviewScreen> createState() => _OcrReviewScreenState();
}

/// One product row being edited. The text fields hold the values, so typing is
/// never interrupted by a rebuild; they are parsed only when needed.
class EditableProduct {
  final double confidence;
  final TextEditingController nameController;
  final TextEditingController quantityController;
  final TextEditingController priceController;

  EditableProduct({
    String name = '',
    int quantity = 1,
    double price = 0,
    this.confidence = 1,
  }) : nameController = TextEditingController(text: name),
       quantityController = TextEditingController(text: '$quantity'),
       priceController = TextEditingController(
         text: price > 0 ? price.toStringAsFixed(2) : '',
       );

  /// Create from LegacyExtractedProduct (from AI OCR)
  factory EditableProduct.fromExtracted(LegacyExtractedProduct extracted) {
    return EditableProduct(
      name: extracted.name,
      quantity: extracted.quantity,
      price: extracted.price ?? 0,
      confidence: extracted.confidence,
    );
  }

  String get name => nameController.text.trim();

  /// 0 when the field is empty.
  int get quantity => int.tryParse(quantityController.text) ?? 0;

  /// 0 when the field is empty; the owner can add a price later.
  double get price => double.tryParse(priceController.text) ?? 0;

  void dispose() {
    nameController.dispose();
    quantityController.dispose();
    priceController.dispose();
  }
}

class _OcrReviewScreenState extends State<OcrReviewScreen> {
  static const int _maxQuantity = 9999;

  // Rows the scanner was less sure about get a "please check" badge.
  static const double _lowConfidence = 0.7;

  final _formKey = GlobalKey<FormState>();
  late final ProductRepository _repository =
      widget.repository ?? ProductRepository();
  late final List<EditableProduct> _products;

  // Removed rows are kept until the screen closes, because their text fields
  // are still on screen for the current frame.
  final List<EditableProduct> _removed = [];
  bool _isSaving = false;
  bool _showRawText = false;

  @override
  void initState() {
    super.initState();
    _products = widget.extractedProducts
        .map(EditableProduct.fromExtracted)
        .toList();
  }

  @override
  void dispose() {
    for (final product in [..._products, ..._removed]) {
      product.dispose();
    }
    super.dispose();
  }

  void _removeProduct(EditableProduct product) {
    setState(() {
      _products.remove(product);
      _removed.add(product);
    });
  }

  void _addManualProduct() {
    setState(() => _products.add(EditableProduct()));
  }

  Future<void> _saveProducts() async {
    if (_isSaving) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      showAppMessage(
        context,
        'Some products still need a name or quantity.',
        tone: StatusTone.warning,
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final result = await _repository.receiveStock([
        for (final product in _products)
          ReceivedItem(
            name: product.name,
            quantity: product.quantity,
            price: product.price,
          ),
      ]);
      if (!mounted) return;
      showAppMessage(
        context,
        _successMessage(result),
        tone: StatusTone.success,
      );
      // `true` tells the scan screen this receipt is done.
      Navigator.pop(context, true);
    } catch (error) {
      debugPrint('Saving scanned products failed: $error');
      if (!mounted) return;
      setState(() => _isSaving = false);
      showAppMessage(
        context,
        'Products were not saved. Please try again.',
        tone: StatusTone.danger,
      );
    }
  }

  String _successMessage(ReceiveStockResult result) => [
    if (result.added > 0) '${formatCount(result.added, 'new product')} added',
    if (result.restocked > 0) '${result.restocked} restocked',
  ].join(', ');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Review products'),
        actions: [
          if (widget.rawText.trim().isNotEmpty)
            IconButton(
              icon: Icon(
                _showRawText ? Icons.image_rounded : Icons.notes_rounded,
              ),
              tooltip: _showRawText
                  ? 'Show receipt photo'
                  : 'Show scanned text',
              onPressed: () => setState(() => _showRawText = !_showRawText),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        // Not a lazy list: validation has to reach rows that are off screen.
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _showRawText
                  ? _RawText(widget.rawText)
                  : _ReceiptPhoto(widget.receiptImage),
              if (widget.scannedOnDevice) ...[
                const SizedBox(height: 12),
                const _OfflineScanNotice(),
              ],
              const SizedBox(height: 16),
              if (_products.isEmpty)
                const StateMessage(
                  icon: ClayIcons.receipt,
                  title: 'No products found',
                  message:
                      'Add them yourself, or go back and take a new photo.',
                ),
              for (final product in _products)
                _buildProductCard(product, key: ObjectKey(product)),
              TextButton.icon(
                onPressed: _isSaving ? null : _addManualProduct,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add missing product'),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildSaveBar(),
    );
  }

  Widget _buildProductCard(EditableProduct product, {required Key key}) {
    return SoftCard(
      key: key,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (product.confidence < _lowConfidence) ...[
            const StatusBadge(label: 'Please check', tone: StatusTone.warning),
            const SizedBox(height: 12),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: product.nameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Product name'),
                  style: AppTextStyles.productName,
                  validator: (_) =>
                      product.name.isEmpty ? 'Enter a product name' : null,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                tooltip: 'Remove product',
                onPressed: _isSaving ? null : () => _removeProduct(product),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: product.quantityController,
                    decoration: const InputDecoration(labelText: 'Boxes'),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                    ],
                    validator: (_) =>
                        product.quantity < 1 ? 'Enter 1 or more' : null,
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  // Listens to the field so the buttons follow typed numbers.
                  child: ValueListenableBuilder(
                    valueListenable: product.quantityController,
                    builder: (context, _, _) => QuantityStepper(
                      value: product.quantity,
                      max: _maxQuantity,
                      showValue: false,
                      onChanged: (value) =>
                          product.quantityController.text = '$value',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextFormField(
              controller: product.priceController,
              decoration: const InputDecoration(
                labelText: 'Price per box',
                prefixText: '₱ ',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveBar() {
    final count = _products.length;
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: _isSaving || count == 0 ? null : _saveProducts,
          child: _isSaving
              ? const SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              : Text(
                  count == 0
                      ? 'Add to inventory'
                      : 'Add ${formatCount(count, 'product')} to inventory',
                ),
        ),
      ),
    );
  }
}

class _ReceiptPhoto extends StatelessWidget {
  final File image;

  const _ReceiptPhoto(this.image);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(SoftCard.radius),
      child: Image.file(
        image,
        height: 140,
        width: double.infinity,
        fit: BoxFit.cover,
        // The preview is small, so do not hold a full camera photo in memory.
        cacheWidth: 1080,
        semanticLabel: 'Photo of the scanned receipt',
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
  }
}

class _RawText extends StatelessWidget {
  final String text;

  const _RawText(this.text);

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      child: SelectableText(text, style: AppTextStyles.bodySecondary),
    );
  }
}

class _OfflineScanNotice extends StatelessWidget {
  const _OfflineScanNotice();

  @override
  Widget build(BuildContext context) {
    final foreground = StatusTone.warning.foreground(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: StatusTone.warning.background(context),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.phone_android_rounded, size: 20, color: foreground),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Read by the backup scanner on this phone. '
              'Please check names, boxes, and prices.',
              style: AppTextStyles.bodySecondary.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

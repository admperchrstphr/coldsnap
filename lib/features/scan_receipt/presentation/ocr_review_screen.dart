import 'dart:io';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/product.dart';
import '../../inventory/data/product_repository.dart';
import '../data/vertex_ai_ocr_service.dart';

/// OCR Review screen - review and correct AI-extracted products
/// User can edit product names and quantities before saving to inventory
class OcrReviewScreen extends StatefulWidget {
  final List<LegacyExtractedProduct> extractedProducts;
  final File receiptImage;
  final String rawText;

  const OcrReviewScreen({
    super.key,
    required this.extractedProducts,
    required this.receiptImage,
    required this.rawText,
  });

  @override
  State<OcrReviewScreen> createState() => _OcrReviewScreenState();
}

/// Mutable product for editing in the review screen
class EditableProduct {
  String name;
  int quantity;
  double price;
  final String rawText;
  final double confidence;
  // Controllers for controlled text fields
  final TextEditingController nameController;
  final TextEditingController quantityController;
  final TextEditingController priceController;

  EditableProduct({
    required this.name,
    required this.quantity,
    this.price = 0.0,
    this.rawText = '',
    this.confidence = 0.5,
  }) : nameController = TextEditingController(text: name),
       quantityController = TextEditingController(text: quantity.toString()),
       priceController = TextEditingController(text: price > 0 ? price.toStringAsFixed(2) : '');

  /// Create from LegacyExtractedProduct (from AI OCR)
  factory EditableProduct.fromExtracted(LegacyExtractedProduct extracted) {
    return EditableProduct(
      name: extracted.name,
      quantity: extracted.quantity,
      price: extracted.price ?? 0.0,
      rawText: extracted.rawText,
      confidence: extracted.confidence,
    );
  }

  void dispose() {
    nameController.dispose();
    quantityController.dispose();
    priceController.dispose();
  }

  void updateQuantity(int newQuantity) {
    quantity = newQuantity;
    quantityController.text = newQuantity.toString();
  }

  void updatePrice(double newPrice) {
    price = newPrice;
    priceController.text = newPrice > 0 ? newPrice.toStringAsFixed(2) : '';
  }

  void updateName(String newName) {
    name = newName;
    nameController.text = newName;
  }
}

class _OcrReviewScreenState extends State<OcrReviewScreen> {
  final ProductRepository _repository = ProductRepository();
  late List<EditableProduct> _products;
  bool _isLoading = false;
  bool _showRawText = false;

  @override
  void initState() {
    super.initState();
    _products = widget.extractedProducts
        .map(EditableProduct.fromExtracted)
        .toList();
  }

  void _updateProductName(int index, String name) {
    setState(() => _products[index].updateName(name));
  }

  void _updateProductQuantity(int index, int quantity) {
    setState(() => _products[index].updateQuantity(quantity));
  }

  void _updateProductPrice(int index, double price) {
    setState(() => _products[index].updatePrice(price));
  }

  void _removeProduct(int index) {
    _products[index].dispose();
    setState(() => _products.removeAt(index));
  }

  void _addManualProduct() {
    setState(() {
      _products.add(EditableProduct(name: '', quantity: 1, confidence: 0.5));
    });
  }

  Future<void> _saveProducts() async {
    if (_products.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No products to save'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    // Validate all products have names
    final invalidProducts = _products
        .where((p) => p.name.trim().isEmpty)
        .toList();
    if (invalidProducts.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all product names'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      int addedCount = 0;
      int mergedCount = 0;

      for (final extracted in _products) {
        final trimmedName = extracted.name.trim();

        // Check if a product with the same name already exists
        final existing = await _repository.findProductByName(trimmedName);

        if (existing != null) {
          // Merge: add quantity to existing product
          await _repository.incrementQuantity(existing.id, extracted.quantity);
          // Update price if the new one has a price and existing doesn't
          if (extracted.price > 0 && existing.price == 0) {
            await _repository.updateProduct(
              existing.copyWith(price: extracted.price),
            );
          }
          mergedCount++;
        } else {
          // Add as new product
          final product = Product(
            id: '',
            name: trimmedName,
            quantity: extracted.quantity,
            price: extracted.price,
          );
          await _repository.addProduct(product);
          addedCount++;
        }
      }

      if (mounted) {
        final message = mergedCount > 0
            ? '$addedCount added, $mergedCount merged with existing'
            : '$addedCount products added to inventory';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: AppColors.success),
        );
        Navigator.popUntil(context, (route) => route.isFirst);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.description),
            tooltip: 'View raw text',
            onPressed: () => setState(() => _showRawText = !_showRawText),
          ),
        ],
      ),
      body: Column(
        children: [
          // Receipt thumbnail
          if (!_showRawText) _buildReceiptThumbnail(),

          // Raw text view
          if (_showRawText) _buildRawTextView(),

          // Product list
          Expanded(
            child: _products.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _products.length,
                    itemBuilder: (context, index) {
                      return _buildProductCard(index);
                    },
                  ),
          ),

          // Bottom actions
          _buildBottomActions(),
        ],
      ),
    );
  }

  Widget _buildReceiptThumbnail() {
    return Container(
      height: 120,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightLavender),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.file(widget.receiptImage, fit: BoxFit.cover),
            Container(
              color: Colors.black.withValues(alpha: 0.3),
              child: Center(
                child: Text(
                  'Receipt',
                  style: AppTextStyles.button.copyWith(color: AppColors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRawTextView() {
    return Container(
      height: 200,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightLavender),
      ),
      child: SingleChildScrollView(
        child: Text(
          widget.rawText,
          style: AppTextStyles.bodySecondary.copyWith(
            fontFamily: 'monospace',
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.edit_note, size: 64, color: AppColors.secondaryText),
          const SizedBox(height: 16),
          Text('No products detected', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 8),
          Text(
            'Add products manually below',
            style: AppTextStyles.bodySecondary,
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(int index) {
    final product = _products[index];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with remove button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Product ${index + 1}',
                  style: AppTextStyles.bodySecondary,
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () => _removeProduct(index),
                  color: AppColors.danger,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Product name field
            TextFormField(
              controller: product.nameController,
              decoration: const InputDecoration(
                labelText: 'Product Name',
                hintText: 'e.g., Chocolate Ice Cream',
              ),
              style: AppTextStyles.productName,
              onChanged: (value) => _updateProductName(index, value),
            ),
            const SizedBox(height: 12),

            // Quantity field
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: product.quantityController,
                    decoration: const InputDecoration(
                      labelText: 'Quantity',
                      suffixText: 'boxes',
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      final qty = int.tryParse(value) ?? 0;
                      _updateProductQuantity(index, qty);
                    },
                  ),
                ),
                const SizedBox(width: 16),

                // Quick quantity buttons
                _buildQuantityButton(index, -1, Icons.remove),
                const SizedBox(width: 8),
                _buildQuantityButton(index, 1, Icons.add),
              ],
            ),
            const SizedBox(height: 12),

            // Price field
            TextFormField(
              controller: product.priceController,
              decoration: const InputDecoration(
                labelText: 'Price (₱)',
                hintText: 'e.g., 1250.00',
                prefixText: '₱ ',
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) {
                final price = double.tryParse(value) ?? 0.0;
                _updateProductPrice(index, price);
              },
            ),

            // Raw text hint
            if (product.rawText.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Detected: "${product.rawText}"',
                style: AppTextStyles.caption.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQuantityButton(int index, int delta, IconData icon) {
    return InkWell(
      onTap: () {
        final newQty = (_products[index].quantity + delta).clamp(0, 9999);
        _updateProductQuantity(index, newQty);
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.softLavender,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.primaryLavender),
      ),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.lightLavender.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Add manual product button
            TextButton.icon(
              onPressed: _addManualProduct,
              icon: const Icon(Icons.add),
              label: const Text('Add Missing Product'),
            ),
            const SizedBox(height: 12),

            // Save button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveProducts,
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      )
                    : Text('Add ${_products.length} Products to Inventory'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

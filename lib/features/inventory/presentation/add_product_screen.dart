import 'package:flutter/material.dart';
import '../../../core/theme/status_tone.dart';
import '../../../core/widgets/app_message.dart';
import '../../../core/widgets/bottom_action_bar.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../models/product.dart';
import '../data/product_repository.dart';

/// Short form for adding a product, or for editing one when [product] is set.
/// Closes with the saved [Product] so the caller can show the new values.
class AddProductScreen extends StatefulWidget {
  final Product? product;

  /// Only tests pass this in.
  final ProductRepository? repository;

  const AddProductScreen({super.key, this.product, this.repository});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  static const List<String> _categories = [
    'Chocolate',
    'Vanilla',
    'Fruit',
    'Special',
    'Classic',
  ];

  final _formKey = GlobalKey<FormState>();
  late final ProductRepository _repository =
      widget.repository ?? ProductRepository();
  late final _nameController = TextEditingController(
    text: widget.product?.name,
  );
  late final _quantityController = TextEditingController(
    text: widget.product?.quantity.toString(),
  );
  late final _priceController = TextEditingController(
    text: widget.product?.price.toStringAsFixed(2),
  );
  late String? _category = widget.product?.category;
  bool _isSaving = false;

  bool get _isEditing => widget.product != null;

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  // People type "1,200.50" the way it is printed on receipts.
  static String _withoutCommas(String? text) =>
      (text ?? '').replaceAll(',', '').trim();

  static String? _validateName(String? value) =>
      (value ?? '').trim().isEmpty ? 'Enter the product name' : null;

  static String? _validateQuantity(String? value) {
    final quantity = int.tryParse(_withoutCommas(value));
    if (quantity == null) return 'Enter a whole number';
    return quantity < 0 ? 'Use 0 or more' : null;
  }

  static String? _validatePrice(String? value) {
    final price = double.tryParse(_withoutCommas(value));
    if (price == null || !price.isFinite) return 'Enter a price';
    return price < 0 ? 'Use 0 or more' : null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    // Start from the existing product so its creation date is kept.
    final product =
        (widget.product ??
                const Product(id: '', name: '', quantity: 0, price: 0))
            .copyWith(
              name: _nameController.text.trim(),
              quantity: int.parse(_withoutCommas(_quantityController.text)),
              price: double.parse(_withoutCommas(_priceController.text)),
              category: _category,
            );

    try {
      final Product saved;
      if (_isEditing) {
        await _repository.updateProduct(product);
        saved = product;
      } else {
        saved = await _repository.addProduct(product);
      }
      if (!mounted) return;
      showAppMessage(
        context,
        _isEditing ? 'Changes saved' : '${saved.name} added',
        tone: StatusTone.success,
      );
      Navigator.pop(context, saved);
    } catch (error) {
      debugPrint('Saving product failed: $error');
      if (!mounted) return;
      setState(() => _isSaving = false);
      showAppMessage(
        context,
        'The product was not saved. Please try again.',
        tone: StatusTone.danger,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // A product saved elsewhere may have a category that is not in our list.
    final savedCategory = widget.product?.category;
    final categories = [
      ..._categories,
      if (savedCategory != null && !_categories.contains(savedCategory))
        savedCategory,
    ];

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit product' : 'Add product')),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Product name',
                  hintText: 'Mango Sorbet',
                ),
                validator: _validateName,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _category,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Category (optional)',
                ),
                items: [
                  for (final category in categories)
                    DropdownMenuItem(value: category, child: Text(category)),
                ],
                onChanged: (value) => _category = value,
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _quantityController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Boxes',
                        hintText: '0',
                      ),
                      validator: _validateQuantity,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Price per box',
                        hintText: '0.00',
                        prefixText: '₱ ',
                      ),
                      onFieldSubmitted: (_) => _save(),
                      validator: _validatePrice,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        child: PrimaryButton(
          label: _isEditing ? 'Save changes' : 'Add product',
          isLoading: _isSaving,
          onPressed: _save,
        ),
      ),
    );
  }
}

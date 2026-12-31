import 'package:flutter/material.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/status_tone.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_message.dart';
import '../../../core/widgets/product_avatar.dart';
import '../../../core/widgets/soft_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../models/product.dart';
import '../data/product_repository.dart';
import 'add_product_screen.dart';

/// One product: stock controls, price, and the value of what is on hand.
class ProductDetailScreen extends StatefulWidget {
  final Product product;

  /// Only tests pass this in.
  final ProductRepository? repository;

  const ProductDetailScreen({
    super.key,
    required this.product,
    this.repository,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  static const int _bulkStep = 10;

  late final ProductRepository _repository =
      widget.repository ?? ProductRepository();
  late Product _product = widget.product;
  bool _isSaving = false;

  Future<void> _changeStock(int delta) async {
    final newQuantity = _product.quantity + delta;

    // The repository deletes a product that reaches zero, so ask first.
    if (newQuantity <= 0) {
      await _delete(
        title: 'Remove the last stock?',
        message: '${_product.name} will also leave your inventory.',
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      if (delta > 0) {
        await _repository.incrementQuantity(_product.id, delta);
      } else {
        await _repository.decrementQuantity(_product.id, -delta);
      }
      if (!mounted) return;
      setState(() => _product = _product.copyWith(quantity: newQuantity));
    } catch (error) {
      debugPrint('Changing stock failed: $error');
      if (!mounted) return;
      showAppMessage(
        context,
        'Stock was not changed. Please try again.',
        tone: StatusTone.danger,
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _edit() async {
    final updated = await Navigator.push<Product>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AddProductScreen(product: _product, repository: _repository),
      ),
    );
    if (updated != null && mounted) setState(() => _product = updated);
  }

  Future<void> _delete({required String title, required String message}) async {
    final confirmed = await confirmDestructive(
      context,
      title: title,
      message: message,
      confirmLabel: 'Delete product',
    );
    if (!confirmed || !mounted) return;

    setState(() => _isSaving = true);
    try {
      await _repository.deleteProduct(_product.id);
      if (!mounted) return;
      showAppMessage(
        context,
        '${_product.name} deleted',
        tone: StatusTone.success,
      );
      Navigator.pop(context);
    } catch (error) {
      debugPrint('Deleting product failed: $error');
      if (!mounted) return;
      setState(() => _isSaving = false);
      showAppMessage(
        context,
        'The product was not deleted. Please try again.',
        tone: StatusTone.danger,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final category = _product.category;
    final danger = StatusTone.danger.foreground(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit product',
            onPressed: _isSaving ? null : _edit,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Center(child: ProductAvatar(name: _product.name, size: 96)),
            const SizedBox(height: 16),
            Text(
              _product.name,
              textAlign: TextAlign.center,
              style: AppTextStyles.pageTitle,
            ),
            if (category != null)
              Text(
                category,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySecondary.muted(context),
              ),
            const SizedBox(height: 10),
            Center(child: StatusBadge.stock(_product.stockStatus)),
            const SizedBox(height: 24),
            _buildStockCard(),
            const SizedBox(height: 12),
            SoftCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  _ValueRow(
                    label: 'Price per box',
                    value: formatPeso(_product.price),
                  ),
                  const SizedBox(height: 12),
                  _ValueRow(
                    label: 'Value on hand',
                    value: formatPeso(_product.price * _product.quantity),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            TextButton.icon(
              onPressed: _isSaving
                  ? null
                  : () => _delete(
                      title: 'Delete ${_product.name}?',
                      message:
                          'It will be removed from your inventory for good.',
                    ),
              style: TextButton.styleFrom(
                foregroundColor: danger,
                minimumSize: const Size.fromHeight(48),
              ),
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Delete product'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStockCard() {
    final quantity = _product.quantity;
    return SoftCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Row(
            children: [
              IconButton.filledTonal(
                iconSize: 28,
                tooltip: 'Remove one',
                onPressed: _isSaving || quantity == 0
                    ? null
                    : () => _changeStock(-1),
                icon: const Icon(Icons.remove_rounded),
              ),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  label: formatCount(quantity, 'box', 'boxes'),
                  excludeSemantics: true,
                  child: Column(
                    children: [
                      Text(
                        '$quantity',
                        style: AppTextStyles.number.copyWith(fontSize: 44),
                      ),
                      Text(
                        quantity == 1 ? 'box in stock' : 'boxes in stock',
                        style: AppTextStyles.bodySecondary.muted(context),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton.filledTonal(
                iconSize: 28,
                tooltip: 'Add one',
                onPressed: _isSaving ? null : () => _changeStock(1),
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: _isSaving || quantity < _bulkStep
                      ? null
                      : () => _changeStock(-_bulkStep),
                  child: const Text('Remove $_bulkStep'),
                ),
              ),
              Expanded(
                child: TextButton(
                  onPressed: _isSaving ? null : () => _changeStock(_bulkStep),
                  child: const Text('Add $_bulkStep'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ValueRow extends StatelessWidget {
  final String label;
  final String value;

  const _ValueRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: AppTextStyles.body)),
        const SizedBox(width: 12),
        Text(value, style: AppTextStyles.number),
      ],
    );
  }
}

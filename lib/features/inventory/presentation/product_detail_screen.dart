import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/product.dart';
import '../data/product_repository.dart';
import 'add_product_screen.dart';

/// Product Detail screen - view full product info and manage stock
class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final ProductRepository _repository = ProductRepository();
  late Product _product;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _product = widget.product;
  }

  void _refreshProduct(Product updatedProduct) {
    setState(() => _product = updatedProduct);
  }

  Future<void> _adjustQuantity(int delta) async {
    final newQuantity = _product.quantity + delta;
    if (newQuantity < 0) return;

    setState(() => _isLoading = true);

    try {
      if (delta > 0) {
        await _repository.incrementQuantity(_product.id, delta);
      } else {
        await _repository.decrementQuantity(_product.id, -delta);
      }

      // Re-fetch to get the updated product
      final updated = await _repository.getProduct(_product.id);
      if (updated != null && mounted) {
        _refreshProduct(updated);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Stock updated to $newQuantity'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update stock: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _navigateToEdit() async {
    final result = await Navigator.push<Product>(
      context,
      MaterialPageRoute(
        builder: (context) => AddProductScreen(product: _product),
      ),
    );

    if (result != null && mounted) {
      _refreshProduct(result);
    }
  }

  Future<void> _deleteProduct() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Are you sure you want to delete "${_product.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await _repository.deleteProduct(_product.id);
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${_product.name} deleted'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete: $e'),
              backgroundColor: AppColors.danger,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_product.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit Product',
            onPressed: _navigateToEdit,
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'delete') _deleteProduct();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, size: 20, color: AppColors.danger),
                    SizedBox(width: 12),
                    Text('Delete', style: TextStyle(color: AppColors.danger)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product header with emoji
            Center(
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: _getStockBackgroundColor(),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: _getStockBackgroundColor().withValues(
                            alpha: 0.3,
                          ),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        _product.displayEmoji,
                        style: const TextStyle(fontSize: 56),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _product.name,
                    style: AppTextStyles.pageTitle.copyWith(fontSize: 28),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  _StockBadge(status: _product.stockStatus),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Category section
            if (_product.category != null) ...[
              _buildSectionTitle('Category'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Text(
                        _categoryEmoji(_product.category!),
                        style: const TextStyle(fontSize: 24),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _product.category!,
                        style: AppTextStyles.productName,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Stock management section
            _buildSectionTitle('Stock'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Current quantity
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${_product.quantity}',
                          style: AppTextStyles.number.copyWith(
                            fontSize: 48,
                            color: _getStockTextColor(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'boxes',
                          style: AppTextStyles.bodySecondary.copyWith(
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Quick adjust buttons
                    Row(
                      children: [
                        Expanded(
                          child: _AdjustButton(
                            icon: Icons.remove,
                            label: 'Remove',
                            color: AppColors.danger,
                            onPressed: _isLoading
                                ? null
                                : () => _adjustQuantity(-1),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _AdjustButton(
                            icon: Icons.add,
                            label: 'Add',
                            color: AppColors.success,
                            onPressed: _isLoading
                                ? null
                                : () => _adjustQuantity(1),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _AdjustButton(
                            icon: Icons.remove,
                            label: 'Remove 10',
                            color: AppColors.warning,
                            onPressed: _isLoading
                                ? null
                                : () => _adjustQuantity(-10),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _AdjustButton(
                            icon: Icons.add,
                            label: 'Add 10',
                            color: AppColors.primaryLavender,
                            onPressed: _isLoading
                                ? null
                                : () => _adjustQuantity(10),
                          ),
                        ),
                      ],
                    ),

                    // Loading indicator
                    if (_isLoading)
                      const Padding(
                        padding: EdgeInsets.only(top: 16),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Price section
            _buildSectionTitle('Price'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(
                      Icons.attach_money,
                      color: AppColors.primaryLavender,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '₱${_product.price.toStringAsFixed(2)}',
                      style: AppTextStyles.number.copyWith(fontSize: 24),
                    ),
                    const Spacer(),
                    Text('per box', style: AppTextStyles.bodySecondary),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Total value
            _buildSectionTitle('Inventory Value'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(
                      Icons.account_balance_wallet,
                      color: AppColors.primaryLavender,
                    ),
                    const SizedBox(width: 12),
                    Text('Total: ', style: AppTextStyles.body),
                    Text(
                      '₱${(_product.price * _product.quantity).toStringAsFixed(2)}',
                      style: AppTextStyles.number.copyWith(
                        fontSize: 24,
                        color: AppColors.primaryLavender,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Delete button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _deleteProduct,
                icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                label: const Text(
                  'Delete Product',
                  style: TextStyle(color: AppColors.danger),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: AppColors.danger),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(title, style: AppTextStyles.sectionTitle),
    );
  }

  Color _getStockBackgroundColor() {
    switch (_product.stockStatus) {
      case StockStatus.inStock:
        return AppColors.softMint;
      case StockStatus.lowStock:
        return AppColors.softYellow;
      case StockStatus.outOfStock:
        return AppColors.softPink;
    }
  }

  Color _getStockTextColor() {
    switch (_product.stockStatus) {
      case StockStatus.inStock:
        return const Color(0xFF5A9E6D);
      case StockStatus.lowStock:
        return const Color(0xFFC49A3C);
      case StockStatus.outOfStock:
        return const Color(0xFFC45E5E);
    }
  }

  String _categoryEmoji(String category) {
    final emojis = {
      'Chocolate': '🍫',
      'Vanilla': '🍦',
      'Fruit': '🍓',
      'Special': '✨',
      'Classic': '🍨',
    };
    return emojis[category] ?? '🍦';
  }
}

/// Stock status badge widget
class _StockBadge extends StatelessWidget {
  final StockStatus status;

  const _StockBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getBackgroundColor(),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _getLabel(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: _getTextColor(),
        ),
      ),
    );
  }

  String _getLabel() {
    switch (status) {
      case StockStatus.inStock:
        return 'In Stock';
      case StockStatus.lowStock:
        return 'Low Stock';
      case StockStatus.outOfStock:
        return 'Out of Stock';
    }
  }

  Color _getTextColor() {
    switch (status) {
      case StockStatus.inStock:
        return const Color(0xFF5A9E6D);
      case StockStatus.lowStock:
        return const Color(0xFFC49A3C);
      case StockStatus.outOfStock:
        return const Color(0xFFC45E5E);
    }
  }

  Color _getBackgroundColor() {
    switch (status) {
      case StockStatus.inStock:
        return AppColors.softMint;
      case StockStatus.lowStock:
        return AppColors.softYellow;
      case StockStatus.outOfStock:
        return AppColors.softPink;
    }
  }
}

/// Quick adjust button for stock
class _AdjustButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onPressed;

  const _AdjustButton({
    required this.icon,
    required this.label,
    required this.color,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, color: color, size: 20),
      label: Text(label, style: TextStyle(color: color)),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: BorderSide(color: color),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/product.dart';
import '../data/product_repository.dart';
import 'add_product_screen.dart';
import 'product_detail_screen.dart';

/// Inventory screen - view and manage ice cream products
/// Displays product list with search, quantity, price, and stock status
/// Real-time sync with Firestore
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ProductRepository _repository = ProductRepository();
  String _searchQuery = '';

  // Multi-select state
  final Set<String> _selectedProductIds = {};
  bool _isSelectionMode = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
  }

  void _navigateToAddProduct() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddProductScreen()),
    );
  }

  void _navigateToProductDetail(Product product) {
    if (_isSelectionMode) {
      _toggleSelection(product.id);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProductDetailScreen(product: product),
        ),
      );
    }
  }

  void _toggleSelection(String productId) {
    setState(() {
      if (_selectedProductIds.contains(productId)) {
        _selectedProductIds.remove(productId);
      } else {
        _selectedProductIds.add(productId);
      }
      _isSelectionMode = _selectedProductIds.isNotEmpty;
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedProductIds.clear();
      _isSelectionMode = false;
    });
  }

  Future<void> _deleteSelectedProducts() async {
    // Capture context before the async gap so we never use a stale BuildContext
    final dialogContext = context;
    // Get current products from the stream
    final products = await _repository.watchProducts().first;
    final selectedProducts = products
        .where((p) => _selectedProductIds.contains(p.id))
        .toList();
    if (selectedProducts.isEmpty) return;

    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: dialogContext,
      builder: (_) => AlertDialog(
        title: const Text('Delete Selected Products'),
        content: Text(
          'Are you sure you want to delete ${selectedProducts.length} product(s)?',
        ),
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
      for (final product in selectedProducts) {
        await _repository.deleteProduct(product.id);
      }
      _clearSelection();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${selectedProducts.length} product(s) deleted'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
  }

  Future<void> _deleteProduct(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Are you sure you want to delete "${product.name}"?'),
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
      await _repository.deleteProduct(product.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${product.name} deleted'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _isSelectionMode
          ? AppBar(
              title: Text('${_selectedProductIds.length} selected'),
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: _clearSelection,
                tooltip: 'Clear selection',
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.delete, color: AppColors.danger),
                  onPressed: _deleteSelectedProducts,
                  tooltip: 'Delete selected',
                ),
              ],
              backgroundColor: AppColors.danger.withValues(alpha: 0.1),
            )
          : AppBar(
              title: const Text('Inventory'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: _navigateToAddProduct,
                  tooltip: 'Add Product',
                ),
              ],
            ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppColors.secondaryText,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.clear,
                          color: AppColors.secondaryText,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
              ),
            ),
          ),

          // Product list from Firestore
          Expanded(
            child: StreamBuilder<List<Product>>(
              stream: _repository.watchProducts(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _buildErrorState(snapshot.error.toString());
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final products = snapshot.data ?? [];

                // Filter by search query
                final filteredProducts = _searchQuery.isEmpty
                    ? products
                    : products
                          .where(
                            (p) => p.name.toLowerCase().contains(
                              _searchQuery.toLowerCase(),
                            ),
                          )
                          .toList();

                if (filteredProducts.isEmpty) {
                  return _searchQuery.isEmpty
                      ? _buildEmptyState()
                      : _buildNoResultsState();
                }

                return Column(
                  children: [
                    // Product count
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Text(
                            '${filteredProducts.length} products',
                            style: AppTextStyles.bodySecondary,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Product list
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filteredProducts.length,
                        itemBuilder: (context, index) {
                          final product = filteredProducts[index];
                          final isSelected = _selectedProductIds.contains(
                            product.id,
                          );
                          return _ProductCard(
                            product: product,
                            onTap: () => _navigateToProductDetail(product),
                            onLongPress: _isSelectionMode
                                ? null
                                : () => _toggleSelection(product.id),
                            onEdit: () => _navigateToProductDetail(product),
                            onDelete: () => _deleteProduct(product),
                            isSelected: isSelected,
                            onSelectionToggle: _isSelectionMode
                                ? () => _toggleSelection(product.id)
                                : null,
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddProduct,
        backgroundColor: AppColors.primaryLavender,
        child: const Icon(Icons.add, color: AppColors.white),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.softLavender,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.icecream_rounded,
                size: 40,
                color: AppColors.primaryLavender,
              ),
            ),
            const SizedBox(height: 24),
            Text('No ice cream yet!', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 8),
            Text(
              'Scan a supply receipt or add products\nmanually to get started.',
              style: AppTextStyles.bodySecondary,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _navigateToAddProduct,
              icon: const Icon(Icons.add),
              label: const Text('Add Product'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResultsState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 64,
            color: AppColors.secondaryText,
          ),
          const SizedBox(height: 16),
          Text('No products found', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 8),
          Text(
            'Try a different search term',
            style: AppTextStyles.bodySecondary,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: AppColors.danger),
            const SizedBox(height: 16),
            Text('Something went wrong', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 8),
            Text(
              'Please check your connection and try again.',
              style: AppTextStyles.bodySecondary,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Product card widget displaying product info and stock status
class _ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool isSelected;
  final VoidCallback? onSelectionToggle;

  const _ProductCard({
    required this.product,
    required this.onTap,
    this.onLongPress,
    required this.onEdit,
    required this.onDelete,
    this.isSelected = false,
    this.onSelectionToggle,
  });

  @override
  Widget build(BuildContext context) {
    final isSelectionMode = onSelectionToggle != null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: isSelectionMode ? onSelectionToggle : onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Selection checkbox (shown in selection mode)
              if (isSelectionMode) ...[
                Checkbox(
                  value: isSelected,
                  onChanged: (_) => onSelectionToggle?.call(),
                  activeColor: AppColors.primaryLavender,
                ),
                const SizedBox(width: 8),
              ],

              // Product emoji icon
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: _getStockBackgroundColor(),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    product.displayEmoji,
                    style: const TextStyle(fontSize: 28),
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Product info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name, style: AppTextStyles.productName),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          'Qty: ${product.quantity}',
                          style: AppTextStyles.bodySecondary,
                        ),
                        const SizedBox(width: 16),
                        Text(
                          '₱${product.price.toStringAsFixed(2)}',
                          style: AppTextStyles.bodySecondary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Stock status badge
              _StockBadge(status: product.stockStatus),

              // Edit/Delete menu
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (value) {
                  if (value == 'edit') onEdit();
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 20),
                        SizedBox(width: 12),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, size: 20, color: AppColors.danger),
                        SizedBox(width: 12),
                        Text(
                          'Delete',
                          style: TextStyle(color: AppColors.danger),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStockBackgroundColor() {
    switch (product.stockStatus) {
      case StockStatus.inStock:
        return AppColors.softMint;
      case StockStatus.lowStock:
        return AppColors.softYellow;
      case StockStatus.outOfStock:
        return AppColors.softPink;
    }
  }
}

/// Stock status badge widget
class _StockBadge extends StatelessWidget {
  final StockStatus status;

  const _StockBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(
        color: _getBackgroundColor(),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        _getLabel(),
        style: TextStyle(
          fontSize: 11,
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

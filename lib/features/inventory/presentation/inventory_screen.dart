import 'package:flutter/material.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/status_tone.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_message.dart';
import '../../../core/widgets/clay_icon.dart';
import '../../../core/widgets/product_avatar.dart';
import '../../../core/widgets/search_field.dart';
import '../../../core/widgets/selection_bar.dart';
import '../../../core/widgets/soft_card.dart';
import '../../../core/widgets/state_message.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../models/product.dart';
import '../data/product_repository.dart';
import 'add_product_screen.dart';
import 'product_detail_screen.dart';

/// Inventory tab: every product with its stock level and price.
///
/// Tap a product to open it. Hold a product to select several and delete them.
class InventoryScreen extends StatefulWidget {
  /// Only tests pass this in.
  final ProductRepository? repository;

  const InventoryScreen({super.key, this.repository});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  late final ProductRepository _repository =
      widget.repository ?? ProductRepository();

  // Kept in state so typing in the search box does not restart the stream.
  late Stream<List<Product>> _products = _repository.watchProducts();

  final Set<String> _selectedIds = {};
  String _searchQuery = '';

  bool get _isSelecting => _selectedIds.isNotEmpty;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openAddProduct() {
    Navigator.push(
      context,
      MaterialPageRoute<Product>(builder: (_) => const AddProductScreen()),
    );
  }

  void _openProduct(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailScreen(product: product),
      ),
    );
  }

  void _toggleSelection(String productId) {
    setState(() {
      if (!_selectedIds.remove(productId)) _selectedIds.add(productId);
    });
  }

  Future<void> _deleteSelected() async {
    final ids = _selectedIds.toList();
    final label = formatCount(ids.length, 'product');
    final confirmed = await confirmDestructive(
      context,
      title: 'Delete $label?',
      message: 'They will be removed from your inventory for good.',
      confirmLabel: 'Delete',
    );
    if (!confirmed) return;

    try {
      await Future.wait(ids.map(_repository.deleteProduct));
      if (!mounted) return;
      setState(_selectedIds.clear);
      showAppMessage(context, '$label deleted', tone: StatusTone.success);
    } catch (error) {
      debugPrint('Deleting products failed: $error');
      if (!mounted) return;
      showAppMessage(
        context,
        'Some products could not be deleted. Please try again.',
        tone: StatusTone.danger,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inventory')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: _isSelecting
                ? SelectionBar(
                    count: _selectedIds.length,
                    onCancel: () => setState(_selectedIds.clear),
                    onDelete: _deleteSelected,
                  )
                : SearchField(
                    controller: _searchController,
                    hint: 'Search products',
                    onChanged: (value) => setState(() => _searchQuery = value),
                  ),
          ),
          Expanded(
            child: StreamBuilder<List<Product>>(
              stream: _products,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  debugPrint('Inventory stream error: ${snapshot.error}');
                  return StateMessage(
                    icon: ClayIcons.warning,
                    title: 'Inventory did not load',
                    message: 'Check your connection and try again.',
                    action: OutlinedButton(
                      onPressed: () => setState(
                        () => _products = _repository.watchProducts(),
                      ),
                      child: const Text('Try again'),
                    ),
                  );
                }
                final products = snapshot.data;
                if (products == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                return _buildList(products);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: _isSelecting
          ? null
          : FloatingActionButton.extended(
              onPressed: _openAddProduct,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add product'),
            ),
    );
  }

  Widget _buildList(List<Product> products) {
    if (products.isEmpty) {
      return const StateMessage(
        icon: ClayIcons.iceCream,
        title: 'No ice cream yet!',
        message: 'Scan a supply receipt to add your first products.',
      );
    }

    final query = _searchQuery.trim().toLowerCase();
    final visible = products
        .where((product) => product.name.toLowerCase().contains(query))
        .toList();
    if (visible.isEmpty) {
      return const StateMessage(
        icon: ClayIcons.inventory,
        title: 'No products found',
        message: 'Try a different search.',
      );
    }

    return ListView.builder(
      // Bottom space keeps the last row clear of the add button.
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
      itemCount: visible.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Text(
              formatCount(visible.length, 'product'),
              style: AppTextStyles.bodySecondary.muted(context),
            ),
          );
        }
        final product = visible[index - 1];
        return _ProductCard(
          key: ValueKey(product.id),
          product: product,
          isSelecting: _isSelecting,
          isSelected: _selectedIds.contains(product.id),
          onTap: () => _isSelecting
              ? _toggleSelection(product.id)
              : _openProduct(product),
          onLongPress: () => _toggleSelection(product.id),
        );
      },
    );
  }
}

/// One product row: picture, name, stock, and price.
class _ProductCard extends StatelessWidget {
  final Product product;
  final bool isSelecting;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _ProductCard({
    super.key,
    required this.product,
    required this.isSelecting,
    required this.isSelected,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      onLongPress: onLongPress,
      child: Row(
        children: [
          if (isSelecting)
            Checkbox(value: isSelected, onChanged: (_) => onTap()),
          ProductAvatar(name: product.name, size: 56),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.productName,
                ),
                const SizedBox(height: 6),
                _StockLabel(product: product),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(formatPeso(product.price), style: AppTextStyles.number),
        ],
      ),
    );
  }
}

/// Stock badge that includes the number, so the list answers "how many?".
class _StockLabel extends StatelessWidget {
  final Product product;

  const _StockLabel({required this.product});

  @override
  Widget build(BuildContext context) => switch (product.stockStatus) {
    StockStatus.inStock => StatusBadge(
      label: '${product.quantity} in stock',
      tone: StatusTone.success,
    ),
    StockStatus.lowStock => StatusBadge(
      label: 'Only ${product.quantity} left',
      tone: StatusTone.warning,
    ),
    StockStatus.outOfStock => StatusBadge.stock(product.stockStatus),
  };
}

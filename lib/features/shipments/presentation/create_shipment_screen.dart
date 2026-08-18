import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/product.dart';
import '../../../models/shipment.dart';
import '../../inventory/data/product_repository.dart';
import 'shipment_review_screen.dart';

/// Create Shipment screen - build a shipment by selecting customer and products
/// Flow: 1. Select customer 2. Add products with quantities 3. Review total 4. Create
class CreateShipmentScreen extends StatefulWidget {
  const CreateShipmentScreen({super.key});

  @override
  State<CreateShipmentScreen> createState() => _CreateShipmentScreenState();
}

class _CreateShipmentScreenState extends State<CreateShipmentScreen> {
  final ProductRepository _repository = ProductRepository();
  final _formKey = GlobalKey<FormState>();
  final _customerController = TextEditingController();

  // Shipment items: product + quantity to ship
  final List<ShipmentItem> _items = [];

  bool _isLoading = false;
  bool _showCustomerStep = true;

  @override
  void dispose() {
    _customerController.dispose();
    super.dispose();
  }

  void _goToProductSelection() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _showCustomerStep = false);
  }

  Future<void> _addProducts() async {
    // Show product picker modal
    final selectedProducts = await showModalBottomSheet<List<Product>>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _ProductPickerSheet(
        repository: _repository,
        existingItems: _items.map((i) => i.product).toList(),
      ),
    );

    if (selectedProducts != null && selectedProducts.isNotEmpty && mounted) {
      setState(() {
        for (final product in selectedProducts) {
          // Check if already added
          if (!_items.any((i) => i.product.id == product.id)) {
            _items.add(ShipmentItem(product: product, quantity: 1));
          }
        }
      });
    }
  }

  void _updateQuantity(int index, int quantity) {
    if (quantity <= 0) {
      _removeItem(index);
      return;
    }
    setState(() => _items[index].quantity = quantity);
  }

  void _removeItem(int index) {
    setState(() => _items.removeAt(index));
  }

  double get _totalAmount {
    return _items.fold(
      0.0,
      (sum, item) => sum + (item.product.price * item.quantity),
    );
  }

  Future<void> _createShipment() async {
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one product'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // For now, just show success and navigate to a review/preview
      // In a full implementation, this would save to Firestore 'shipments' collection
      await Future.delayed(const Duration(milliseconds: 500)); // Simulate save

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ShipmentReviewScreen(
              customerName: _customerController.text.trim(),
              items: _items
                  .map(
                    (i) =>
                        ShipmentItem(product: i.product, quantity: i.quantity),
                  )
                  .toList(),
              totalAmount: _totalAmount,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to create shipment: $e'),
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
        title: Text(_showCustomerStep ? 'New Shipment' : 'Add Products'),
        leading: !_showCustomerStep
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => setState(() => _showCustomerStep = true),
              )
            : null,
      ),
      body: _showCustomerStep ? _buildCustomerStep() : _buildProductStep(),
    );
  }

  Widget _buildCustomerStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Illustration
            Center(
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.softLavender,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  size: 60,
                  color: AppColors.primaryLavender,
                ),
              ),
            ),
            const SizedBox(height: 24),

            Text(
              'Who is this shipment for?',
              style: AppTextStyles.sectionTitle,
            ),
            const SizedBox(height: 8),
            Text(
              'Enter the customer name to continue',
              style: AppTextStyles.bodySecondary,
            ),
            const SizedBox(height: 32),

            // Customer name field
            TextFormField(
              controller: _customerController,
              decoration: const InputDecoration(
                labelText: 'Customer Name',
                hintText: 'e.g., Maria\'s Cafe',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a customer name';
                }
                return null;
              },
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _goToProductSelection(),
            ),
            const SizedBox(height: 32),

            // Continue button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _goToProductSelection,
                child: const Text('Continue'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductStep() {
    return Column(
      children: [
        // Customer name header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          color: AppColors.softLavender.withValues(alpha: 0.3),
          child: Row(
            children: [
              const Icon(
                Icons.person,
                size: 20,
                color: AppColors.primaryLavender,
              ),
              const SizedBox(width: 8),
              Text(
                _customerController.text.trim(),
                style: AppTextStyles.productName,
              ),
            ],
          ),
        ),

        // Product list or empty state
        Expanded(
          child: _items.isEmpty
              ? _buildEmptyProductsState()
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _items.length,
                  itemBuilder: (context, index) => _buildItemCard(index),
                ),
        ),

        // Total and create button
        if (_items.isNotEmpty) _buildTotalAndCreate(),
      ],
    );
  }

  Widget _buildEmptyProductsState() {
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
                Icons.shopping_cart_outlined,
                size: 50,
                color: AppColors.primaryLavender,
              ),
            ),
            const SizedBox(height: 24),
            Text('No products added yet', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 8),
            Text(
              'Tap "Add Products" to select ice cream\nfor this shipment',
              style: AppTextStyles.bodySecondary,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _addProducts,
              icon: const Icon(Icons.add),
              label: const Text('Add Products'),
              style: ElevatedButton.styleFrom(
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

  Widget _buildItemCard(int index) {
    final item = _items[index];
    final product = item.product;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Product emoji
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _getStockBackgroundColor(product),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      product.displayEmoji,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Product info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product.name, style: AppTextStyles.productName),
                      const SizedBox(height: 2),
                      Text(
                        '₱${product.price.toStringAsFixed(2)} each • ${product.quantity} in stock',
                        style: AppTextStyles.bodySecondary,
                      ),
                    ],
                  ),
                ),
                // Remove button
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppColors.danger,
                  ),
                  onPressed: () => _removeItem(index),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Quantity selector
            Row(
              children: [
                Text('Quantity: ', style: AppTextStyles.body),
                _buildQuantityButton(index, -1, Icons.remove),
                const SizedBox(width: 12),
                Container(
                  width: 60,
                  alignment: Alignment.center,
                  child: Text(
                    '${item.quantity}',
                    style: AppTextStyles.number.copyWith(fontSize: 18),
                  ),
                ),
                const SizedBox(width: 12),
                _buildQuantityButton(index, 1, Icons.add),
                const Spacer(),
                // Line total
                Text(
                  '₱${(product.price * item.quantity).toStringAsFixed(2)}',
                  style: AppTextStyles.number.copyWith(fontSize: 18),
                ),
              ],
            ),

            // Stock warning
            if (item.quantity > product.quantity) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 16,
                    color: AppColors.warning,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Only ${product.quantity} available in stock',
                    style: AppTextStyles.bodySecondary.copyWith(
                      color: AppColors.warning,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQuantityButton(int index, int delta, IconData icon) {
    final item = _items[index];
    final isAdding = delta > 0;
    final wouldExceedStock = isAdding && item.quantity + delta > item.product.quantity;
    final isEnabled = !wouldExceedStock;

    return InkWell(
      onTap: isEnabled
          ? () => _updateQuantity(index, item.quantity + delta)
          : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isEnabled ? AppColors.softLavender : AppColors.lightLavender,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: isEnabled ? AppColors.primaryLavender : AppColors.secondaryText,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildTotalAndCreate() {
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total', style: AppTextStyles.sectionTitle),
                Text(
                  '₱${_totalAmount.toStringAsFixed(2)}',
                  style: AppTextStyles.number.copyWith(
                    fontSize: 24,
                    color: AppColors.primaryLavender,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _createShipment,
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      )
                    : const Text('Review Shipment'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStockBackgroundColor(Product product) {
    if (product.quantity == 0) return AppColors.softPink;
    if (product.quantity <= 10) return AppColors.softYellow;
    return AppColors.softMint;
  }
}

/// Bottom sheet for picking products from inventory
class _ProductPickerSheet extends StatefulWidget {
  final ProductRepository repository;
  final List<Product> existingItems;

  const _ProductPickerSheet({
    required this.repository,
    required this.existingItems,
  });

  @override
  State<_ProductPickerSheet> createState() => _ProductPickerSheetState();
}

class _ProductPickerSheetState extends State<_ProductPickerSheet> {
  final Set<String> _selectedIds = {};
  List<Product> _availableProducts = [];

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.lightLavender,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Select Products', style: AppTextStyles.sectionTitle),
                    if (_selectedIds.isNotEmpty)
                      TextButton(
                        onPressed: () =>
                            Navigator.pop(context, _getSelectedProducts()),
                        child: Text('Add ${_selectedIds.length}'),
                      ),
                  ],
                ),
              ),

              const Divider(height: 1),

              // Product list
              Expanded(
                child: StreamBuilder<List<Product>>(
                  stream: widget.repository.watchProducts(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    }

                    final products = snapshot.data ?? [];
                    _availableProducts = products
                        .where(
                          (p) =>
                              p.quantity > 0 &&
                              !widget.existingItems.any((e) => e.id == p.id),
                        )
                        .toList();

                    if (_availableProducts.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.inventory_2_outlined,
                              size: 64,
                              color: AppColors.secondaryText,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'All products already added',
                              style: AppTextStyles.sectionTitle,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Go back to add more',
                              style: AppTextStyles.bodySecondary,
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: _availableProducts.length,
                      itemBuilder: (context, index) {
                        final product = _availableProducts[index];
                        final isSelected = _selectedIds.contains(product.id);

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          color: isSelected
                              ? AppColors.softLavender.withValues(alpha: 0.3)
                              : AppColors.white,
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                if (isSelected) {
                                  _selectedIds.remove(product.id);
                                } else {
                                  _selectedIds.add(product.id);
                                }
                              });
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: _getStockBackgroundColor(product),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Center(
                                      child: Text(
                                        product.displayEmoji,
                                        style: const TextStyle(fontSize: 24),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          product.name,
                                          style: AppTextStyles.productName,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '₱${product.price.toStringAsFixed(2)} • ${product.quantity} in stock',
                                          style: AppTextStyles.bodySecondary,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    isSelected
                                        ? Icons.check_circle
                                        : Icons.circle_outlined,
                                    color: isSelected
                                        ? AppColors.primaryLavender
                                        : AppColors.secondaryText,
                                    size: 24,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              // Bottom confirm button
              if (_selectedIds.isNotEmpty)
                Container(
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
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () =>
                            Navigator.pop(context, _getSelectedProducts()),
                        child: Text(
                          'Add ${_selectedIds.length} Product${_selectedIds.length > 1 ? 's' : ''}',
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  List<Product> _getSelectedProducts() {
    return _availableProducts
        .where((p) => _selectedIds.contains(p.id))
        .toList();
  }

  Color _getStockBackgroundColor(Product product) {
    if (product.quantity == 0) return AppColors.softPink;
    if (product.quantity <= 10) return AppColors.softYellow;
    return AppColors.softMint;
  }
}

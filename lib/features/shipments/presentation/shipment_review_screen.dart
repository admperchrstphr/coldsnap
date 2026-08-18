import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/product.dart';
import '../../../models/shipment.dart';
import '../../inventory/data/product_repository.dart';
import '../data/shipment_repository.dart';
import 'receipt_preview_screen.dart';

/// Shipment Review screen - review shipment details before finalizing
/// Shows customer, items, totals, and allows confirmation
class ShipmentReviewScreen extends StatefulWidget {
  final String customerName;
  final List<ShipmentItem> items;
  final double totalAmount;

  const ShipmentReviewScreen({
    super.key,
    required this.customerName,
    required this.items,
    required this.totalAmount,
  });

  @override
  State<ShipmentReviewScreen> createState() => _ShipmentReviewScreenState();
}

class _ShipmentReviewScreenState extends State<ShipmentReviewScreen> {
  final ProductRepository _repository = ProductRepository();
  final ShipmentRepository _shipmentRepository = ShipmentRepository();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Review Shipment')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Customer section
            _buildSectionTitle('Customer'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(
                      Icons.person_outline,
                      color: AppColors.primaryLavender,
                    ),
                    const SizedBox(width: 12),
                    Text(widget.customerName, style: AppTextStyles.productName),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Items section
            _buildSectionTitle('Products (${widget.items.length})'),
            ...widget.items.map((item) => _buildItemRow(item)),
            const SizedBox(height: 20),

            // Total section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildTotalRow('Subtotal', widget.totalAmount),
                    const Divider(height: 24),
                    _buildTotalRow('Total', widget.totalAmount, isTotal: true),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Confirm button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _confirmShipment,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      )
                    : const Text('Confirm & Create Shipment'),
              ),
            ),
            const SizedBox(height: 16),

            // Cancel/back option
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _isLoading ? null : () => Navigator.pop(context),
                child: const Text('Cancel'),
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

  Widget _buildItemRow(ShipmentItem item) {
    final product = item.product;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _getStockBackgroundColor(product),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  product.displayEmoji,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: AppTextStyles.productName.copyWith(fontSize: 14),
                  ),
                  Text(
                    '${item.quantity} × ₱${product.price.toStringAsFixed(2)}',
                    style: AppTextStyles.bodySecondary,
                  ),
                ],
              ),
            ),
            Text(
              '₱${(product.price * item.quantity).toStringAsFixed(2)}',
              style: AppTextStyles.number.copyWith(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalRow(String label, double amount, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal ? AppTextStyles.sectionTitle : AppTextStyles.body,
        ),
        Text(
          '₱${amount.toStringAsFixed(2)}',
          style: isTotal
              ? AppTextStyles.number.copyWith(
                  fontSize: 20,
                  color: AppColors.primaryLavender,
                )
              : AppTextStyles.number,
        ),
      ],
    );
  }

  Future<void> _confirmShipment() async {
    setState(() => _isLoading = true);

    try {
      // Decrement inventory quantities for each item
      for (final ShipmentItem item in widget.items) {
        await _repository.decrementQuantity(item.product.id, item.quantity);
      }

      // Save shipment record to Firestore
      final shipment = Shipment(
        id: '',
        customerName: widget.customerName,
        items: List.from(widget.items),
        totalAmount: widget.totalAmount,
        shipmentDate: DateTime.now(),
      );
      final savedShipment = await _shipmentRepository.addShipment(shipment);

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ReceiptPreviewScreen(
              customerName: widget.customerName,
              items: List.from(widget.items),
              totalAmount: widget.totalAmount,
              shipmentDate: savedShipment.shipmentDate,
              shipmentId: savedShipment.id,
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

  Color _getStockBackgroundColor(Product product) {
    if (product.quantity == 0) return AppColors.softPink;
    if (product.quantity <= 10) return AppColors.softYellow;
    return AppColors.softMint;
  }
}

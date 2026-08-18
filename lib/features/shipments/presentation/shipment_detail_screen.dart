import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/shipment.dart';
import '../data/shipment_repository.dart';
import '../data/receipt_pdf_service.dart';

/// Shipment Detail screen - view full details of a shipment
class ShipmentDetailScreen extends StatefulWidget {
  final Shipment shipment;

  const ShipmentDetailScreen({super.key, required this.shipment});

  @override
  State<ShipmentDetailScreen> createState() => _ShipmentDetailScreenState();
}

class _ShipmentDetailScreenState extends State<ShipmentDetailScreen> {
  final ReceiptPdfService _pdfService = ReceiptPdfService();
  final ShipmentRepository _repository = ShipmentRepository();
  bool _isGenerating = false;
  bool _isDeleting = false;

  @override
  Widget build(BuildContext context) {
    final shipment = widget.shipment;

    return Scaffold(
      appBar: AppBar(
        title: Text(shipment.customerName),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long),
            tooltip: 'View Receipt',
            onPressed: _isGenerating || _isDeleting ? null : _viewReceipt,
          ),
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Share Receipt',
            onPressed: _isGenerating || _isDeleting ? null : _shareReceipt,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete Shipment',
            onPressed: _isGenerating || _isDeleting ? null : _deleteShipment,
            color: AppColors.danger,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status badge and date
            Row(
              children: [
                _buildStatusBadge(shipment.status),
                const Spacer(),
                Text(
                  _formatDate(shipment.shipmentDate),
                  style: AppTextStyles.bodySecondary,
                ),
              ],
            ),
            const SizedBox(height: 24),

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
                    Text(
                      shipment.customerName,
                      style: AppTextStyles.productName,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Items section
            _buildSectionTitle('Products (${shipment.items.length})'),
            ...shipment.items.map((item) => _buildItemRow(item)),
            const SizedBox(height: 20),

            // Total section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildTotalRow('Subtotal', shipment.totalAmount),
                    const Divider(height: 24),
                    _buildTotalRow(
                      'Total',
                      shipment.totalAmount,
                      isTotal: true,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _viewReceipt() async {
    setState(() => _isGenerating = true);
    try {
      final bytes = await _pdfService.generateReceiptPdf(widget.shipment);
      await Printing.layoutPdf(onLayout: (_) => bytes);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to open receipt: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> _shareReceipt() async {
    setState(() => _isGenerating = true);
    try {
      await _pdfService.shareReceipt(widget.shipment);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to share receipt: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> _deleteShipment() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Shipment'),
        content: Text(
          'Are you sure you want to delete the shipment for "${widget.shipment.customerName}"?',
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
      setState(() => _isDeleting = true);
      try {
        await _repository.deleteShipment(widget.shipment.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Shipment for "${widget.shipment.customerName}" deleted',
              ),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context); // Go back to shipments list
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
      } finally {
        if (mounted) setState(() => _isDeleting = false);
      }
    }
  }

  Widget _buildStatusBadge(ShipmentStatus status) {
    String label;
    Color bgColor;
    Color textColor;

    switch (status) {
      case ShipmentStatus.pending:
        label = 'Pending';
        bgColor = AppColors.softYellow;
        textColor = const Color(0xFFC49A3C);
        break;
      case ShipmentStatus.completed:
        label = 'Completed';
        bgColor = AppColors.softMint;
        textColor = const Color(0xFF5A9E6D);
        break;
      case ShipmentStatus.cancelled:
        label = 'Cancelled';
        bgColor = AppColors.softPink;
        textColor = const Color(0xFFC45E5E);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textColor,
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
                color: AppColors.softLavender,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  item.product.displayEmoji,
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
                    item.product.name,
                    style: AppTextStyles.productName.copyWith(fontSize: 14),
                  ),
                  Text(
                    '${item.quantity} × ₱${item.product.price.toStringAsFixed(2)}',
                    style: AppTextStyles.bodySecondary,
                  ),
                ],
              ),
            ),
            Text(
              '₱${item.lineTotal.toStringAsFixed(2)}',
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} at ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/shipment.dart';
import '../../shipments/data/receipt_pdf_service.dart';

/// Receipt Detail screen - view full receipt for a completed shipment
/// Provides actions to view, share, download, and print the receipt PDF
class ReceiptDetailScreen extends StatefulWidget {
  final Shipment shipment;

  const ReceiptDetailScreen({super.key, required this.shipment});

  @override
  State<ReceiptDetailScreen> createState() => _ReceiptDetailScreenState();
}

class _ReceiptDetailScreenState extends State<ReceiptDetailScreen> {
  final ReceiptPdfService _pdfService = ReceiptPdfService();
  bool _isGenerating = false;

  String _generateReceiptNumber(Shipment shipment) {
    final date = shipment.shipmentDate;
    final suffix = shipment.id.isNotEmpty
        ? shipment.id.substring(0, shipment.id.length.clamp(0, 6))
        : date.millisecondsSinceEpoch.toString().substring(8);
    return 'CS-${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}-$suffix';
  }

  @override
  Widget build(BuildContext context) {
    final shipment = widget.shipment;
    final receiptNumber = _generateReceiptNumber(shipment);

    return Scaffold(
      appBar: AppBar(
        title: Text('Receipt $receiptNumber'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Share Receipt',
            onPressed: _isGenerating ? null : _shareReceipt,
          ),
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Download Receipt',
            onPressed: _isGenerating ? null : _downloadReceipt,
          ),
          IconButton(
            icon: const Icon(Icons.print),
            tooltip: 'Print Receipt',
            onPressed: _isGenerating ? null : _printReceipt,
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
            const SizedBox(height: 24),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isGenerating ? null : _shareReceipt,
                    icon: const Icon(Icons.share),
                    label: const Text('Share'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isGenerating ? null : _downloadReceipt,
                    icon: _isGenerating
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.white,
                            ),
                          )
                        : const Icon(Icons.download),
                    label: _isGenerating
                        ? const Text('Generating...')
                        : const Text('Download'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isGenerating ? null : _printReceipt,
                    icon: const Icon(Icons.print),
                    label: const Text('Print'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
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

  Future<void> _downloadReceipt() async {
    setState(() => _isGenerating = true);
    try {
      final bytes = await _pdfService.generateReceiptPdf(widget.shipment);
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'coldsnap-receipt-${widget.shipment.id}.pdf',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to download receipt: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> _printReceipt() async {
    setState(() => _isGenerating = true);
    try {
      final bytes = await _pdfService.generateReceiptPdf(widget.shipment);
      await Printing.layoutPdf(
        onLayout: (_) => bytes,
        name: 'coldsnap-receipt-${widget.shipment.id}',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to print receipt: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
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

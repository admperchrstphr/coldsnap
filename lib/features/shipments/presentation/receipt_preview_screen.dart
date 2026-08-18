import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../models/product.dart';
import '../../../models/shipment.dart';
import '../data/receipt_pdf_service.dart';

/// Receipt Preview screen - shows the shipment receipt before sharing/downloading
class ReceiptPreviewScreen extends StatefulWidget {
  final String customerName;
  final List<ShipmentItem> items;
  final double totalAmount;
  final DateTime shipmentDate;
  final String? shipmentId;

  const ReceiptPreviewScreen({
    super.key,
    required this.customerName,
    required this.items,
    required this.totalAmount,
    required this.shipmentDate,
    this.shipmentId,
  });

  @override
  State<ReceiptPreviewScreen> createState() => _ReceiptPreviewScreenState();
}

class _ReceiptPreviewScreenState extends State<ReceiptPreviewScreen> {
  final ReceiptPdfService _pdfService = ReceiptPdfService();
  bool _isGenerating = false;

  /// Builds a Shipment object from the widget parameters for PDF generation
  Shipment get _shipment => Shipment(
    id: widget.shipmentId ?? '',
    customerName: widget.customerName,
    items: widget.items,
    totalAmount: widget.totalAmount,
    shipmentDate: widget.shipmentDate,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Receipt Preview'),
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
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Receipt card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Center(
                      child: Column(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: AppColors.softLavender,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.icecream_rounded,
                              size: 32,
                              color: AppColors.primaryLavender,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'ColdSnap',
                            style: AppTextStyles.pageTitle.copyWith(
                              fontSize: 24,
                            ),
                          ),
                          Text(
                            'Ice Cream Supplier',
                            style: AppTextStyles.bodySecondary,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 16),

                    // Receipt info
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Receipt', style: AppTextStyles.sectionTitle),
                            Text(
                              '#${_generateReceiptNumber()}',
                              style: AppTextStyles.bodySecondary,
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              DateFormat(
                                'MMM d, yyyy',
                              ).format(widget.shipmentDate),
                              style: AppTextStyles.body,
                            ),
                            Text(
                              DateFormat('h:mm a').format(widget.shipmentDate),
                              style: AppTextStyles.bodySecondary,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Customer
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.softLavender.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Bill To:', style: AppTextStyles.caption),
                          const SizedBox(height: 4),
                          Text(
                            widget.customerName,
                            style: AppTextStyles.productName,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Items table
                    ...widget.items.map((item) => _buildItemRow(item)),
                    const SizedBox(height: 16),

                    // Divider before totals
                    const Divider(),
                    const SizedBox(height: 16),

                    // Totals
                    _buildTotalRow('Subtotal', widget.totalAmount),
                    const SizedBox(height: 8),
                    _buildTotalRow('Tax (0%)', 0.0),
                    const SizedBox(height: 8),
                    const Divider(),
                    const SizedBox(height: 8),
                    _buildTotalRow('Total', widget.totalAmount, isTotal: true),
                    const SizedBox(height: 24),

                    // Footer
                    Center(
                      child: Column(
                        children: [
                          Text(
                            'Thank you for your business!',
                            style: AppTextStyles.friendlyAccent,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'ColdSnap Ice Cream Supply',
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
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
                    onPressed: _isGenerating
                        ? null
                        : () {
                            Navigator.popUntil(
                              context,
                              (route) => route.isFirst,
                            );
                          },
                    icon: const Icon(Icons.home),
                    label: const Text('Done'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isGenerating ? null : _shareReceipt,
                    icon: _isGenerating
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.white,
                            ),
                          )
                        : const Icon(Icons.share),
                    label: _isGenerating
                        ? const Text('Generating...')
                        : const Text('Share'),
                    style: ElevatedButton.styleFrom(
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
      await _pdfService.shareReceipt(_shipment);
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
      final bytes = await _pdfService.generateReceiptPdf(_shipment);
      // printing package handles saving to downloads on mobile
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'coldsnap-receipt-${widget.shipmentId ?? "preview"}.pdf',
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

  Widget _buildItemRow(ShipmentItem item) {
    final product = item.product;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product emoji
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _getStockBackgroundColor(product),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                product.displayEmoji,
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Product details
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
                  style: AppTextStyles.bodySecondary.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          // Line total
          Text(
            '₱${(product.price * item.quantity).toStringAsFixed(2)}',
            style: AppTextStyles.number.copyWith(fontSize: 14),
          ),
        ],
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
                  fontSize: 18,
                  color: AppColors.primaryLavender,
                )
              : AppTextStyles.number,
        ),
      ],
    );
  }

  String _generateReceiptNumber() {
    final date = widget.shipmentDate;
    final suffix =
        widget.shipmentId ??
        date.millisecondsSinceEpoch.toString().substring(8);
    return 'CS-${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}-$suffix';
  }

  Color _getStockBackgroundColor(Product product) {
    if (product.quantity == 0) return AppColors.softPink;
    if (product.quantity <= 10) return AppColors.softYellow;
    return AppColors.softMint;
  }
}

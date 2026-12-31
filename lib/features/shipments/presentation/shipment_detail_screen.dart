import 'package:flutter/material.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/status_tone.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_message.dart';
import '../../../core/widgets/bottom_action_bar.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../models/shipment.dart';
import '../../receipts/presentation/receipt_detail_screen.dart';
import '../data/shipment_repository.dart';
import 'shipment_summary.dart';

/// A past shipment: what was sent, to whom, and a way to its receipt.
class ShipmentDetailScreen extends StatefulWidget {
  final Shipment shipment;

  const ShipmentDetailScreen({super.key, required this.shipment});

  @override
  State<ShipmentDetailScreen> createState() => _ShipmentDetailScreenState();
}

class _ShipmentDetailScreenState extends State<ShipmentDetailScreen> {
  final ShipmentRepository _repository = ShipmentRepository();
  bool _isDeleting = false;

  void _openReceipt() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ReceiptDetailScreen(shipment: widget.shipment),
      ),
    );
  }

  Future<void> _delete() async {
    final confirmed = await confirmDestructive(
      context,
      title: 'Delete this shipment?',
      message:
          'The shipment and its receipt will be removed. '
          'Stock will not be added back to inventory.',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;
    setState(() => _isDeleting = true);
    try {
      await _repository.deleteShipment(widget.shipment.id);
      if (!mounted) return;
      showAppMessage(context, 'Shipment deleted', tone: StatusTone.success);
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isDeleting = false);
      showAppMessage(
        context,
        'Could not delete the shipment. Please try again.',
        tone: StatusTone.danger,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final shipment = widget.shipment;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shipment'),
        actions: [
          IconButton(
            tooltip: 'Delete shipment',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: _isDeleting ? null : _delete,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                StatusBadge.shipment(shipment.status),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    formatDate(shipment.shipmentDate),
                    textAlign: TextAlign.end,
                    style: AppTextStyles.body.muted(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ShipmentSummary(
              customerName: shipment.customerName,
              items: shipment.items,
              totalAmount: shipment.totalAmount,
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        child: PrimaryButton(
          label: 'View Receipt',
          icon: Icons.receipt_long_rounded,
          onPressed: _isDeleting ? null : _openReceipt,
        ),
      ),
    );
  }
}

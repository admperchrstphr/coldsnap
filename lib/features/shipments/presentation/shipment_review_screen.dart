import 'package:flutter/material.dart';
import '../../../core/theme/status_tone.dart';
import '../../../core/widgets/app_message.dart';
import '../../../core/widgets/bottom_action_bar.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../models/shipment.dart';
import '../data/shipment_repository.dart';
import 'receipt_preview_screen.dart';
import 'shipment_summary.dart';

/// Last check before a shipment is saved and its stock is deducted.
class ShipmentReviewScreen extends StatefulWidget {
  final String customerName;
  final List<ShipmentItem> items;
  final double totalAmount;

  /// Only passed in by tests.
  final ShipmentRepository? repository;

  const ShipmentReviewScreen({
    super.key,
    required this.customerName,
    required this.items,
    required this.totalAmount,
    this.repository,
  });

  @override
  State<ShipmentReviewScreen> createState() => _ShipmentReviewScreenState();
}

class _ShipmentReviewScreenState extends State<ShipmentReviewScreen> {
  late final ShipmentRepository _repository =
      widget.repository ?? ShipmentRepository();
  bool _isSaving = false;

  Future<void> _createShipment() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final saved = await _repository.createShipment(
        Shipment(
          id: '',
          customerName: widget.customerName,
          items: widget.items,
          totalAmount: widget.totalAmount,
          shipmentDate: DateTime.now(),
        ),
      );
      if (!mounted) return;
      // Clear the form screens so Back cannot create the same shipment twice.
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute<void>(
          builder: (_) => ReceiptPreviewScreen(shipment: saved),
        ),
        (route) => route.isFirst,
      );
    } on InsufficientStockException catch (e) {
      _showError(
        e.available == 0
            ? '${e.productName} is out of stock. Go back and remove it.'
            : 'Only ${e.available} of ${e.productName} left. '
                  'Go back and lower the quantity.',
      );
    } catch (_) {
      _showError('Could not create the shipment. Please try again.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    showAppMessage(context, message, tone: StatusTone.danger);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSaving,
      child: Scaffold(
        appBar: AppBar(title: const Text('Review shipment')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: ShipmentSummary(
            customerName: widget.customerName,
            items: widget.items,
            totalAmount: widget.totalAmount,
          ),
        ),
        bottomNavigationBar: BottomActionBar(
          child: PrimaryButton(
            label: 'Create Shipment',
            isLoading: _isSaving,
            onPressed: _createShipment,
          ),
        ),
      ),
    );
  }
}

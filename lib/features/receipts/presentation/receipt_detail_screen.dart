import 'package:flutter/material.dart';
import '../../../models/shipment.dart';
import 'receipt_view.dart';

/// The receipt of a past shipment, opened from Receipts or a shipment.
class ReceiptDetailScreen extends StatelessWidget {
  final Shipment shipment;

  const ReceiptDetailScreen({super.key, required this.shipment});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Receipt')),
      body: ReceiptView(shipment: shipment),
    );
  }
}

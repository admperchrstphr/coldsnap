import 'package:flutter/material.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/clay_icon.dart';
import '../../shipments/presentation/shipment_list_tab.dart';
import '../data/receipt_repository.dart';
import 'receipt_detail_screen.dart';

/// Receipts tab on the Shipments screen: one receipt per completed shipment.
class ReceiptsScreen extends StatefulWidget {
  const ReceiptsScreen({super.key});

  @override
  State<ReceiptsScreen> createState() => _ReceiptsScreenState();
}

class _ReceiptsScreenState extends State<ReceiptsScreen> {
  final ReceiptRepository _repository = ReceiptRepository();

  @override
  Widget build(BuildContext context) {
    return ShipmentListTab(
      watch: _repository.watchReceipts,
      delete: _repository.deleteReceipt,
      noun: 'receipt',
      icon: ClayIcons.receipt,
      emptyMessage: 'Create a shipment to get your first receipt.',
      deleteMessage:
          'The shipments stay in your list, marked as cancelled. '
          'Stock is not added back.',
      subtitleOf: (shipment) =>
          formatReceiptNumber(shipment.id, shipment.shipmentDate),
      detailBuilder: (shipment) => ReceiptDetailScreen(shipment: shipment),
    );
  }
}

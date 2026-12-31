import 'package:flutter/material.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/clay_icon.dart';
import '../../../models/shipment.dart';
import '../../receipts/presentation/receipt_view.dart';

/// Shown right after a shipment is saved: confirms it worked and offers the
/// receipt. Closing it returns to the main app.
class ReceiptPreviewScreen extends StatelessWidget {
  final Shipment shipment;

  const ReceiptPreviewScreen({super.key, required this.shipment});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Done'),
            ),
          ),
        ],
      ),
      body: ReceiptView(
        shipment: shipment,
        header: Column(
          children: [
            const ClayIcon(ClayIcons.success, size: 72),
            const SizedBox(height: 12),
            const Text('Shipment created', style: AppTextStyles.pageTitle),
            const SizedBox(height: 4),
            Text(
              'Your inventory is up to date.',
              style: AppTextStyles.body.muted(context),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

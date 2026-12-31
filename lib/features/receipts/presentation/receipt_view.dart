import 'package:flutter/material.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/status_tone.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_message.dart';
import '../../../core/widgets/bottom_action_bar.dart';
import '../../../core/widgets/coldsnap_logo.dart';
import '../../../core/widgets/soft_card.dart';
import '../../../models/shipment.dart';
import '../../settings/data/settings_repository.dart';
import '../../shipments/data/receipt_pdf_service.dart';
import '../../shipments/presentation/shipment_summary.dart';

/// The receipt on screen, with buttons to share it or to print or save it.
///
/// The PDF is built by [ReceiptPdfService] from the same shipment, and both
/// show the business details entered in Settings.
class ReceiptView extends StatefulWidget {
  final Shipment shipment;

  /// Optional content above the receipt, such as a success message.
  final Widget? header;

  const ReceiptView({super.key, required this.shipment, this.header});

  @override
  State<ReceiptView> createState() => _ReceiptViewState();
}

class _ReceiptViewState extends State<ReceiptView> {
  final ReceiptPdfService _pdfService = ReceiptPdfService();
  AppSettings? _settings;
  bool _isPreparing = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await SettingsRepository().loadSettings();
    if (mounted) setState(() => _settings = settings);
  }

  Future<void> _run(Future<void> Function(Shipment) action) async {
    setState(() => _isPreparing = true);
    try {
      await action(widget.shipment);
    } catch (_) {
      if (mounted) {
        showAppMessage(
          context,
          'Could not prepare the receipt. Please try again.',
          tone: StatusTone.danger,
        );
      }
    } finally {
      if (mounted) setState(() => _isPreparing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ?widget.header,
                _ReceiptCard(shipment: widget.shipment, settings: _settings),
              ],
            ),
          ),
        ),
        BottomActionBar(
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _isPreparing
                      ? null
                      : () => _run(_pdfService.printReceipt),
                  child: const Text(
                    'Print or save',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isPreparing
                      ? null
                      : () => _run(_pdfService.shareReceipt),
                  icon: const Icon(Icons.ios_share_rounded, size: 20),
                  label: const Text('Share'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReceiptCard extends StatelessWidget {
  final Shipment shipment;
  final AppSettings? settings;

  const _ReceiptCard({required this.shipment, required this.settings});

  @override
  Widget build(BuildContext context) {
    final muted = AppTextStyles.body.muted(context);
    final businessName = settings?.businessName.trim() ?? '';
    final contactLines = [
      settings?.businessAddress.trim() ?? '',
      settings?.businessPhone.trim() ?? '',
      settings?.businessEmail.trim() ?? '',
    ].where((line) => line.isNotEmpty);

    return SoftCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ColdSnapLogo(size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      businessName.isEmpty ? 'ColdSnap' : businessName,
                      style: AppTextStyles.sectionTitle,
                    ),
                    for (final line in contactLines) Text(line, style: muted),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 32),
          _LabelledLine(
            'Receipt',
            formatReceiptNumber(shipment.id, shipment.shipmentDate),
          ),
          _LabelledLine('Date', formatDate(shipment.shipmentDate)),
          _LabelledLine('Customer', shipment.customerName),
          const Divider(height: 32),
          for (final item in shipment.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.product.name,
                          style: AppTextStyles.productName,
                        ),
                        Text(
                          '${item.quantity} × ${formatPeso(item.product.price)}',
                          style: muted,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    formatPeso(item.lineTotal),
                    style: AppTextStyles.productName,
                  ),
                ],
              ),
            ),
          const Divider(height: 24),
          TotalRow(shipment.totalAmount),
        ],
      ),
    );
  }
}

class _LabelledLine extends StatelessWidget {
  final String label;
  final String value;

  const _LabelledLine(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.body.muted(context)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

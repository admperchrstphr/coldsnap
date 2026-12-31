import 'package:flutter/material.dart';
import '../../../core/theme/app_text_styles.dart';

/// Simple reading page: a title and a few short sections.
/// The Help and Privacy text lives here.
class InfoScreen extends StatelessWidget {
  final String title;
  final List<({String heading, String body})> sections;

  const InfoScreen({super.key, required this.title, required this.sections});

  const InfoScreen.help({super.key})
    : title = 'Help',
      sections = const [
        (
          heading: 'Scan a receipt',
          body:
              'Lay the receipt flat in good light and keep all four corners in '
              'the photo. Check every name, quantity, and price before you '
              'save. Nothing changes in your inventory until you confirm.',
        ),
        (
          heading: 'Scan without internet',
          body:
              'ColdSnap reads the receipt on your phone instead. This is less '
              'accurate, so check the results closely.',
        ),
        (
          heading: 'Change stock by hand',
          body:
              'Open a product in Inventory and use the plus and minus buttons.',
        ),
        (
          heading: 'Delete several items',
          body:
              'Hold a product, shipment, or receipt, then tap the others you '
              'want to delete.',
        ),
        (
          heading: 'Put your business on receipts',
          body: 'Fill in Business profile in Settings.',
        ),
      ];

  const InfoScreen.privacy({super.key})
    : title = 'Privacy',
      sections = const [
        (
          heading: 'Your account and records',
          body:
              'Your email, products, and shipments are stored in Google '
              'Firebase. Only your account can open them in ColdSnap.',
        ),
        (
          heading: 'Your business profile',
          body:
              'Your business name, email, phone, and address stay on this '
              'phone and are printed on your receipts.',
        ),
        (
          heading: 'Receipt photos',
          body:
              'With internet, the photo is sent to Google Gemini to read the '
              'text. Google may keep it and use it to improve its services, so '
              'do not scan receipts with sensitive personal details. Without '
              'internet, the photo is read on your phone. ColdSnap does not '
              'store receipt photos in your account.',
        ),
        (
          heading: 'Taking your data out',
          body: 'Export inventory in Settings saves your products as a file.',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            for (final section in sections) ...[
              Text(section.heading, style: AppTextStyles.sectionTitle),
              const SizedBox(height: 6),
              Text(section.body, style: AppTextStyles.body),
              const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }
}

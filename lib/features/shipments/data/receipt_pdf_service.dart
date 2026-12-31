import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../core/utils/formatters.dart';
import '../../../models/shipment.dart';
import '../../settings/data/settings_repository.dart';

/// Builds the PDF receipt for a shipment, and shares or prints it.
///
/// Business details come from Settings. Change the layout in
/// [generateReceiptPdf]; change the colors just below.
class ReceiptPdfService {
  static const PdfColor _accent = PdfColor.fromInt(0xFF6F4E8C);
  static const PdfColor _muted = PdfColor.fromInt(0xFF6F6875);
  static const PdfColor _line = PdfColor.fromInt(0xFFDDD3EA);
  static const PdfColor _tint = PdfColor.fromInt(0xFFF8F6FC);

  final SettingsRepository _settingsRepository;

  ReceiptPdfService({SettingsRepository? settingsRepository})
    : _settingsRepository = settingsRepository ?? SettingsRepository();

  /// Opens the system share sheet with the receipt attached.
  Future<void> shareReceipt(Shipment shipment) async {
    await Printing.sharePdf(
      bytes: await generateReceiptPdf(shipment),
      filename: _fileName(shipment),
    );
  }

  /// Opens the system print screen, which can also save the receipt as a PDF.
  Future<void> printReceipt(Shipment shipment) async {
    final bytes = await generateReceiptPdf(shipment);
    await Printing.layoutPdf(
      name: _fileName(shipment),
      onLayout: (_) async => bytes,
    );
  }

  String _fileName(Shipment shipment) =>
      '${formatReceiptNumber(shipment.id, shipment.shipmentDate)}.pdf';

  /// Returns the receipt as PDF bytes. Long receipts continue on more pages.
  Future<Uint8List> generateReceiptPdf(Shipment shipment) async {
    final settings = await _settingsRepository.loadSettings();
    final logo = await rootBundle.loadString(
      'assets/brand/coldsnap_mark_lavender.svg',
    );
    // The PDF format's built-in fonts have no peso sign, so embed Nunito.
    final theme = pw.ThemeData.withFont(
      base: pw.Font.ttf(
        await rootBundle.load('assets/fonts/Nunito-Regular.ttf'),
      ),
      bold: pw.Font.ttf(await rootBundle.load('assets/fonts/Nunito-Bold.ttf')),
    );
    final number = formatReceiptNumber(shipment.id, shipment.shipmentDate);

    final pdf = pw.Document(title: 'Receipt $number');
    pdf.addPage(
      pw.MultiPage(
        theme: theme,
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(48),
        footer: (context) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('Thank you for your business!', style: _mutedText),
            pw.Text(
              'Page ${context.pageNumber} of ${context.pagesCount}',
              style: _mutedText,
            ),
          ],
        ),
        build: (_) => [
          _buildBusinessHeader(settings, logo),
          pw.SizedBox(height: 28),
          _buildReceiptInfo(shipment, number),
          pw.SizedBox(height: 24),
          _buildItemsTable(shipment),
          pw.SizedBox(height: 16),
          _buildTotal(shipment.totalAmount),
          pw.SizedBox(height: 24),
        ],
      ),
    );
    return pdf.save();
  }

  static const pw.TextStyle _mutedText = pw.TextStyle(
    fontSize: 10,
    color: _muted,
  );

  pw.Widget _buildBusinessHeader(AppSettings settings, String logo) {
    final name = settings.businessName.trim();
    final contactLines = [
      settings.businessAddress.trim(),
      settings.businessPhone.trim(),
      settings.businessEmail.trim(),
    ].where((line) => line.isNotEmpty);

    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SvgImage(svg: logo, width: 48, height: 48),
        pw.SizedBox(width: 12),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                name.isEmpty ? 'ColdSnap' : name,
                style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                  color: _accent,
                ),
              ),
              for (final line in contactLines) pw.Text(line, style: _mutedText),
            ],
          ),
        ),
      ],
    );
  }

  pw.Widget _buildReceiptInfo(Shipment shipment, String number) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: _tint,
        borderRadius: pw.BorderRadius.circular(12),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: _buildLabelled('Billed to', shipment.customerName),
          ),
          pw.SizedBox(width: 16),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              _buildLabelled('Receipt', number, alignEnd: true),
              pw.SizedBox(height: 8),
              _buildLabelled(
                'Date',
                formatDate(shipment.shipmentDate),
                alignEnd: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  pw.Widget _buildLabelled(
    String label,
    String value, {
    bool alignEnd = false,
  }) {
    return pw.Column(
      crossAxisAlignment: alignEnd
          ? pw.CrossAxisAlignment.end
          : pw.CrossAxisAlignment.start,
      children: [
        pw.Text(label, style: _mutedText),
        pw.Text(
          value,
          style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
        ),
      ],
    );
  }

  pw.Widget _buildItemsTable(Shipment shipment) {
    return pw.TableHelper.fromTextArray(
      headers: ['Product', 'Qty', 'Price', 'Amount'],
      data: [
        for (final item in shipment.items)
          [
            item.product.name,
            '${item.quantity}',
            formatPeso(item.product.price),
            formatPeso(item.lineTotal),
          ],
      ],
      border: const pw.TableBorder(
        horizontalInside: pw.BorderSide(color: _line, width: 0.5),
        bottom: pw.BorderSide(color: _line),
      ),
      headerStyle: pw.TextStyle(
        fontSize: 11,
        fontWeight: pw.FontWeight.bold,
        color: _accent,
      ),
      cellStyle: const pw.TextStyle(fontSize: 11),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      columnWidths: const {
        0: pw.FlexColumnWidth(4),
        1: pw.FlexColumnWidth(),
        2: pw.FlexColumnWidth(2),
        3: pw.FlexColumnWidth(2),
      },
      cellAlignments: const {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.centerRight,
        2: pw.Alignment.centerRight,
        3: pw.Alignment.centerRight,
      },
    );
  }

  pw.Widget _buildTotal(double amount) {
    final style = pw.TextStyle(
      fontSize: 18,
      fontWeight: pw.FontWeight.bold,
      color: _accent,
    );
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Text('Total', style: style),
        pw.SizedBox(width: 24),
        pw.Text(formatPeso(amount), style: style),
      ],
    );
  }
}

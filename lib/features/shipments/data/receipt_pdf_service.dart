import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../models/shipment.dart';

/// Service to generate professional PDF receipts for ColdSnap shipments.
///
/// This keeps PDF generation logic out of the UI and centralizes the
/// receipt layout in one reusable place.
class ReceiptPdfService {
  /// Builds a PDF document for the given shipment.
  ///
  /// Returns raw PDF bytes ready to be saved, shared, or printed.
  Future<Uint8List> generateReceiptPdf(Shipment shipment) async {
    final pdf = pw.Document();

    // Use built-in Helvetica fonts (standard PDF fonts, no extra dependency)
    final font = pw.Font.helvetica();
    final fontBold = pw.Font.helveticaBold();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(32),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header: ColdSnap branding
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'ColdSnap',
                          style: pw.TextStyle(
                            font: fontBold,
                            fontSize: 24,
                            color: PdfColors.purple800,
                          ),
                        ),
                        pw.Text(
                          'Ice Cream Supplier',
                          style: pw.TextStyle(
                            font: font,
                            fontSize: 12,
                            color: PdfColors.grey700,
                          ),
                        ),
                      ],
                    ),
                    pw.Container(
                      width: 48,
                      height: 48,
                      decoration: pw.BoxDecoration(
                        color: PdfColors.purple100,
                        borderRadius: pw.BorderRadius.circular(12),
                      ),
                      child: pw.Center(
                        child: pw.Text(
                          '❄',
                          style: pw.TextStyle(
                            fontSize: 24,
                            color: PdfColors.purple800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                pw.SizedBox(height: 24),

                // Receipt info + date
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'Receipt',
                          style: pw.TextStyle(font: fontBold, fontSize: 16),
                        ),
                        pw.Text(
                          '#${_generateReceiptNumber(shipment)}',
                          style: pw.TextStyle(
                            font: font,
                            fontSize: 12,
                            color: PdfColors.grey700,
                          ),
                        ),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          DateFormat(
                            'MMM d, yyyy',
                          ).format(shipment.shipmentDate),
                          style: pw.TextStyle(font: font, fontSize: 12),
                        ),
                        pw.Text(
                          DateFormat('h:mm a').format(shipment.shipmentDate),
                          style: pw.TextStyle(
                            font: font,
                            fontSize: 12,
                            color: PdfColors.grey700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                pw.SizedBox(height: 24),

                // Customer
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.purple50,
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Bill To:',
                        style: pw.TextStyle(
                          font: font,
                          fontSize: 10,
                          color: PdfColors.grey700,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        shipment.customerName,
                        style: pw.TextStyle(font: fontBold, fontSize: 14),
                      ),
                    ],
                  ),
                ),

                pw.SizedBox(height: 24),

                // Items table header
                pw.Row(
                  children: [
                    pw.Expanded(
                      flex: 4,
                      child: pw.Text(
                        'Product',
                        style: pw.TextStyle(font: fontBold, fontSize: 12),
                      ),
                    ),
                    pw.Expanded(
                      flex: 1,
                      child: pw.Text(
                        'Qty',
                        style: pw.TextStyle(font: fontBold, fontSize: 12),
                        textAlign: pw.TextAlign.center,
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        'Price',
                        style: pw.TextStyle(font: fontBold, fontSize: 12),
                        textAlign: pw.TextAlign.right,
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text(
                        'Total',
                        style: pw.TextStyle(font: fontBold, fontSize: 12),
                        textAlign: pw.TextAlign.right,
                      ),
                    ),
                  ],
                ),

                pw.Divider(color: PdfColors.grey400),
                pw.SizedBox(height: 8),

                // Items
                ...shipment.items.map(
                  (item) => pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(vertical: 6),
                    child: pw.Row(
                      children: [
                        pw.Expanded(
                          flex: 4,
                          child: pw.Text(
                            item.product.name,
                            style: pw.TextStyle(font: font, fontSize: 12),
                          ),
                        ),
                        pw.Expanded(
                          flex: 1,
                          child: pw.Text(
                            '${item.quantity}',
                            style: pw.TextStyle(font: font, fontSize: 12),
                            textAlign: pw.TextAlign.center,
                          ),
                        ),
                        pw.Expanded(
                          flex: 2,
                          child: pw.Text(
                            '₱${item.product.price.toStringAsFixed(2)}',
                            style: pw.TextStyle(font: font, fontSize: 12),
                            textAlign: pw.TextAlign.right,
                          ),
                        ),
                        pw.Expanded(
                          flex: 2,
                          child: pw.Text(
                            '₱${(item.product.price * item.quantity).toStringAsFixed(2)}',
                            style: pw.TextStyle(font: font, fontSize: 12),
                            textAlign: pw.TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                pw.SizedBox(height: 16),
                pw.Divider(color: PdfColors.grey400),
                pw.SizedBox(height: 8),

                // Totals
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Subtotal',
                      style: pw.TextStyle(font: font, fontSize: 12),
                    ),
                    pw.Text(
                      '₱${shipment.totalAmount.toStringAsFixed(2)}',
                      style: pw.TextStyle(font: font, fontSize: 12),
                    ),
                  ],
                ),
                pw.SizedBox(height: 4),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Tax (0%)',
                      style: pw.TextStyle(font: font, fontSize: 12),
                    ),
                    pw.Text(
                      '₱0.00',
                      style: pw.TextStyle(font: font, fontSize: 12),
                    ),
                  ],
                ),
                pw.SizedBox(height: 8),
                pw.Divider(color: PdfColors.grey400),
                pw.SizedBox(height: 8),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Total',
                      style: pw.TextStyle(
                        font: fontBold,
                        fontSize: 16,
                        color: PdfColors.purple800,
                      ),
                    ),
                    pw.Text(
                      '₱${shipment.totalAmount.toStringAsFixed(2)}',
                      style: pw.TextStyle(
                        font: fontBold,
                        fontSize: 16,
                        color: PdfColors.purple800,
                      ),
                    ),
                  ],
                ),

                pw.Spacer(),

                // Footer
                pw.Center(
                  child: pw.Column(
                    children: [
                      pw.Text(
                        'Thank you for your business!',
                        style: pw.TextStyle(
                          font: fontBold,
                          fontSize: 12,
                          color: PdfColors.purple800,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'ColdSnap Ice Cream Supply',
                        style: pw.TextStyle(
                          font: font,
                          fontSize: 10,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    return pdf.save();
  }

  /// Generates a stable receipt number from shipment data.
  String _generateReceiptNumber(Shipment shipment) {
    final date = shipment.shipmentDate;
    final suffix = shipment.id.isNotEmpty
        ? shipment.id.substring(0, shipment.id.length.clamp(0, 6))
        : date.millisecondsSinceEpoch.toString().substring(8);
    return 'CS-${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}-$suffix';
  }

  /// Opens the system print/share sheet for the receipt PDF.
  Future<void> shareReceipt(Shipment shipment) async {
    final bytes = await generateReceiptPdf(shipment);
    await Printing.sharePdf(
      bytes: bytes,
      filename:
          'coldsnap-receipt-${shipment.id.isNotEmpty ? shipment.id : "preview"}.pdf',
    );
  }
}

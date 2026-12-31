import 'package:coldsnap/features/scan_receipt/domain/receipt_text_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const parser = ReceiptTextParser();

  group('parseLine', () {
    test('name x qty', () {
      final item = parser.parseLine('Chocolate Ice Cream x 10')!;
      expect(item.name, 'Chocolate Ice Cream');
      expect(item.quantity, 10);
      expect(item.unitPrice, isNull);
    });

    test('qty with unit word', () {
      final item = parser.parseLine('Vanilla - 5 boxes')!;
      expect(item.name, 'Vanilla');
      expect(item.quantity, 5);
    });

    test('qty label', () {
      final item = parser.parseLine('Strawberry qty: 8')!;
      expect(item.name, 'Strawberry');
      expect(item.quantity, 8);
    });

    test('qty @ unit price', () {
      final item = parser.parseLine(r'Mango Sorbet 3 @ $12.50')!;
      expect(item.name, 'Mango Sorbet');
      expect(item.quantity, 3);
      expect(item.unitPrice, 12.50);
    });

    test('qty, unit price, total columns', () {
      final item = parser.parseLine(
        'Cookies & Cream 1.5L  4  250.00  1,000.00',
      )!;
      expect(item.name, 'Cookies & Cream 1.5L');
      expect(item.quantity, 4);
      expect(item.unitPrice, 250.00);
      expect(item.confidence, greaterThanOrEqualTo(0.8));
    });

    test('leading quantity', () {
      final item = parser.parseLine('3 Ube Cheese Tub 180.00')!;
      expect(item.name, 'Ube Cheese Tub');
      expect(item.quantity, 3);
      expect(item.unitPrice, 180.00);
    });

    test('leading SKU code is ignored', () {
      final item = parser.parseLine('100234 Rocky Road 2 95.00')!;
      expect(item.name, 'Rocky Road');
      expect(item.quantity, 2);
      expect(item.unitPrice, 95.00);
    });

    test('peso symbol price', () {
      final item = parser.parseLine('Buko Pandan 6 ₱75.00')!;
      expect(item.quantity, 6);
      expect(item.unitPrice, 75.00);
    });

    test('unit and total without qty derives qty', () {
      final item = parser.parseLine('Cheese Cone 12.50 50.00')!;
      expect(item.quantity, 4);
      expect(item.unitPrice, 12.50);
    });

    test('price only assumes one with low confidence', () {
      final item = parser.parseLine('Cheese Cone 45.00')!;
      expect(item.quantity, 1);
      expect(item.unitPrice, 45.00);
      expect(item.confidence, lessThan(0.5));
    });

    test('skips totals, headers and store info', () {
      for (final line in [
        'TOTAL 1,250.00',
        'Subtotal 900.00',
        'VAT 12% 108.00',
        'Description Qty Price Amount',
        'Tel: 0917 123 4567',
        'Thank you for your purchase!',
        '12/05/2026 10:31',
        '450.00',
      ]) {
        expect(parser.parseLine(line), isNull, reason: line);
      }
    });
  });

  group('buildRows', () {
    test('joins separate name and number columns on the same row', () {
      final rows = parser.buildRows(const [
        OcrTextLine(
          text: 'Vanilla Tub',
          left: 10,
          top: 100,
          right: 120,
          bottom: 120,
        ),
        OcrTextLine(
          text: 'Chocolate Tub',
          left: 10,
          top: 130,
          right: 130,
          bottom: 150,
        ),
        OcrTextLine(text: '5', left: 200, top: 102, right: 210, bottom: 121),
        OcrTextLine(
          text: '150.00',
          left: 250,
          top: 101,
          right: 300,
          bottom: 119,
        ),
        OcrTextLine(text: '2', left: 200, top: 131, right: 210, bottom: 151),
        OcrTextLine(
          text: '160.00',
          left: 250,
          top: 132,
          right: 300,
          bottom: 150,
        ),
      ]);
      expect(rows, ['Vanilla Tub  5  150.00', 'Chocolate Tub  2  160.00']);

      final items = parser.parseLines(rows);
      expect(items.length, 2);
      expect(items[0].quantity, 5);
      expect(items[1].unitPrice, 160.00);
    });
  });
}

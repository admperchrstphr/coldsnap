import 'dart:math' as math;

/// One line of text found by an OCR engine, with its position on the photo.
///
/// Positions let us rebuild table rows: on many receipts the product name
/// column and the quantity/price columns are read as separate text blocks.
class OcrTextLine {
  final String text;
  final double left;
  final double top;
  final double right;
  final double bottom;

  const OcrTextLine({
    required this.text,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  double get height => bottom - top;
  double get centerY => (top + bottom) / 2;
}

/// A product line the parser believes it found on a receipt.
class ParsedReceiptItem {
  final String name;
  final int quantity;
  final double? unitPrice;

  /// 0.0 – 1.0. Lower values are highlighted for the user to double-check.
  final double confidence;
  final String sourceLine;

  const ParsedReceiptItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.confidence,
    required this.sourceLine,
  });

  @override
  String toString() =>
      'ParsedReceiptItem($name, qty: $quantity, price: $unitPrice, '
      'conf: $confidence)';
}

/// Turns raw OCR text into product lines (name, quantity, unit price).
///
/// Used by the on-device backup OCR. It is rule-based, so the results are
/// always shown on the review screen before anything touches inventory.
///
/// To support a new receipt format, add a test in
/// `test/receipt_text_parser_test.dart` first, then adjust the rules here.
class ReceiptTextParser {
  const ReceiptTextParser();

  // Lines containing these whole words are totals or store info. Column
  // headers ("Description  Qty  Price") need no rule: they have no numbers.
  static final RegExp _noisePattern = RegExp(
    r'\b(sub\s*total|total|grand|tax|vat|discount|change|cash|credit|debit|'
    r'card|balance|amount\s+due|payment|paid|tendered|receipt|invoice|'
    r'official|cashier|date|time|tel|phone|mobile|address|email|website|'
    r'thank|thanks|welcome|visit|tin|signature|received\s+by|'
    r'delivered\s+by)\b',
    caseSensitive: false,
  );

  // A number such as 12, 12.50, 1,250.00 or ₱45 (currency symbols allowed).
  static const String _numberBody =
      r'\d{1,3}(?:,\d{3})+(?:\.\d+)?|\d+(?:\.\d+)?';
  static final RegExp _numberToken = RegExp(
    '^(?:[₱\$€£¥]|php|p)?($_numberBody)\$',
    caseSensitive: false,
  );

  static final RegExp _qtyWithX = RegExp(
    r'(?:^|\s)(?:[xX×]\s*(\d{1,4})|(\d{1,4})\s*[xX×])(?=\s|$)',
  );
  static final RegExp _qtyLabel = RegExp(
    r'\bqty\.?\s*[:=]?\s*(\d{1,4})\b',
    caseSensitive: false,
  );
  static final RegExp _qtyWithUnit = RegExp(
    r'\b(\d{1,4})\s*(boxes|box|bxs?|pcs|pc|pieces?|packs?|pks?|tubs?|cases?|'
    r'ctns?|cartons?|units?|trays?|bags?|cups?|cones?|bars?|gal|gallons?)\b',
    caseSensitive: false,
  );
  static final RegExp _atPrice = RegExp(
    '@\\s*(?:[₱\$€£¥]|php)?\\s*($_numberBody)',
    caseSensitive: false,
  );
  static final RegExp _letters = RegExp(r'[A-Za-z]');

  // Largest believable quantity on one supply-receipt line.
  static const int _maxQuantity = 9999;

  /// Groups positioned lines into visual rows, left to right, then parses them.
  List<ParsedReceiptItem> parsePositionedLines(List<OcrTextLine> lines) {
    return parseLines(buildRows(lines));
  }

  /// Rebuilds receipt rows from positioned text lines.
  ///
  /// Two lines belong to the same row when their vertical centers are closer
  /// than about half a line height.
  List<String> buildRows(List<OcrTextLine> lines) {
    final usable = lines.where((l) => l.text.trim().isNotEmpty).toList()
      ..sort((a, b) => a.centerY.compareTo(b.centerY));
    if (usable.isEmpty) return const [];

    final rows = <List<OcrTextLine>>[];
    for (final line in usable) {
      final current = rows.isEmpty ? null : rows.last;
      if (current != null && _belongsToRow(line, current)) {
        current.add(line);
      } else {
        rows.add([line]);
      }
    }

    return rows.map((row) {
      row.sort((a, b) => a.left.compareTo(b.left));
      return row.map((l) => l.text.trim()).join('  ');
    }).toList();
  }

  bool _belongsToRow(OcrTextLine line, List<OcrTextLine> row) {
    final rowCenter =
        row.map((l) => l.centerY).reduce((a, b) => a + b) / row.length;
    final rowHeight =
        row.map((l) => l.height).reduce((a, b) => a + b) / row.length;
    final tolerance = math.max(rowHeight, line.height) * 0.5;
    return (line.centerY - rowCenter).abs() <= tolerance;
  }

  /// Parses plain text lines (one receipt row per line).
  List<ParsedReceiptItem> parseLines(List<String> lines) {
    final items = <ParsedReceiptItem>[];
    for (final line in lines) {
      final item = parseLine(line);
      if (item != null) items.add(item);
    }
    return items;
  }

  /// Parses a single receipt row. Returns null when it is not a product line.
  ParsedReceiptItem? parseLine(String rawLine) {
    final line = rawLine.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (line.isEmpty || _noisePattern.hasMatch(line)) return null;

    var working = line;
    int? explicitQty;
    double? explicitUnitPrice;

    // "3 @ 12.50" — the number after @ is always the unit price.
    final at = _atPrice.firstMatch(working);
    if (at != null) {
      explicitUnitPrice = _toNumber(at.group(1));
      working = working.replaceRange(at.start, at.end, ' ');
    }

    // Quantity written with a marker: "x 10", "10x", "qty: 8", "5 boxes".
    for (final pattern in [_qtyLabel, _qtyWithX, _qtyWithUnit]) {
      final match = pattern.firstMatch(working);
      if (match == null) continue;
      final value = match.group(1) ?? match.group(2);
      explicitQty = int.tryParse(value ?? '');
      if (explicitQty != null) {
        working = working.replaceRange(match.start, match.end, ' ');
        break;
      }
    }

    final tokens = working.split(' ').where((t) => t.isNotEmpty).toList();

    // Leading SKU codes (4+ digits) are not quantities; drop them.
    while (tokens.isNotEmpty && RegExp(r'^\d{4,}$').hasMatch(tokens.first)) {
      tokens.removeAt(0);
    }

    // A small leading number is a quantity: "3 Vanilla Tub 150.00".
    int? leadingQty;
    if (tokens.length > 1 && RegExp(r'^\d{1,3}$').hasMatch(tokens.first)) {
      leadingQty = int.parse(tokens.removeAt(0));
    }

    // Collect the numbers at the end of the row (qty / unit price / total).
    final trailing = <_NumberToken>[];
    while (tokens.isNotEmpty) {
      final number = _parseNumberToken(tokens.last);
      if (number == null) break;
      trailing.insert(0, number);
      tokens.removeLast();
    }

    final name = _cleanName(tokens.join(' '));
    if (!_looksLikeProductName(name)) return null;

    final resolved = _resolveNumbers(
      explicitQty: explicitQty ?? leadingQty,
      explicitUnitPrice: explicitUnitPrice,
      trailing: trailing,
    );
    if (resolved == null) return null;

    return ParsedReceiptItem(
      name: name,
      quantity: resolved.quantity,
      unitPrice: resolved.unitPrice,
      confidence: resolved.confidence,
      sourceLine: line,
    );
  }

  /// Decides which numbers are the quantity and which is the unit price.
  _Resolved? _resolveNumbers({
    required int? explicitQty,
    required double? explicitUnitPrice,
    required List<_NumberToken> trailing,
  }) {
    if (explicitQty != null) {
      if (explicitQty <= 0 || explicitQty > _maxQuantity) return null;
      double? price = explicitUnitPrice;
      var confidence = 0.7;
      if (price == null && trailing.isNotEmpty) {
        // [unit, total] -> unit price. A lone number is treated as the unit
        // price; the review screen lets the user correct it.
        if (trailing.length >= 2) {
          price = trailing[trailing.length - 2].value;
          if (_matchesTotal(explicitQty, price, trailing.last.value)) {
            confidence = 0.8;
          }
        } else {
          price = trailing.single.value;
        }
      }
      return _Resolved(explicitQty, price, confidence);
    }

    if (trailing.isEmpty) return null;

    // "Mango Sorbet 3 @ 12.50" — the number before @ is the quantity.
    if (explicitUnitPrice != null) {
      final q = trailing.last;
      if (q.isWholeNumber && !q.hasDecimals && _validQty(q.value)) {
        return _Resolved(q.value.toInt(), explicitUnitPrice, 0.7);
      }
      return null;
    }

    // [qty, unit, total] — the most common supply-receipt layout.
    if (trailing.length >= 3) {
      final q = trailing[trailing.length - 3];
      final unit = trailing[trailing.length - 2].value;
      final total = trailing.last.value;
      if (q.isWholeNumber && _validQty(q.value)) {
        final matches = _matchesTotal(q.value.toInt(), unit, total);
        return _Resolved(q.value.toInt(), unit, matches ? 0.8 : 0.55);
      }
    }

    if (trailing.length >= 2) {
      final a = trailing[trailing.length - 2];
      final b = trailing.last;
      // [qty, price]
      if (a.isWholeNumber && !a.hasDecimals && _validQty(a.value)) {
        return _Resolved(a.value.toInt(), b.value, 0.6);
      }
      // [unit, total] without a quantity — derive it when it divides evenly.
      if (a.value > 0) {
        final ratio = b.value / a.value;
        final rounded = ratio.round();
        if (rounded >= 1 && (ratio - rounded).abs() < 0.01) {
          return _Resolved(rounded, a.value, 0.55);
        }
      }
      return _Resolved(1, b.value, 0.35);
    }

    final only = trailing.single;
    // "Vanilla Tub 12" — a plain whole number is a quantity.
    if (only.isWholeNumber && !only.hasDecimals && _validQty(only.value)) {
      return _Resolved(only.value.toInt(), null, 0.5);
    }
    // "Vanilla Tub 45.00" — a price with no quantity; assume one.
    return _Resolved(1, only.value, 0.35);
  }

  bool _matchesTotal(int qty, double unit, double total) =>
      (qty * unit - total).abs() < 0.05;

  bool _validQty(double value) => value >= 1 && value <= _maxQuantity;

  _NumberToken? _parseNumberToken(String token) {
    final match = _numberToken.firstMatch(token.trim());
    if (match == null) return null;
    final body = match.group(1)!;
    final value = _toNumber(body);
    if (value == null) return null;
    return _NumberToken(value: value, hasDecimals: body.contains('.'));
  }

  double? _toNumber(String? text) =>
      text == null ? null : double.tryParse(text.replaceAll(',', ''));

  String _cleanName(String name) {
    return name
        .replaceAll(RegExp(r'^[\-–—:•*.#\s]+'), '')
        .replaceAll(RegExp(r'[\-–—:•*@#\s]+$'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  bool _looksLikeProductName(String name) {
    if (name.length < 2) return false;
    final letterCount = _letters.allMatches(name).length;
    return letterCount >= 2;
  }
}

class _NumberToken {
  final double value;
  final bool hasDecimals;

  const _NumberToken({required this.value, required this.hasDecimals});

  bool get isWholeNumber => value == value.truncateToDouble();
}

class _Resolved {
  final int quantity;
  final double? unitPrice;
  final double confidence;

  const _Resolved(this.quantity, this.unitPrice, this.confidence);
}

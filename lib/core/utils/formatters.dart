/// Text formatting shared by every screen and by the PDF receipt.
library;

const List<String> _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// 1250.5 becomes "₱1,250.50".
String formatPeso(double amount) {
  final fixed = amount.abs().toStringAsFixed(2);
  final dot = fixed.indexOf('.');
  final whole = fixed.substring(0, dot);
  final grouped = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) grouped.write(',');
    grouped.write(whole[i]);
  }
  return '${amount < 0 ? '-' : ''}₱$grouped${fixed.substring(dot)}';
}

/// "1 box", "2 boxes". Pass [plural] when adding "s" is not enough.
String formatCount(int count, String singular, [String? plural]) =>
    '$count ${count == 1 ? singular : (plural ?? '${singular}s')}';

/// "23 Dec 2026".
String formatDate(DateTime date) =>
    '${date.day} ${_months[date.month - 1]} ${date.year}';

/// The receipt number shown everywhere for one shipment: "CS-20261223-A1B2C3".
String formatReceiptNumber(String shipmentId, DateTime date) {
  final day =
      '${date.year}'
      '${date.month.toString().padLeft(2, '0')}'
      '${date.day.toString().padLeft(2, '0')}';
  final id = shipmentId.length > 6 ? shipmentId.substring(0, 6) : shipmentId;
  return 'CS-$day-${id.toUpperCase()}';
}

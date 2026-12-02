/// PharmaCash amounts are integer paise on the API (₹1 = 100).
library;

/// "₹1,23,456" — Indian digit grouping; whole rupees drop ".00".
String formatInr(int paise) {
  final bool negative = paise < 0;
  final int absolute = paise.abs();
  final int rupees = absolute ~/ 100;
  final int fraction = absolute % 100;
  String digits = rupees.toString();
  if (digits.length > 3) {
    final String tail = digits.substring(digits.length - 3);
    String head = digits.substring(0, digits.length - 3);
    final List<String> groups = <String>[];
    while (head.length > 2) {
      groups.insert(0, head.substring(head.length - 2));
      head = head.substring(0, head.length - 2);
    }
    if (head.isNotEmpty) groups.insert(0, head);
    digits = <String>[...groups, tail].join(',');
  }
  final String sign = negative ? '−' : '';
  final String cents = fraction == 0
      ? ''
      : '.${fraction.toString().padLeft(2, '0')}';
  return '$sign₹$digits$cents';
}

/// Whole rupees typed by staff ("50", "1,000", "₹ 200") → paise, or null.
int? parseRupees(String input) {
  final String digits = input.replaceAll(RegExp('[^0-9]'), '');
  if (digits.isEmpty || digits.length > 7) return null;
  final int rupees = int.parse(digits);
  if (rupees <= 0) return null;
  return rupees * 100;
}

/// Largest single give/payment the API accepts (₹1,00,000).
const int maxTransactionPaise = 10000000;

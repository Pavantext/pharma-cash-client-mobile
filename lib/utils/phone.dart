// Mirrors the server's normalize_indian_mobile so forms catch typos before a
// round trip. The server stays the source of truth.

final RegExp _separators = RegExp(r'[\s\-().]');
final RegExp _indianMobile = RegExp(r'^[6-9]\d{9}$');

/// `98765 43210`, `09876543210`, `+91 98765 43210` → `+919876543210`;
/// null if it isn't a valid Indian mobile number.
String? normalizeIndianMobile(String raw) {
  String digits = raw.trim().replaceAll(_separators, '');
  if (digits.startsWith('+')) {
    if (!digits.startsWith('+91')) return null;
    digits = digits.substring(3);
  } else if (digits.length == 12 && digits.startsWith('91')) {
    digits = digits.substring(2);
  } else if (digits.length == 11 && digits.startsWith('0')) {
    digits = digits.substring(1);
  }
  return _indianMobile.hasMatch(digits) ? '+91$digits' : null;
}

/// `+919876543210` → `+91 98765 43210`
String formatIndianMobile(String e164) {
  final String local = e164.replaceFirst(RegExp(r'^\+91'), '');
  if (local.length != 10) return e164;
  return '+91 ${local.substring(0, 5)} ${local.substring(5)}';
}

/// The 10 local digits, for wa.me links (`91` is added by the caller).
String localDigits(String e164) => e164.replaceFirst(RegExp(r'^\+91'), '');

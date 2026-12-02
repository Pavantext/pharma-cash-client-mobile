// Client-side checks that mirror the server (app/core/security.py and the
// request schemas). Functions return an i18n *key* (see validationMessage) or
// null when the value is fine.

import 'package:pharmacash_mobile/utils/phone.dart';

const int passwordMinLength = 8;
const int passwordMaxLength = 128;

enum PasswordRuleId { length, notDigits, noPhone, noSpaces, different, matches }

class PasswordRule {
  const PasswordRule(this.id, {required this.ok});

  final PasswordRuleId id;
  final bool ok;
}

List<PasswordRule> passwordRules(
  String password, {
  String? phone,
  String? current,
  String? confirm,
}) {
  final String localPhone = phone == null ? '' : localDigits(phone);
  final bool filled = password.isNotEmpty;
  return <PasswordRule>[
    PasswordRule(
      PasswordRuleId.length,
      ok:
          password.length >= passwordMinLength &&
          password.length <= passwordMaxLength,
    ),
    PasswordRule(
      PasswordRuleId.notDigits,
      ok: filled && !RegExp(r'^\d+$').hasMatch(password),
    ),
    PasswordRule(
      PasswordRuleId.noPhone,
      ok: filled && !(localPhone.isNotEmpty && password.contains(localPhone)),
    ),
    PasswordRule(
      PasswordRuleId.noSpaces,
      ok: filled && password.trim() == password,
    ),
    if (current != null)
      PasswordRule(PasswordRuleId.different, ok: filled && password != current),
    if (confirm != null)
      PasswordRule(PasswordRuleId.matches, ok: filled && password == confirm),
  ];
}

bool allRulesPass(List<PasswordRule> rules) =>
    rules.every((PasswordRule rule) => rule.ok);

final RegExp _branchCode = RegExp(r'^[A-Z0-9][A-Z0-9-]{1,31}$');
final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

String? validatePhone(String value) =>
    normalizeIndianMobile(value) == null ? 'phone' : null;

String? validateRequired(String value) => value.isEmpty ? 'required' : null;

String? validateName(String value) {
  final int length = value.trim().length;
  return length < 2 || length > 120 ? 'name' : null;
}

/// Optional email: empty is fine.
String? validateOptionalEmail(String value) {
  final String trimmed = value.trim();
  return trimmed.isEmpty || _email.hasMatch(trimmed) ? null : 'email';
}

String? validateBranchCode(String value) =>
    _branchCode.hasMatch(value.trim().toUpperCase()) ? null : 'branchCode';

/// Optional phone: empty is fine.
String? validateOptionalPhone(String value) =>
    value.trim().isEmpty ? null : validatePhone(value);

String? emptyToNull(String value) {
  final String trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

final RegExp _fourDigits = RegExp(r'^\d{4}$');
final RegExp _activationCode = RegExp(r'^[2-9A-HJKMNP-Z]{8}$');

/// Wallet PIN: exactly 4 digits, not all the same, not a straight run
/// (same rule as the server's weak_pin check).
String? validatePin(String value) {
  if (!_fourDigits.hasMatch(value)) return 'pin';
  if (value.split('').toSet().length == 1) return 'weakPin';
  if ('0123456789'.contains(value) || '9876543210'.contains(value)) {
    return 'weakPin';
  }
  return null;
}

/// `abcd-2345`, `ABCD2345` → `ABCD-2345`; null if it can't be a code.
String? normalizeActivationCode(String raw) {
  final String compact = raw.toUpperCase().replaceAll(RegExp('[^0-9A-Z]'), '');
  if (!_activationCode.hasMatch(compact)) return null;
  return '${compact.substring(0, 4)}-${compact.substring(4)}';
}

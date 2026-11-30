import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, String> _messages(String locale) {
  final Map<String, dynamic> arb =
      jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
          as Map<String, dynamic>;
  return <String, String>{
    for (final MapEntry<String, dynamic> entry in arb.entries)
      if (!entry.key.startsWith('@')) entry.key: entry.value as String,
  };
}

Set<String> _placeholders(String message) => RegExp(
  r'\{(\w+)\}',
).allMatches(message).map((RegExpMatch m) => m.group(1)!).toSet();

void main() {
  final Map<String, String> en = _messages('en');

  test('English has every string the web client has (incl. new ones)', () {
    expect(en.length, greaterThanOrEqualTo(200));
    expect(en['commonShare'], 'Share');
    expect(en['branchesEmpty'], 'No branches yet');
  });

  for (final String locale in <String>['kn', 'te']) {
    group(locale, () {
      final Map<String, String> other = _messages(locale);

      test('has exactly the same keys as English', () {
        expect(other.keys.toSet(), en.keys.toSet());
      });

      test('has no empty strings', () {
        for (final MapEntry<String, String> entry in other.entries) {
          expect(entry.value.trim(), isNotEmpty, reason: entry.key);
        }
      });

      test('keeps every placeholder', () {
        for (final MapEntry<String, String> entry in en.entries) {
          expect(
            _placeholders(other[entry.key]!),
            _placeholders(entry.value),
            reason: entry.key,
          );
        }
      });
    });
  }

  test('placeholders are declared in the English metadata', () {
    final Map<String, dynamic> arb =
        jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
            as Map<String, dynamic>;
    for (final MapEntry<String, String> entry in en.entries) {
      final Set<String> names = _placeholders(entry.value);
      if (names.isEmpty) continue;
      final Map<String, dynamic> meta =
          (arb['@${entry.key}'] as Map<String, dynamic>)['placeholders']
              as Map<String, dynamic>;
      expect(meta.keys.toSet(), names, reason: entry.key);
    }
  });
}

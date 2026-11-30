import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacash_mobile/ui/core/components/seal_stamp.dart';
import 'package:pharmacash_mobile/utils/people.dart';
import 'package:pharmacash_mobile/utils/phone.dart';
import 'package:pharmacash_mobile/utils/temp_password.dart';
import 'package:pharmacash_mobile/utils/validation.dart';

void main() {
  group('normalizeIndianMobile', () {
    for (final String raw in <String>[
      '9876543210',
      '09876543210',
      '919876543210',
      '+919876543210',
      '+91 98765 43210',
      ' 98765-43210 ',
      '(+91) 98765 43210',
    ]) {
      test('accepts "$raw"', () {
        expect(normalizeIndianMobile(raw), '+919876543210');
      });
    }

    for (final String raw in <String>[
      '',
      '12345',
      '5876543210',
      '98765432101',
      '+14155550123',
      '98765abcde',
      '+91 5876543210',
    ]) {
      test('rejects "$raw"', () {
        expect(normalizeIndianMobile(raw), isNull);
      });
    }

    test('formats for display', () {
      expect(formatIndianMobile('+919876543210'), '+91 98765 43210');
      expect(formatIndianMobile('oops'), 'oops');
      expect(localDigits('+919876543210'), '9876543210');
    });
  });

  group('passwordRules', () {
    bool ok(
      PasswordRuleId id,
      String password, {
      String? current,
      String? confirm,
    }) => passwordRules(
      password,
      phone: '+919876543210',
      current: current,
      confirm: confirm,
    ).firstWhere((PasswordRule r) => r.id == id).ok;

    test('mirror the server policy', () {
      expect(ok(PasswordRuleId.length, 'short1'), isFalse);
      expect(ok(PasswordRuleId.length, 'long-enough'), isTrue);
      expect(ok(PasswordRuleId.length, 'x' * 129), isFalse);
      expect(ok(PasswordRuleId.notDigits, '12345678'), isFalse);
      expect(ok(PasswordRuleId.noPhone, 'pass9876543210'), isFalse);
      expect(ok(PasswordRuleId.noSpaces, ' padded-pass '), isFalse);
      expect(
        ok(PasswordRuleId.different, 'Same-pass-1', current: 'Same-pass-1'),
        isFalse,
      );
      expect(
        ok(PasswordRuleId.matches, 'Brand-new-1', confirm: 'Brand-new-2'),
        isFalse,
      );
    });

    test('a reasonable password passes everything', () {
      expect(
        allRulesPass(
          passwordRules(
            'Mayura@2026',
            phone: '+919876543210',
            current: 'old',
            confirm: 'Mayura@2026',
          ),
        ),
        isTrue,
      );
    });

    test('an empty password fails', () {
      expect(allRulesPass(passwordRules('')), isFalse);
    });
  });

  group('validators', () {
    test('branch code, name, email', () {
      expect(validateBranchCode('mayura-cb'), isNull);
      expect(validateBranchCode('-BAD'), 'branchCode');
      expect(validateName('A'), 'name');
      expect(validateName('Ravi'), isNull);
      expect(validateOptionalEmail(''), isNull);
      expect(validateOptionalEmail('not-an-email'), 'email');
      expect(validateOptionalEmail('ravi@gmail.com'), isNull);
      expect(validateOptionalPhone(''), isNull);
      expect(validateOptionalPhone('123'), 'phone');
    });
  });

  group('generateTempPassword', () {
    test('has the Herb-0000-Herb shape and passes the policy', () {
      final RegExp shape = RegExp(r'^([A-Z][a-z]+)-(\d{4})-([A-Z][a-z]+)$');
      for (int i = 0; i < 200; i++) {
        final String password = generateTempPassword();
        final RegExpMatch? match = shape.firstMatch(password);
        expect(match, isNotNull, reason: password);
        expect(match!.group(1), isNot(match.group(3)));
        expect(herbs, contains(match.group(1)));
        expect(
          allRulesPass(passwordRules(password, phone: '+919876543210')),
          isTrue,
        );
      }
    });

    test('varies', () {
      final Set<String> seen = <String>{
        for (int i = 0; i < 50; i++) generateTempPassword(),
      };
      expect(seen.length, greaterThan(45));
    });

    test('is deterministic with a seeded random', () {
      expect(
        generateTempPassword(random: Random(1)),
        generateTempPassword(random: Random(1)),
      );
    });
  });

  group('people', () {
    test('initials keep whole Indic letters', () {
      expect(initials('Lakshmi Devi'), 'LD');
      expect(initials('ravi'), 'R');
      expect(initials('ಲಕ್ಷ್ಮಿ ದೇವಿ'), 'ಲದೇ');
      expect(initials('   '), '');
    });

    test('stamp tone is stable', () {
      expect(stampTone('abc'), stampTone('abc'));
      expect(StampTone.values, contains(stampTone('some-uuid')));
    });

    test('greeting periods', () {
      expect(greetingPeriod(DateTime(2026, 1, 1, 8)), GreetingPeriod.morning);
      expect(
        greetingPeriod(DateTime(2026, 1, 1, 13)),
        GreetingPeriod.afternoon,
      );
      expect(greetingPeriod(DateTime(2026, 1, 1, 19)), GreetingPeriod.evening);
    });

    test('first name and lock state', () {
      expect(firstName('Lakshmi Devi'), 'Lakshmi');
      final DateTime now = DateTime(2026, 11, 30, 10);
      expect(isLocked(null, now), isFalse);
      expect(isLocked(now.add(const Duration(minutes: 5)), now), isTrue);
      expect(isLocked(now.subtract(const Duration(minutes: 5)), now), isFalse);
    });
  });

  group('ringChunks', () {
    test('keeps virama-joined Kannada and Telugu clusters together', () {
      expect(ringChunks('ON'), <String>['O', 'N']);
      // ಕರ್ತ: ರ್ + ತ must stay one piece so the conjunct shapes.
      expect(ringChunks('ಕರ್ತ'), <String>['ಕ', 'ರ್ತ']);
      expect(ringChunks('డ్యూ'), <String>['డ్యూ']);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmacash_mobile/ui/core/language/when.dart';
import 'package:pharmacash_mobile/utils/money.dart';
import 'package:pharmacash_mobile/utils/request_id.dart';
import 'package:pharmacash_mobile/utils/validation.dart';

void main() {
  group('formatInr', () {
    test('Indian grouping, whole rupees drop .00', () {
      expect(formatInr(0), '₹0');
      expect(formatInr(1000), '₹10');
      expect(formatInr(100000), '₹1,000');
      expect(formatInr(12345600), '₹1,23,456');
      expect(formatInr(1000000000), '₹1,00,00,000');
    });

    test('keeps paise when there are any', () {
      expect(formatInr(12345678), '₹1,23,456.78');
      expect(formatInr(5), '₹0.05');
      expect(formatInr(150), '₹1.50');
    });

    test('negative amounts get a minus sign', () {
      expect(formatInr(-5000), '−₹50');
    });
  });

  group('parseRupees', () {
    test('typed rupees → paise', () {
      expect(parseRupees('50'), 5000);
      expect(parseRupees(' 1,200 '), 120000);
    });

    test('empty, zero or absurd input → null', () {
      expect(parseRupees(''), isNull);
      expect(parseRupees('0'), isNull);
      expect(parseRupees('12345678'), isNull);
    });
  });

  group('RequestIdKeeper', () {
    test('the same submission retried reuses its id', () {
      final RequestIdKeeper keeper = RequestIdKeeper();
      final String first = keeper.idFor(('+919900112233', 5000));
      expect(keeper.idFor(('+919900112233', 5000)), first);
    });

    test('a different submission gets a new id', () {
      final RequestIdKeeper keeper = RequestIdKeeper();
      final String first = keeper.idFor(('+919900112233', 5000));
      expect(keeper.idFor(('+919900112233', 10000)), isNot(first));
    });

    test('after success (reset) the same amount is a new give', () {
      final RequestIdKeeper keeper = RequestIdKeeper();
      final String first = keeper.idFor(('+919900112233', 5000));
      keeper.reset();
      expect(keeper.idFor(('+919900112233', 5000)), isNot(first));
    });

    test('ids are RFC 4122 version-4 UUIDs', () {
      final RegExp v4 = RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      );
      for (int i = 0; i < 20; i++) {
        expect(newRequestId(), matches(v4));
      }
    });
  });

  group('validatePin', () {
    test('accepts an ordinary 4-digit PIN', () {
      expect(validatePin('2580'), isNull);
      expect(validatePin('1357'), isNull);
    });

    test('wrong length or not digits', () {
      expect(validatePin('123'), 'pin');
      expect(validatePin('12a4'), 'pin');
    });

    test('same digit or a straight run is too easy', () {
      expect(validatePin('1111'), 'weakPin');
      expect(validatePin('1234'), 'weakPin');
      expect(validatePin('9876'), 'weakPin');
    });
  });

  test('normalizeActivationCode', () {
    expect(normalizeActivationCode('abcd-2345'), 'ABCD-2345');
    expect(normalizeActivationCode('ABCD2345'), 'ABCD-2345');
    expect(normalizeActivationCode('ABC1-2345'), isNull, reason: 'no 1');
    expect(normalizeActivationCode('ABCD-234'), isNull);
  });

  test('formatClock', () {
    expect(formatClock(const Duration(seconds: 5)), '0:05');
    expect(formatClock(const Duration(minutes: 4, seconds: 5)), '4:05');
    expect(
      formatClock(const Duration(hours: 2, minutes: 4, seconds: 5)),
      '2:04:05',
    );
    expect(formatClock(const Duration(seconds: -3)), '0:00');
  });
}

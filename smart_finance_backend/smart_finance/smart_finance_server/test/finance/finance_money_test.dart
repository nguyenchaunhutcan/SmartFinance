import 'package:smart_finance_server/src/finance/finance_money.dart';
import 'package:test/test.dart';

void main() {
  group('validateVndAmount', () {
    test('accepts whole VND values within the safe integer range', () {
      expect(validateVndAmount(0), 0);
      expect(validateVndAmount(10000000), 10000000);
      expect(validateVndAmount(maxSafeVnd.toDouble()), maxSafeVnd);
    });

    test('rejects non-finite, fractional, negative, and unsafe values', () {
      for (final value in [
        double.nan,
        double.infinity,
        double.negativeInfinity,
        -1.0,
        0.5,
        maxSafeVnd.toDouble() + 2,
      ]) {
        expect(
          () => validateVndAmount(value),
          throwsA(isA<ArgumentError>()),
          reason: '$value must not be accepted as a VND amount',
        );
      }
    });
  });

  test('numeric database values convert to API doubles without formatting', () {
    expect(vndNumericToDouble(10000000), 10000000);
    expect(vndNumericToDouble('100000.00'), 100000);
  });
}

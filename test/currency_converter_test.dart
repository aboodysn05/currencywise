import 'package:flutter_test/flutter_test.dart';
import 'package:currencywise/utils/currency_converter.dart';

void main() {
  const rates = {'EUR': 0.85, 'JOD': 0.709};
  test('50 EUR displays as 41.71 JOD without rounding in convert', () {
    final amount = convert(50, 'EUR', 'JOD', rates);
    expect(amount.toStringAsFixed(2), '41.71');
    expect(amount, closeTo(50 / 0.85 * 0.709, 0.000000001));
    expect(amount, isNot(41.71));
  });
  test('same currency keeps the amount', () {
    expect(convert(50, 'EUR', 'EUR', rates), closeTo(50, 0.000000001));
  });
  test('missing source or target currency throws', () {
    expect(() => convert(50, 'USD', 'JOD', rates), throwsArgumentError);
    expect(() => convert(50, 'EUR', 'USD', rates), throwsArgumentError);
  });
  test('zero source or target rate throws', () {
    expect(
      () => convert(50, 'EUR', 'JOD', {'EUR': 0, 'JOD': 0.709}),
      throwsArgumentError,
    );
    expect(
      () => convert(50, 'EUR', 'JOD', {'EUR': 0.85, 'JOD': 0}),
      throwsArgumentError,
    );
  });
  test('preview keeps the unit rate before an amount is entered', () {
    final preview = previewConversion(null, 'EUR', 'JOD', rates);
    expect(preview.rate, closeTo(0.709 / 0.85, 0.000000001));
    expect(preview.amount, isNull);
    expect(preview.error, isNull);
  });

  test(
    'preview distinguishes a missing currency from an overflowing amount',
    () {
      final missing = previewConversion(10, 'USD', 'JOD', rates);
      expect(missing.error, 'Exchange rates unavailable for these currencies.');
      expect(missing.rate, isNull);

      final overflow = previewConversion(1e308, 'USD', 'JOD', {
        'USD': 1,
        'JOD': 2,
      });
      expect(overflow.error, 'Exchange rates unavailable for this amount.');
      expect(overflow.amount, isNull);
      expect(overflow.rate, 2);
    },
  );
}

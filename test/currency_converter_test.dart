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
}

import 'package:flutter_test/flutter_test.dart';
import 'package:currencywise/utils/validators.dart';

void main() {
  test('title trims spaces and requires 2 to 40 characters', () {
    for (final value in [null, '', '  ', 'A', List.filled(41, 'a').join()]) {
      expect(
        Validators.title(value),
        'Please enter a title (2-40 characters).',
      );
    }
    for (final value in ['Hi', ' Hotel ', List.filled(40, 'a').join()]) {
      expect(Validators.title(value), isNull);
    }
  });
  test('amount accepts positive decimals within the limit', () {
    for (final value in ['1', ' 50.25 ', '.50', '1000000']) {
      expect(Validators.amount(value), isNull);
    }
    for (final value in [
      null,
      '',
      ' ',
      'abc',
      '12a',
      '-1',
      '0',
      '0.00',
      '1000000.01',
      '1.2.3',
      'NaN',
      'Infinity',
      '1e3',
    ]) {
      expect(Validators.amount(value), 'Enter a valid amount greater than 0.');
    }
  });
  test('currency must be selected', () {
    for (final value in [null, '', '  ']) {
      expect(Validators.currency(value), 'Please select a currency.');
    }
    expect(Validators.currency(' JOD '), isNull);
  });
  test('category must be selected', () {
    for (final value in [null, '', '  ']) {
      expect(Validators.category(value), 'Please choose a category.');
    }
    expect(Validators.category(' Travel '), isNull);
  });
  test('date is required and cannot be after today', () {
    final now = DateTime.now();
    expect(Validators.date(null), 'Date cannot be in the future.');
    expect(
      Validators.date(DateTime(now.year, now.month, now.day + 1)),
      'Date cannot be in the future.',
    );
    expect(Validators.date(now), isNull);
    expect(Validators.date(DateTime(now.year, now.month, now.day - 1)), isNull);
  });
}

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
  test('name trims spaces and requires 2 to 30 characters', () {
    for (final value in [null, '', ' ', 'A', List.filled(31, 'a').join()]) {
      expect(Validators.name(value), 'Please enter your name.');
    }
    expect(Validators.name(' Abdullah '), isNull);
    expect(Validators.name(List.filled(30, 'a').join()), isNull);
  });
  test(
    'budget and converter amount require finite positive decimal numbers',
    () {
      for (final value in [
        null,
        '',
        ' ',
        'abc',
        '-1',
        '0',
        'NaN',
        'Infinity',
        '1e3',
      ]) {
        expect(Validators.budget(value), 'Budget must be greater than 0.');
        expect(
          Validators.converterAmount(value),
          'Enter an amount greater than 0.',
        );
      }
      for (final value in ['1', ' 500.50 ', '.25', '1000001']) {
        expect(Validators.budget(value), isNull);
        expect(Validators.converterAmount(value), isNull);
      }
    },
  );
}

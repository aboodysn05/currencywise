import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:currencywise/services/rates_service.dart';
import 'package:currencywise/state/app_state.dart';
import 'package:currencywise/models/expense.dart';
import 'package:currencywise/utils/currency_converter.dart';

void main() {
  test('request errors are clear and invalid responses are rejected', () async {
    for (final response in [
      http.Response('unavailable', 503),
      http.Response('not JSON', 200),
      http.Response('[]', 200),
      http.Response('{"result":"error"}', 200),
    ]) {
      final client = MockClient((_) async => response);
      addTearDown(client.close);
      await expectLater(
        RatesService(client: client).fetchRates('JOD'),
        throwsException,
      );
    }
    final offline = MockClient(
      (_) async => throw http.ClientException('Offline'),
    );
    addTearDown(offline.close);
    await expectLater(
      RatesService(client: offline).fetchRates('JOD'),
      throwsException,
    );
    final slow = MockClient((_) => Completer<http.Response>().future);
    addTearDown(slow.close);
    await expectLater(
      RatesService(
        client: slow,
        timeout: const Duration(milliseconds: 1),
      ).fetchRates('JOD'),
      throwsException,
    );
  });
  test('conversion rejects nonfinite and overflowing values', () {
    for (final rate in [0.0, -1.0, double.infinity, double.nan]) {
      expect(
        () => convert(50, 'USD', 'JOD', {'USD': 1, 'JOD': rate}),
        throwsArgumentError,
      );
    }
    expect(
      () => convert(double.infinity, 'USD', 'JOD', {'USD': 1, 'JOD': .709}),
      throwsArgumentError,
    );
    expect(
      () => convert(1e308, 'USD', 'JOD', {'USD': 1, 'JOD': 1e308}),
      throwsArgumentError,
    );
  });
  test('adding an expense cannot overflow the total', () {
    final state = AppState(seedSamples: false);
    addTearDown(state.dispose);
    Expense large(String id) => Expense(
      id: id,
      title: 'Large',
      amount: 1,
      currency: 'USD',
      category: 'Other',
      date: DateTime.now(),
      rateUsed: 1e308,
      convertedAmount: 1e308,
    );
    state.addExpense(large('1'));
    expect(() => state.addExpense(large('2')), throwsArgumentError);
    expect(state.expenses.length, 1);
    expect(state.totalSpent.isFinite, isTrue);
    expect(state.percentSpent.isFinite, isTrue);
  });
}

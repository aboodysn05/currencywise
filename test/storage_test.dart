import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:currencywise/models/expense.dart';
import 'package:currencywise/models/user_profile.dart';
import 'package:currencywise/models/exchange_rates.dart';
import 'package:currencywise/services/storage_service.dart';
import 'package:currencywise/services/rates_service.dart';
import 'package:currencywise/state/app_state.dart';

class OfflineRates extends RatesService {
  @override
  Future<ExchangeRates> fetchRates(String base) async =>
      throw Exception('Offline');
}

class PendingRates extends RatesService {
  final response = Completer<ExchangeRates>();
  int calls = 0;
  @override
  Future<ExchangeRates> fetchRates(String base) {
    calls++;
    return response.future;
  }
}

class FailedStorage extends StorageService {
  @override
  Future<bool> saveAll(
    UserProfile profile,
    List<Expense> expenses,
    ExchangeRates? rates,
  ) async => false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  const profile = UserProfile(
    name: 'Abdullah',
    homeCurrency: 'JOD',
    monthlyBudget: 500,
  );
  final expense = Expense(
    id: 'hotel',
    title: 'Hotel',
    amount: 50,
    currency: 'EUR',
    category: 'Travel',
    date: DateTime(2026, 12, 4),
    rateUsed: .709 / .85,
    convertedAmount: 41.71,
  );
  final rates = ExchangeRates(
    baseCode: 'USD',
    rates: {'USD': 1, 'EUR': .85, 'JOD': .709},
    lastUpdated: DateTime(2026, 12, 4, 9, 0, 0, 123),
  );

  test('profile, expenses and rates round-trip as JSON strings', () async {
    final storage = StorageService();
    expect(await storage.loadProfile(), isNull);
    expect(await storage.loadExpenses(), isNull);
    expect(await storage.loadRates(), isNull);
    expect(await storage.saveProfile(profile), isTrue);
    expect(await storage.saveExpenses([expense]), isTrue);
    expect(await storage.saveRates(rates), isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(StorageService.dataKey), isNotNull);
    expect((await storage.loadProfile())!.toJson(), profile.toJson());
    expect((await storage.loadExpenses())!.single.toJson(), expense.toJson());
    expect((await storage.loadRates())!.toJson(), rates.toJson());
  });

  test('corrupt JSON and wrong types return null without throwing', () async {
    for (final value in [
      'broken',
      '[]',
      '{"profile":5,"expenses":{},"rates":null}',
      5,
    ]) {
      SharedPreferences.setMockInitialValues({StorageService.dataKey: value});
      final storage = StorageService();
      expect(await storage.loadProfile(), isNull);
      expect(await storage.loadExpenses(), isNull);
      expect(await storage.loadRates(), isNull);
      final state = await AppState.load(storage);
      expect(state.userProfile.homeCurrency, 'JOD');
      expect(state.expenses, isEmpty);
      state.dispose();
    }
  });

  test('invalid numbers and duplicate expense IDs are rejected', () async {
    final badExpense = expense.toJson()..['convertedAmount'] = -1;
    SharedPreferences.setMockInitialValues({
      StorageService.dataKey: jsonEncode({
        'profile': {'name': 'A', 'homeCurrency': 'JOD', 'monthlyBudget': 0},
        'expenses': [badExpense],
        'rates': {
          'result': 'success',
          'base_code': 'JOD',
          'time_last_update_unix': 1,
          'rates': {'JOD': 0},
        },
      }),
    });
    final storage = StorageService();
    expect(await storage.loadProfile(), isNull);
    expect(await storage.loadExpenses(), isNull);
    expect(await storage.loadRates(), isNull);
    await storage.saveExpenses([expense, expense]);
    expect(await storage.loadExpenses(), isNull);
  });

  test('first launch waits for setup without writing defaults', () async {
    final storage = StorageService();
    final state = await AppState.load(storage);
    expect(state.hasProfile, isFalse);
    expect(state.expenses, isEmpty);
    expect(await storage.loadProfile(), isNull);
    expect(await storage.loadExpenses(), isNull);
    state.dispose();
  });

  test('invalid profile cannot carry expenses into setup', () async {
    final storage = StorageService();
    await storage.saveAll(
      const UserProfile(name: 'A', homeCurrency: 'JOD', monthlyBudget: 500),
      [expense],
      rates,
    );
    final state = await AppState.load(storage);
    expect(state.hasProfile, isFalse);
    expect(state.expenses, isEmpty);
    expect(await state.completeSetup(profile), isTrue);
    expect(await storage.loadExpenses(), isEmpty);
    state.dispose();
  });

  test(
    'add, remove, restore, profile changes and ordered saves persist',
    () async {
      final storage = StorageService();
      await storage.saveProfile(profile);
      final state = await AppState.load(storage);
      state.addExpense(expense);
      await state.pendingSave;
      expect((await storage.loadExpenses())!.single.id, 'hotel');
      final removed = state.removeExpense('hotel')!;
      await state.pendingSave;
      expect(await storage.loadExpenses(), isEmpty);
      state.restoreExpense(removed.expense, removed.index);
      state.updateProfile(
        const UserProfile(
          name: 'Omar',
          homeCurrency: 'JOD',
          monthlyBudget: 800,
        ),
      );
      await state.pendingSave;
      final restarted = await AppState.load(StorageService());
      expect(restarted.userProfile.name, 'Omar');
      expect(restarted.expenses.single.convertedAmount, 41.71);
      restarted.dispose();
      state.clearExpenses();
      state.addExpense(expense);
      state.clearExpenses();
      await state.pendingSave;
      expect(await storage.loadExpenses(), isEmpty);
      state.dispose();
    },
  );

  test('rates persist and remain older after an offline restart and failed refresh', () async {
    await StorageService().saveProfile(profile);
    final service = PendingRates();
    final state = await AppState.load(StorageService(), ratesService: service);
    final request = state.loadRates();
    await state.loadRates();
    expect(service.calls, 1);
    service.response.complete(rates);
    await request;
    expect((await StorageService().loadRates())!.toJson(), rates.toJson());
    state.dispose();
    final offline = await AppState.load(
      StorageService(),
      ratesService: OfflineRates(),
    );
    expect(offline.ratesStatus, RatesStatus.stale);
    expect(offline.rates!.toJson(), rates.toJson());
    await offline.loadRates();
    expect(offline.ratesStatus, RatesStatus.error);
    expect(offline.rates!.toJson(), rates.toJson());
    expect((await StorageService().loadRates())!.toJson(), rates.toJson());
    offline.dispose();
  });

  test('storage failure does not crash and exposes a warning', () async {
    final state = AppState(
      storageService: FailedStorage(),
      initialProfile: profile,
    );
    state.clearExpenses();
    await state.pendingSave;
    expect(state.storageError, 'Changes could not be saved on this device.');
    state.dispose();
  });
}

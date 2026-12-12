import 'dart:async';

import 'package:currencywise/main.dart';
import 'package:currencywise/models/exchange_rates.dart';
import 'package:currencywise/models/expense.dart';
import 'package:currencywise/models/user_profile.dart';
import 'package:currencywise/screens/dashboard_screen.dart';
import 'package:currencywise/screens/setup_screen.dart';
import 'package:currencywise/services/rates_service.dart';
import 'package:currencywise/services/storage_service.dart';
import 'package:currencywise/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OfflineRates extends RatesService {
  int requests = 0;

  @override
  Future<ExchangeRates> fetchRates(String base) async {
    requests++;
    throw Exception('Offline');
  }
}

class SlowStorage extends StorageService {
  final firstSave = Completer<bool>();
  int attempts = 0;

  @override
  Future<bool> saveAll(
    UserProfile profile,
    List<Expense> expenses,
    ExchangeRates? rates,
  ) {
    attempts++;
    if (attempts == 1) return firstSave.future;
    return super.saveAll(profile, expenses, rates);
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('setup validates, saves in JOD and runs only once', (
    tester,
  ) async {
    final storage = StorageService();
    final rates = OfflineRates();
    final state = await AppState.load(storage, ratesService: rates);
    await tester.pumpWidget(CurrencyWiseApp(appState: state));
    await tester.pumpAndSettle();
    expect(find.byType(SetupScreen), findsOneWidget);
    expect(find.byType(DashboardScreen, skipOffstage: false), findsNothing);
    expect(rates.requests, 0);
    expect(Navigator.canPop(tester.element(find.byType(SetupScreen))), isFalse);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.first, ' A ');
    await tester.enterText(fields.last, '0');
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your name.'), findsOneWidget);
    expect(find.text('Budget must be greater than 0.'), findsOneWidget);
    expect(await storage.loadProfile(), isNull);

    await tester.enterText(fields.first, '  Lina  ');
    await tester.enterText(fields.last, '420.75');
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('Profile saved'), findsOneWidget);
    expect(find.text('Hello, Lina'), findsOneWidget);
    expect(
      Navigator.canPop(tester.element(find.byType(DashboardScreen))),
      isFalse,
    );
    final saved = await storage.loadProfile();
    expect(saved!.name, 'Lina');
    expect(saved.monthlyBudget, 420.75);
    expect(saved.homeCurrency, 'JOD');
    expect(await storage.loadExpenses(), isEmpty);

    await tester.pumpWidget(const SizedBox.shrink());
    final restarted = await AppState.load(storage, ratesService: rates);
    await tester.pumpWidget(CurrencyWiseApp(appState: restarted));
    await tester.pumpAndSettle();
    expect(find.text('Hello, Lina'), findsOneWidget);
    expect(find.byType(SetupScreen), findsNothing);
  });

  testWidgets('a failed save stays on setup and allows a retry', (
    tester,
  ) async {
    final storage = SlowStorage();
    final state = await AppState.load(storage, ratesService: OfflineRates());
    await tester.pumpWidget(CurrencyWiseApp(appState: state));
    await tester.enterText(find.byType(TextFormField).first, 'Noor');
    await tester.enterText(find.byType(TextFormField).last, '650');
    await tester.tap(find.text('Get Started'));
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(storage.attempts, 1);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );

    storage.firstSave.complete(false);
    await tester.pumpAndSettle();
    expect(state.hasProfile, isFalse);
    expect(await storage.loadProfile(), isNull);
    expect(
      find.text('Changes could not be saved on this device.'),
      findsOneWidget,
    );
    expect(find.byType(SetupScreen), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(storage.attempts, 2);
    expect(state.storageError, isNull);
    expect(find.text('Hello, Noor'), findsOneWidget);
  });
}

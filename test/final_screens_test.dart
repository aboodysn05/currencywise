import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:currencywise/models/exchange_rates.dart';
import 'package:currencywise/screens/about_screen.dart';
import 'package:currencywise/screens/converter_screen.dart';
import 'package:currencywise/screens/settings_screen.dart';
import 'package:currencywise/screens/dashboard_screen.dart';
import 'package:currencywise/screens/expense_list_screen.dart';
import 'package:currencywise/services/rates_service.dart';
import 'package:currencywise/state/app_state.dart';

import 'sample_state.dart';

class ScreenRatesService extends RatesService {
  bool fail = false;
  Completer<ExchangeRates>? pending;
  ExchangeRates get sample => ExchangeRates(
    baseCode: 'USD',
    rates: {'USD': 1, 'JOD': 0.709, 'EUR': 0.85, 'GBP': 0.75, 'SAR': 3.75},
    lastUpdated: DateTime.now(),
  );
  @override
  Future<ExchangeRates> fetchRates(String base) async {
    if (pending != null) return pending!.future;
    if (fail) throw Exception('Offline');
    return sample;
  }
}

Widget screens(AppState state, String initial) {
  return MaterialApp(
    initialRoute: initial,
    routes: {
      '/': (_) => DashboardScreen(appState: state),
      '/converter': (_) => ConverterScreen(appState: state),
      '/settings': (_) => SettingsScreen(appState: state),
      '/about': (_) => AboutScreen(appState: state),
      '/expenses': (_) => ExpenseListScreen(appState: state),
    },
  );
}

void main() {
  testWidgets('converter swaps, updates live and saves no expenses', (
    tester,
  ) async {
    final service = ScreenRatesService();
    final state = sampleState(ratesService: service);
    await state.loadRates();
    addTearDown(state.dispose);
    await tester.pumpWidget(screens(state, '/converter'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '100');
    await tester.pumpAndSettle();
    expect(find.text('141.04 USD'), findsOneWidget);
    await tester.tap(find.byTooltip('Swap currencies'));
    await tester.pumpAndSettle();
    expect(find.text('70.90 JOD'), findsOneWidget);
    expect(find.text('1 USD = 0.709 JOD'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '-1');
    await tester.pumpAndSettle();
    expect(find.text('Enter an amount greater than 0.'), findsOneWidget);
    expect(find.text('70.90 JOD'), findsNothing);
    expect(state.expenses.length, 8);
  });

  testWidgets('converter loading, failure, retry and older rates are visible', (
    tester,
  ) async {
    final service = ScreenRatesService()..pending = Completer<ExchangeRates>();
    final state = sampleState(ratesService: service);
    addTearDown(state.dispose);
    await tester.pumpWidget(
      MaterialApp(home: ConverterScreen(appState: state)),
    );
    await tester.pump();
    expect(find.text('Loading exchange rates...'), findsOneWidget);
    service.pending!.completeError(Exception('Offline'));
    service.pending = null;
    await tester.pumpAndSettle();
    expect(
      find.text("Couldn't load rates. Check your connection."),
      findsOneWidget,
    );
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '100');
    await tester.pumpAndSettle();
    service.fail = true;
    await state.loadRates();
    await tester.pumpAndSettle();
    expect(find.textContaining('(older rates)'), findsOneWidget);
    expect(find.text('141.04 USD'), findsOneWidget);
  });

  testWidgets('saving budget and name updates Dashboard and drawer', (
    tester,
  ) async {
    final state = sampleState(ratesService: ScreenRatesService());
    addTearDown(state.dispose);
    await tester.pumpWidget(screens(state, '/settings'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('Name')), ' Omar ');
    await tester.enterText(
      find.byKey(const ValueKey('Monthly budget')),
      '1000',
    );
    await tester.ensureVisible(find.text('Save settings'));
    await tester.tap(find.text('Save settings'));
    await tester.pumpAndSettle();
    expect(find.text('Hello, Omar'), findsOneWidget);
    expect(find.text('41.3% of budget'), findsOneWidget);
    expect(find.text('Settings saved'), findsOneWidget);
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    expect(find.text('Omar'), findsOneWidget);
  });

  testWidgets('home currency changes amounts shown in the expense list', (
    tester,
  ) async {
    final state = sampleState(ratesService: ScreenRatesService());
    addTearDown(state.dispose);
    await tester.pumpWidget(screens(state, '/settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('USD').last);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Existing expenses will be recalculated with the latest rates.',
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Save settings'));
    await tester.ensureVisible(find.text('Save settings'));
    await tester.tap(find.text('Save settings'));
    await tester.pumpAndSettle();
    expect(state.userProfile.homeCurrency, 'USD');
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Expense List'));
    await tester.pumpAndSettle();
    expect(find.text('141.04 USD'), findsOneWidget);
    expect(find.textContaining('USD total'), findsOneWidget);
  });

  testWidgets('offline settings disables currency but allows a budget save', (
    tester,
  ) async {
    final service = ScreenRatesService()..fail = true;
    final state = sampleState(ratesService: service);
    addTearDown(state.dispose);
    await tester.pumpWidget(screens(state, '/settings'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<DropdownButtonFormField<String>>(
            find.byType(DropdownButtonFormField<String>),
          )
          .onChanged,
      isNull,
    );
    expect(
      find.text('Connect to the internet to change the home currency'),
      findsOneWidget,
    );
    await tester.enterText(find.byKey(const ValueKey('Monthly budget')), '800');
    await tester.ensureVisible(find.text('Save settings'));
    await tester.tap(find.text('Save settings'));
    await tester.pumpAndSettle();
    expect(state.userProfile.monthlyBudget, 800);
  });

  testWidgets('clear requires confirmation and empties all expenses', (
    tester,
  ) async {
    final state = sampleState(ratesService: ScreenRatesService());
    addTearDown(state.dispose);
    await tester.pumpWidget(screens(state, '/settings'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Clear all expenses'));
    await tester.tap(find.text('Clear all expenses'));
    await tester.pumpAndSettle();
    expect(find.text('This cannot be undone.'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(state.expenses.length, 8);
    await tester.tap(find.text('Clear all expenses'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(state.expenses, isEmpty);
    expect(find.text('All expenses cleared'), findsOneWidget);
  });

  testWidgets(
    'remaining drawer destinations work and current item is not stacked',
    (tester) async {
      final state = sampleState(ratesService: ScreenRatesService());
      addTearDown(state.dispose);
      await tester.pumpWidget(screens(state, '/'));
      await tester.pumpAndSettle();
      for (final label in [
        'Currency Converter',
        'Budget Settings',
        'About',
        'About',
        'Dashboard',
      ]) {
        await tester.tap(find.byTooltip('Open navigation menu'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(ListTile, label));
        await tester.pumpAndSettle();
        expect(find.text('Coming soon'), findsNothing);
        if (label == 'About') {
          expect(find.text('Version 1.0'), findsOneWidget);
          expect(
            find.text('Exchange rates by exchangerate-api.com'),
            findsOneWidget,
          );
        }
      }
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(
        Navigator.of(tester.element(find.text('Hello, Abdullah'))).canPop(),
        isFalse,
      );
    },
  );
}

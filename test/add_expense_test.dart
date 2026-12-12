import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:currencywise/models/exchange_rates.dart';
import 'package:currencywise/screens/add_expense_screen.dart';
import 'package:currencywise/screens/dashboard_screen.dart';
import 'package:currencywise/services/rates_service.dart';
import 'package:currencywise/state/app_state.dart';
import 'package:currencywise/utils/constants.dart';

import 'sample_state.dart';

class TestRatesService extends RatesService {
  bool fail = false;

  @override
  Future<ExchangeRates> fetchRates(String base) async {
    if (fail) throw Exception('Offline');
    return ExchangeRates(
      baseCode: base,
      rates: {'EUR': 0.85, 'JOD': 0.709, 'CAD': 1.4},
      lastUpdated: DateTime.now(),
    );
  }
}

Widget testApp(AppState state) {
  return MaterialApp(
    routes: {
      '/': (_) => DashboardScreen(appState: state),
      '/add': (_) => AddExpenseScreen(appState: state),
    },
  );
}

Future<void> enterHotel(WidgetTester tester) async {
  await tester.enterText(find.byKey(const ValueKey('Title')), ' Hotel ');
  await tester.enterText(find.byKey(const ValueKey('Amount')), '50');
  await tester.tap(find.byType(DropdownButtonFormField<String>));
  await tester.pumpAndSettle();
  await tester.tap(find.text('EUR').last);
  await tester.pumpAndSettle();
  expect(find.text('≈ 41.71 JOD'), findsOneWidget);
  await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Travel'));
  await tester.tap(find.widgetWithText(ChoiceChip, 'Travel'));
  await tester.ensureVisible(find.widgetWithText(FilledButton, 'Save'));
  await tester.tap(find.widgetWithText(FilledButton, 'Save'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('FAB saves Hotel and updates Dashboard totals and progress', (
    tester,
  ) async {
    final state = sampleState(ratesService: TestRatesService());
    addTearDown(state.dispose);
    await tester.pumpWidget(testApp(state));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await enterHotel(tester);
    expect(find.text('Expense added'), findsOneWidget);
    expect(find.text('454.51 JOD'), findsOneWidget);
    expect(find.text('45.49 JOD'), findsOneWidget);
    expect(find.text('90.9% of budget'), findsOneWidget);
    expect(state.expenses.length, 9);
    final expense = state.expenses.last;
    expect(expense.title, 'Hotel');
    expect(expense.category, 'Travel');
    expect(expense.currency, 'EUR');
    expect(expense.rateUsed, closeTo(0.709 / 0.85, 0.000000001));
    expect(expense.convertedAmount, 41.71);
    expect(state.expenses.map((e) => e.id).toSet().length, 9);
    expect(tester.takeException(), isNull);
  });

  testWidgets('drawer opens form; Cancel and back do not add expenses', (
    tester,
  ) async {
    final state = sampleState(ratesService: TestRatesService());
    addTearDown(state.dispose);
    await tester.pumpWidget(testApp(state));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Expense'));
    await tester.pumpAndSettle();
    expect(find.byType(AddExpenseScreen), findsOneWidget);
    await tester.ensureVisible(find.text('Cancel'));
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(state.expenses.length, 8);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(state.expenses.length, 8);
  });

  testWidgets('invalid form stays open with inline errors', (tester) async {
    final state = sampleState(ratesService: TestRatesService());
    addTearDown(state.dispose);
    await tester.pumpWidget(testApp(state));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      find.text('Please enter a title (2-40 characters).'),
      findsOneWidget,
    );
    expect(find.text('Enter a valid amount greater than 0.'), findsOneWidget);
    expect(find.text('Please choose a category.'), findsOneWidget);
    expect(find.byType(AddExpenseScreen), findsOneWidget);
    expect(state.expenses.length, 8);
  });

  testWidgets(
    'no rates disables saving; Retry enables it; old rates still work',
    (tester) async {
      final service = TestRatesService()..fail = true;
      final state = sampleState(ratesService: service);
      addTearDown(state.dispose);
      await tester.pumpWidget(
        MaterialApp(home: AddExpenseScreen(appState: state)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Exchange rates unavailable'), findsOneWidget);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      service.fail = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNotNull,
      );
      service.fail = true;
      await state.loadRates();
      await tester.pumpAndSettle();
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNotNull,
      );
      expect(find.textContaining('≈'), findsNothing);
    },
  );

  testWidgets('form scrolls on a narrow screen with keyboard space reserved', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = FakeViewPadding(bottom: 280);
    addTearDown(tester.view.reset);
    final state = sampleState(ratesService: TestRatesService());
    addTearDown(state.dispose);
    await tester.pumpWidget(testApp(state));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  test(
    'currency list falls back, then puts available main currencies first',
    () async {
      final state = sampleState(ratesService: TestRatesService());
      addTearDown(state.dispose);
      expect(state.currencies, currencyCodes);
      await state.loadRates();
      expect(state.currencies, ['JOD', 'EUR', 'CAD']);
    },
  );
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:currencywise/screens/expense_details_screen.dart';
import 'package:currencywise/screens/expense_list_screen.dart';
import 'package:currencywise/screens/add_expense_screen.dart';
import 'package:currencywise/state/app_state.dart';
import 'package:currencywise/widgets/expense_tile.dart';
import 'package:currencywise/widgets/category_filter_chips.dart';
import 'package:currencywise/models/exchange_rates.dart';

import 'sample_state.dart';

Widget listApp(AppState state) {
  return MaterialApp(
    home: ExpenseListScreen(appState: state),
    routes: {
      '/details': (_) => const ExpenseDetailsScreen(homeCurrency: 'JOD'),
      '/add': (_) => AddExpenseScreen(appState: state),
    },
  );
}

void main() {
  testWidgets('filter, open details, cancel deletion, then delete and Undo', (
    tester,
  ) async {
    final state = sampleState();
    addTearDown(state.dispose);
    await tester.pumpWidget(listApp(state));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Food'));
    await tester.pumpAndSettle();
    expect(find.text('2 expenses, 58.80 JOD total'), findsOneWidget);
    await tester.tap(find.text('Lunch'));
    await tester.pumpAndSettle();
    expect(find.text('Expense Details'), findsOneWidget);
    expect(find.text('1 JOD = 1.000 JOD'), findsOneWidget);
    await tester.ensureVisible(find.widgetWithText(OutlinedButton, 'Delete'));
    await tester.tap(find.widgetWithText(OutlinedButton, 'Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(state.expenses.length, 8);
    await tester.ensureVisible(find.widgetWithText(OutlinedButton, 'Delete'));
    await tester.tap(find.widgetWithText(OutlinedButton, 'Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Expense deleted'), findsOneWidget);
    expect(state.expenses.length, 7);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(state.expenses.length, 8);
    expect(find.text('Lunch'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('swipe deletes and Undo restores original position', (
    tester,
  ) async {
    final state = sampleState();
    addTearDown(state.dispose);
    final before = state.expenses.toList();
    await tester.pumpWidget(listApp(state));
    await tester.drag(find.byType(Dismissible).first, const Offset(-900, 0));
    await tester.pumpAndSettle();
    expect(state.expenses.length, 7);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(state.expenses, before);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty filtered list can open Add Expense', (tester) async {
    final state = sampleState();
    state.rates = ExchangeRates(
      baseCode: 'JOD',
      rates: {'JOD': 1},
      lastUpdated: DateTime.now(),
    );
    addTearDown(state.dispose);
    await tester.pumpWidget(listApp(state));
    final filterScroll = find.descendant(
      of: find.byType(CategoryFilterChips),
      matching: find.byType(SingleChildScrollView),
    );
    await tester.drag(filterScroll, const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Entertainment'));
    await tester.pumpAndSettle();
    expect(find.text('No expenses yet'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Add expense'));
    await tester.pumpAndSettle();
    expect(find.byType(AddExpenseScreen), findsOneWidget);
  });

  testWidgets('saved expense appears at the top of the list', (tester) async {
    final state = sampleState();
    state.rates = ExchangeRates(
      baseCode: 'JOD',
      rates: {'JOD': 1},
      lastUpdated: DateTime.now(),
    );
    addTearDown(state.dispose);
    await tester.pumpWidget(listApp(state));
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('Title')), 'New lunch');
    await tester.enterText(find.byKey(const ValueKey('Amount')), '10');
    await tester.tap(find.widgetWithText(ChoiceChip, 'Food'));
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<ExpenseTile>(find.byType(ExpenseTile).first).expense.title,
      'New lunch',
    );
    expect(find.text('9 expenses, 422.80 JOD total'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('missing or wrong detail arguments show a friendly message', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          settings: const RouteSettings(arguments: 'wrong type'),
          builder: (_) => const ExpenseDetailsScreen(homeCurrency: 'JOD'),
        ),
      ),
    );
    expect(find.text('Expense not found'), findsOneWidget);
    await tester.pumpWidget(
      const MaterialApp(home: ExpenseDetailsScreen(homeCurrency: 'JOD')),
    );
    expect(find.text('Expense not found'), findsOneWidget);
  });
}

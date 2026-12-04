import 'package:flutter_test/flutter_test.dart';
import 'package:currencywise/models/expense.dart';
import 'package:currencywise/state/app_state.dart';
import 'package:currencywise/utils/date_format.dart';

void main() {
  late AppState state;
  setUp(() => state = AppState());
  tearDown(() => state.dispose());

  test('remove and restore preserve the original index and notify', () {
    final original = List<Expense>.from(state.expenses);
    int notifications = 0;
    state.addListener(() => notifications++);
    final removed = state.removeExpense(original[2].id)!;
    expect(removed.expense, same(original[2]));
    expect(removed.index, 2);
    expect(state.expenses.length, original.length - 1);
    state.restoreExpense(removed.expense, removed.index);
    expect(state.expenses, original);
    expect(notifications, 2);
    expect(state.removeExpense('missing'), isNull);
    expect(notifications, 2);
  });

  test('restore clamps indices and does not duplicate an expense', () {
    final removed = state.removeExpense(state.expenses.first.id)!;
    state.restoreExpense(removed.expense, 999);
    expect(state.expenses.last, removed.expense);
    state.restoreExpense(removed.expense, 0);
    expect(state.expenses.length, 8);
    state.removeExpense(removed.expense.id);
    state.restoreExpense(removed.expense, -10);
    expect(state.expenses.first, removed.expense);
  });

  test('category filtering returns only matches; null returns all', () {
    final food = state.expensesForCategory('Food');
    expect(food.length, 2);
    expect(food.every((expense) => expense.category == 'Food'), isTrue);
    expect(state.expensesForCategory(null).length, 8);
    expect(state.expensesForCategory('Entertainment'), isEmpty);
  });

  test('totalFor sums converted amounts, including an empty list', () {
    expect(state.totalFor(state.expenses), closeTo(412.80, 0.000001));
    expect(
      state.totalFor(state.expensesForCategory('Food')),
      closeTo(58.80, 0.000001),
    );
    expect(state.totalFor([]), 0);
  });

  test(
    'newest sort keeps storage order and puts new same-day expense first',
    () {
      final original = List<Expense>.from(state.expenses);
      final added = Expense(
        id: 'new',
        title: 'Hotel',
        amount: 50,
        currency: 'EUR',
        category: 'Travel',
        date: original.first.date,
        rateUsed: 0.8342,
        convertedAmount: 41.71,
      );
      state.addExpense(added);
      expect(state.expensesSortedNewestFirst.first, added);
      expect(state.expenses.take(8), original);
      final older = Expense(
        id: 'old',
        title: 'Old expense',
        amount: 1,
        currency: 'JOD',
        category: 'Other',
        date: DateTime(2000),
        rateUsed: 1,
        convertedAmount: 1,
      );
      state.addExpense(older);
      expect(state.expensesSortedNewestFirst.last, older);
    },
  );

  test('date formatter pads the day and uses month names', () {
    expect(formatDate(DateTime(2026, 12, 4)), '04 Dec 2026');
    expect(formatDate(DateTime(2025, 1, 15)), '15 Jan 2025');
  });
}

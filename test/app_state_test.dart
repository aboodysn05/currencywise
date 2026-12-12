import 'package:flutter_test/flutter_test.dart';
import 'package:currencywise/models/expense.dart';
import 'package:currencywise/models/exchange_rates.dart';
import 'package:currencywise/models/user_profile.dart';
import 'package:currencywise/state/app_state.dart';
import 'package:currencywise/utils/date_format.dart';

import 'sample_state.dart';

void main() {
  late AppState state;
  setUp(() => state = sampleState());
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
  test('changing home currency recalculates from original amounts', () {
    state.rates = ExchangeRates(
      baseCode: 'USD',
      rates: {'USD': 1, 'JOD': 0.709, 'EUR': 0.85, 'GBP': 0.75, 'SAR': 3.75},
      lastUpdated: DateTime.now(),
    );
    final originals = state.expenses.toList();
    state.updateProfile(
      const UserProfile(
        name: 'Abdullah',
        homeCurrency: 'USD',
        monthlyBudget: 800,
      ),
    );
    for (int i = 0; i < originals.length; i++) {
      final original = originals[i];
      final updated = state.expenses[i];
      expect(
        updated.convertedAmount,
        closeTo(
          original.amount / state.rates!.rates[original.currency]!,
          0.000000001,
        ),
      );
      expect(
        updated.rateUsed,
        closeTo(1 / state.rates!.rates[original.currency]!, 0.000000001),
      );
      expect(updated.id, original.id);
      expect(updated.currency, original.currency);
      expect(updated.amount, original.amount);
    }
    // Changing back still starts from the original amount, not the USD total.
    state.updateProfile(
      const UserProfile(
        name: 'Abdullah',
        homeCurrency: 'JOD',
        monthlyBudget: 500,
      ),
    );
    expect(
      state.expenses.first.convertedAmount,
      closeTo(100 * 0.709, 0.000000001),
    );
  });
  test('name and budget changes preserve expense objects without rates', () {
    final original = state.expenses.toList();
    state.updateProfile(
      const UserProfile(name: 'Omar', homeCurrency: 'JOD', monthlyBudget: 1000),
    );
    expect(state.userProfile.name, 'Omar');
    expect(state.percentSpent, closeTo(41.28, 0.000001));
    for (int i = 0; i < original.length; i++) {
      expect(state.expenses[i], same(original[i]));
    }
  });
  test('missing rates leave both profile and expenses unchanged', () {
    final original = state.expenses.toList();
    final profile = state.userProfile;
    const changed = UserProfile(
      name: 'Omar',
      homeCurrency: 'USD',
      monthlyBudget: 800,
    );
    expect(state.canChangeHomeCurrency, isFalse);
    expect(() => state.updateProfile(changed), throwsException);
    expect(state.userProfile, same(profile));
    state.rates = ExchangeRates(
      baseCode: 'USD',
      rates: {'USD': 1, 'JOD': 0.709},
      lastUpdated: DateTime.now(),
    );
    expect(state.canChangeHomeCurrency, isTrue);
    // USD and JOD expenses can convert, but the later EUR expense cannot.
    expect(() => state.updateProfile(changed), throwsException);
    expect(state.userProfile, same(profile));
    expect(state.expenses, original);
  });
  test('monthly totals and status include the exact 75% and 100% limits', () {
    state.clearExpenses();
    state.updateProfile(
      const UserProfile(name: 'Omar', homeCurrency: 'JOD', monthlyBudget: 100),
    );
    final now = DateTime.now();
    void spend(String id, double amount, DateTime date) {
      state.addExpense(
        Expense(
          id: id,
          title: 'Lunch',
          amount: amount,
          currency: 'JOD',
          category: 'Food',
          date: date,
          rateUsed: 1,
          convertedAmount: amount,
        ),
      );
    }

    spend('previous', 200, DateTime(now.year, now.month - 1));
    spend('first', 74, now);
    expect(state.budgetStatus.label, 'On track');
    spend('second', 1, now);
    expect(state.budgetStatus.label, 'Near limit');
    spend('third', 25, now);
    expect(state.remaining, 0);
    expect(state.budgetStatus.label, 'Near limit');
    spend('fourth', 1, now);
    expect(state.totalSpent, 101);
    expect(state.spentByCategory, {'Food': 101});
    expect(state.budgetStatus.label, 'Over budget');
  });

  test('clearExpenses empties the list and notifies listeners', () {
    int notifications = 0;
    state.addListener(() => notifications++);
    state.clearExpenses();
    expect(state.expenses, isEmpty);
    expect(state.totalSpent, 0);
    expect(notifications, 1);
  });
}

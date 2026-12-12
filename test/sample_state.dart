import 'package:currencywise/models/expense.dart';
import 'package:currencywise/models/user_profile.dart';
import 'package:currencywise/services/rates_service.dart';
import 'package:currencywise/state/app_state.dart';

AppState sampleState({RatesService? ratesService}) {
  return AppState(
    ratesService: ratesService,
    initialProfile: const UserProfile(
      name: 'Abdullah',
      homeCurrency: 'JOD',
      monthlyBudget: 500,
    ),
    initialExpenses: _sampleExpenses(),
  );
}

List<Expense> _sampleExpenses() {
  final now = DateTime.now();
  // Use today's month so the demo stays useful throughout the year.
  final date = DateTime(now.year, now.month, now.day);
  return [
    Expense(
      id: '1',
      title: 'Course books',
      amount: 100,
      currency: 'USD',
      category: 'Education',
      date: date,
      rateUsed: 0.709,
      convertedAmount: 70.90,
    ),
    Expense(
      id: '2',
      title: 'Tuition materials',
      amount: 49.10,
      currency: 'JOD',
      category: 'Education',
      date: date,
      rateUsed: 1,
      convertedAmount: 49.10,
    ),
    Expense(
      id: '3',
      title: 'Train tickets',
      amount: 80,
      currency: 'EUR',
      category: 'Travel',
      date: date,
      rateUsed: 0.80,
      convertedAmount: 64,
    ),
    Expense(
      id: '4',
      title: 'Taxi',
      amount: 16,
      currency: 'JOD',
      category: 'Travel',
      date: date,
      rateUsed: 1,
      convertedAmount: 16,
    ),
    Expense(
      id: '5',
      title: 'Clothes',
      amount: 60,
      currency: 'GBP',
      category: 'Shopping',
      date: date,
      rateUsed: 0.90,
      convertedAmount: 54,
    ),
    Expense(
      id: '6',
      title: 'Groceries',
      amount: 200,
      currency: 'SAR',
      category: 'Food',
      date: date,
      rateUsed: 0.189,
      convertedAmount: 37.80,
    ),
    Expense(
      id: '7',
      title: 'Lunch',
      amount: 21,
      currency: 'JOD',
      category: 'Food',
      date: date,
      rateUsed: 1,
      convertedAmount: 21,
    ),
    Expense(
      id: '8',
      title: 'Electricity and internet',
      amount: 100,
      currency: 'JOD',
      category: 'Bills',
      date: date,
      rateUsed: 1,
      convertedAmount: 100,
    ),
  ];
}

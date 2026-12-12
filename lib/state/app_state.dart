import 'package:material_ui/material_ui.dart';

import '../models/exchange_rates.dart';
import '../models/expense.dart';
import '../models/user_profile.dart';
import '../services/rates_service.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';
import '../utils/currency_converter.dart';

enum RatesStatus { loading, success, error, stale }

class BudgetStatus {
  const BudgetStatus(this.label, this.color);

  final String label;
  final Color color;
}

class RemovedExpense {
  const RemovedExpense(this.expense, this.index);

  final Expense expense;
  final int index;
}

class AppState extends ChangeNotifier {
  AppState({
    RatesService? ratesService,
    this.storageService,
    UserProfile? initialProfile,
    List<Expense>? initialExpenses,
    ExchangeRates? initialRates,
    bool seedSamples = seedSampleData,
  }) : _ratesService = ratesService ?? RatesService(),
       userProfile =
           initialProfile ??
           const UserProfile(
             name: 'Abdullah',
             homeCurrency: 'JOD',
             monthlyBudget: 500,
           ),
       expenses = List<Expense>.from(
         initialExpenses ?? (seedSamples ? _sampleExpenses() : <Expense>[]),
       ),
       rates = initialRates,
       ratesStatus = initialRates == null
           ? RatesStatus.loading
           : RatesStatus.stale;

  static Future<AppState> load(
    StorageService storage, {
    RatesService? ratesService,
    bool seedSamples = seedSampleData,
  }) async {
    final hasData = await storage.hasStoredData();
    final profile = await storage.loadProfile();
    final savedExpenses = await storage.loadExpenses();
    final savedRates = await storage.loadRates();
    final state = AppState(
      storageService: storage,
      ratesService: ratesService,
      initialProfile: profile,
      // A corrupt profile means the currency of saved totals is unknown.
      initialExpenses: hasData
          ? (profile == null ? [] : savedExpenses ?? [])
          : null,
      initialRates: savedRates,
      seedSamples: !hasData && seedSamples,
    );
    await state.save();
    return state;
  }

  final RatesService _ratesService;
  final StorageService? storageService;
  UserProfile userProfile;
  final List<Expense> expenses;
  RatesStatus ratesStatus;
  ExchangeRates? rates;
  String? storageError;
  Future<void> _pendingSave = Future<void>.value();

  Future<void> get pendingSave => _pendingSave;

  Future<void> save() {
    final storage = storageService;
    if (storage == null) return _pendingSave;
    final savedProfile = userProfile;
    final savedExpenses = List<Expense>.from(expenses);
    final savedRates = rates;
    // Queue writes in order: a slow older save must not overwrite a deletion.
    _pendingSave = _pendingSave.then((_) async {
      bool success;
      try {
        success = await storage.saveAll(
          savedProfile,
          savedExpenses,
          savedRates,
        );
      } catch (_) {
        success = false;
      }
      final error = success
          ? null
          : 'Changes could not be saved on this device.';
      if (!_disposed && storageError != error) {
        storageError = error;
        notifyListeners();
      }
    });
    return _pendingSave;
  }

  bool _requestInProgress = false;
  bool _disposed = false;

  bool get canChangeHomeCurrency => rates != null;

  void updateProfile(UserProfile newProfile) {
    if (newProfile.homeCurrency != userProfile.homeCurrency) {
      final loadedRates = rates;
      if (loadedRates == null) {
        throw Exception(
          'Load exchange rates before changing the home currency.',
        );
      }
      final values = loadedRates.rates;
      final homeRate = values[newProfile.homeCurrency];
      if (homeRate == null || homeRate <= 0 || !homeRate.isFinite) {
        throw Exception(
          'Exchange rates are unavailable for the new home currency.',
        );
      }
      final recalculated = <Expense>[];
      double recalculatedTotal = 0;
      // Prepare every replacement first, so a missing rate changes nothing.
      for (final expense in expenses) {
        final sourceRate = values[expense.currency];
        if (sourceRate == null || sourceRate <= 0 || !sourceRate.isFinite) {
          throw Exception(
            'Exchange rates are unavailable for ${expense.currency}.',
          );
        }
        final converted = convert(
          expense.amount,
          expense.currency,
          newProfile.homeCurrency,
          values,
        );
        recalculatedTotal += converted;
        if (!converted.isFinite || !recalculatedTotal.isFinite) {
          throw Exception('The converted amount is too large.');
        }
        recalculated.add(
          Expense(
            id: expense.id,
            title: expense.title,
            amount: expense.amount,
            currency: expense.currency,
            category: expense.category,
            date: expense.date,
            rateUsed: convert(
              1,
              expense.currency,
              newProfile.homeCurrency,
              values,
            ),
            convertedAmount: converted,
          ),
        );
      }
      expenses.clear();
      expenses.addAll(recalculated);
    }
    userProfile = newProfile;
    save();
    notifyListeners();
  }

  void clearExpenses() {
    expenses.clear();
    save();
    notifyListeners();
  }

  void _checkExpenseTotal(Expense expense) {
    if (!expense.amount.isFinite ||
        expense.amount <= 0 ||
        !expense.rateUsed.isFinite ||
        expense.rateUsed <= 0 ||
        !expense.convertedAmount.isFinite ||
        expense.convertedAmount < 0 ||
        !(totalFor(expenses) + expense.convertedAmount).isFinite) {
      throw ArgumentError(
        'The expense or total is outside the supported numeric range.',
      );
    }
  }

  void addExpense(Expense expense) {
    _checkExpenseTotal(expense);
    expenses.add(expense);
    save();
    notifyListeners();
  }

  RemovedExpense? removeExpense(String id) {
    final index = expenses.indexWhere((expense) => expense.id == id);
    if (index == -1) return null;
    final expense = expenses.removeAt(index);
    save();
    notifyListeners();
    return RemovedExpense(expense, index);
  }

  void restoreExpense(Expense expense, int index) {
    // Avoid duplicate IDs if an Undo callback is accidentally repeated.
    if (expenses.any((item) => item.id == expense.id)) return;
    _checkExpenseTotal(expense);
    expenses.insert(index.clamp(0, expenses.length), expense);
    save();
    notifyListeners();
  }

  List<Expense> get expensesSortedNewestFirst {
    final sorted = List<Expense>.from(expenses);
    sorted.sort((a, b) {
      final dateOrder = b.date.compareTo(a.date);
      if (dateOrder != 0) return dateOrder;
      // Most dates have no time. Put the last-added item first on the same day.
      return expenses.indexOf(b).compareTo(expenses.indexOf(a));
    });
    return sorted;
  }

  List<Expense> expensesForCategory(String? category) {
    final sorted = expensesSortedNewestFirst;
    if (category == null) return sorted;
    return sorted.where((expense) => expense.category == category).toList();
  }

  double totalFor(List<Expense> items) {
    double total = 0;
    for (final expense in items) {
      total += expense.convertedAmount;
    }
    return total;
  }

  List<String> get currencies {
    final loadedRates = rates;
    if (loadedRates == null) return List<String>.from(currencyCodes);
    final result = <String>[];
    for (final code in currencyCodes) {
      if (loadedRates.rates.containsKey(code)) result.add(code);
    }
    final others = loadedRates.rates.keys.toList()..sort();
    for (final code in others) {
      if (!result.contains(code)) result.add(code);
    }
    return result;
  }

  Future<void> loadRates() async {
    // Ignore repeated taps while a request is already running.
    if (_requestInProgress || _disposed) return;
    _requestInProgress = true;
    ratesStatus = RatesStatus.loading;
    notifyListeners();
    try {
      final updatedRates = await _ratesService.fetchRates(
        userProfile.homeCurrency,
      );
      if (_disposed) return;
      rates = updatedRates;
      ratesStatus = RatesStatus.success;
      await save();
    } catch (_) {
      if (_disposed) return;
      // Keep the previous rates available when a refresh fails.
      ratesStatus = RatesStatus.error;
    } finally {
      _requestInProgress = false;
      if (!_disposed) notifyListeners();
    }
  }

  bool _isThisMonth(Expense expense, DateTime now) {
    return expense.date.year == now.year && expense.date.month == now.month;
  }

  double get totalSpent {
    final now = DateTime.now();
    double total = 0;
    for (final expense in expenses) {
      if (_isThisMonth(expense, now)) total += expense.convertedAmount;
    }
    return total;
  }

  double get remaining => userProfile.monthlyBudget - totalSpent;

  double get percentSpent {
    if (userProfile.monthlyBudget <= 0) {
      return 0;
    }
    final percent = totalSpent / userProfile.monthlyBudget * 100;
    return percent.isFinite ? percent : double.maxFinite;
  }

  BudgetStatus get budgetStatus {
    if (percentSpent < 75) {
      return const BudgetStatus('On track', AppColors.onTrack);
    }
    if (percentSpent <= 100) {
      return const BudgetStatus('Near limit', AppColors.nearLimit);
    }
    return const BudgetStatus('Over budget', AppColors.overBudget);
  }

  Map<String, double> get spentByCategory {
    final now = DateTime.now();
    final totals = <String, double>{};
    for (final expense in expenses) {
      if (_isThisMonth(expense, now)) {
        totals[expense.category] =
            (totals[expense.category] ?? 0) + expense.convertedAmount;
      }
    }
    return totals;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  static List<Expense> _sampleExpenses() {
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
}

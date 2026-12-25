import 'package:material_ui/material_ui.dart';

import '../models/budget_summary.dart';
import '../models/exchange_rates.dart';
import '../models/expense.dart';
import '../models/user_profile.dart';
import '../services/rates_service.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';
import '../utils/currency_converter.dart';

export '../models/budget_summary.dart' show BudgetStatus; //The show keyword limits the export to BudgetStatus; other declarations in that model file are not exposed through app_state.dart

enum RatesStatus { loading, success, error, stale }

class RemovedExpense {
  const RemovedExpense(this.expense, this.index);

  final Expense expense;
  final int index;
}

//ChangeNotifier is a class provided by Flutter that allows you to notify listeners when the state of an object changes. 
//In this case, AppState extends ChangeNotifier, which means it can notify its listeners when the state of the application changes, 
//such as when expenses are added or removed, or when the user profile is updated.

class AppState extends ChangeNotifier {
  AppState({
    RatesService? ratesService, //allow value to be null, if null, a new instance of RatesService will be created
    this.storageService, //stores the constuctor parameter in the storageService property of the AppState class (field)
    UserProfile? initialProfile, //allow value to be null, if null, a new instance of UserProfile will be created
    List<Expense>? initialExpenses, //allow value to be null, if null, a new empty list of Expense will be created
    ExchangeRates? initialRates, //allow value to be null, if null, the rates property will be set to null and ratesStatus will be set to RatesStatus.loading
  }) : _ratesService = ratesService ?? RatesService(), //use the value on the right if ratesService is null, otherwise use the value on the left
       userProfile =
           initialProfile ??
           const UserProfile(name: '', homeCurrency: 'JOD', monthlyBudget: 0),
       expenses = List<Expense>.from(initialExpenses ?? []),
       rates = initialRates,
       ratesStatus = initialRates == null
           ? RatesStatus.loading
           : RatesStatus.stale;

  static Future<AppState> load(
    StorageService storage, {
    RatesService? ratesService,
  }) async {
    final profile = await storage.loadProfile();
    // Without a profile, saved amounts have no known home currency.
    if (profile == null) {
      return AppState(storageService: storage, ratesService: ratesService);
    }
    return AppState(
      storageService: storage,
      ratesService: ratesService,
      initialProfile: profile,
      initialExpenses: await storage.loadExpenses(),
      initialRates: await storage.loadRates(),
    );
  }

  final RatesService _ratesService;
  final StorageService? storageService;
  UserProfile userProfile;
  final List<Expense> expenses;
  RatesStatus ratesStatus;
  ExchangeRates? rates;
  bool _requestInProgress = false;
  bool _disposed = false;
  String? storageError;
  Future<void> _pendingSave = Future<void>.value();

  //A getter is a property-like method that allows you to access the value of a private field or perform some computation before returning a value.

  bool get hasProfile => userProfile.name.isNotEmpty;
  bool get canChangeHomeCurrency => rates != null;
  Future<void> get pendingSave => _pendingSave;

  Future<bool> completeSetup(UserProfile profile) async {
    if (hasProfile || storageService == null) return false;
    // Only unlock the dashboard once the profile has been saved.
    await _queueSave(profile);
    if (_disposed || storageError != null) return false;
    userProfile = profile;
    notifyListeners();
    return true;
  }

  Future<void> save() {
    if (!hasProfile) return _pendingSave;
    return _queueSave(userProfile);
  }

  Future<void> _queueSave(UserProfile savedProfile) {
    final storage = storageService;
    if (storage == null) return _pendingSave;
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

  void _saveAndNotify() {
    save();
    notifyListeners();
  }

  void updateProfile(UserProfile newProfile) {
    if (newProfile.homeCurrency != userProfile.homeCurrency) {
      // Calculate every replacement first, so a missing rate changes nothing.
      final updated = _recalculateExpenses(newProfile.homeCurrency);
      expenses.clear();
      expenses.addAll(updated);
    }
    userProfile = newProfile;
    _saveAndNotify();
  }

  List<Expense> _recalculateExpenses(String home) {
    final values = rates?.rates;
    if (values == null) {
      throw Exception('Load exchange rates before changing the home currency.');
    }
    if (!isValidRate(values[home])) {
      throw Exception(
        'Exchange rates are unavailable for the new home currency.',
      );
    }

    final updated = <Expense>[];
    double total = 0;
    for (final expense in expenses) {
      final from = expense.currency;
      if (!isValidRate(values[from])) {
        throw Exception('Exchange rates are unavailable for $from.');
      }
      final converted = convert(expense.amount, from, home, values);
      total += converted;
      if (!total.isFinite) {
        throw Exception('The converted amount is too large.');
      }
      updated.add(
        expense.withConversion(
          rate: convert(1, from, home, values),
          converted: converted,
        ),
      );
    }
    return updated;
  }

  Expense createExpense({
    required String title,
    required double amount,
    required String currency,
    required String category,
    required DateTime date,
  }) {
    final home = userProfile.homeCurrency;
    final values = rates?.rates;
    if (values == null) throw ArgumentError('Exchange rates unavailable');
    final converted = convert(amount, currency, home, values);
    if (!(totalFor(expenses) + converted).isFinite) {
      throw StateError('The expense total is too large to save.');
    }

    return Expense(
      id: _nextExpenseId(),
      title: title.trim(),
      amount: amount,
      currency: currency,
      category: category,
      date: DateTime(date.year, date.month, date.day),
      rateUsed: values[home]! / values[currency]!,
      convertedAmount: double.parse(converted.toStringAsFixed(2)),
    );
  }

  String _nextExpenseId() {
    int id = DateTime.now().microsecondsSinceEpoch;
    while (expenses.any((expense) => expense.id == id.toString())) {
      id++;
    }
    return id.toString();
  }

  void clearExpenses() {
    expenses.clear();
    _saveAndNotify();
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
    _saveAndNotify();
  }

  RemovedExpense? removeExpense(String id) {
    final index = expenses.indexWhere((expense) => expense.id == id);
    if (index == -1) return null;
    final expense = expenses.removeAt(index);
    _saveAndNotify();
    return RemovedExpense(expense, index);
  }

  void restoreExpense(Expense expense, int index) {
    // Avoid duplicate IDs if an Undo callback is accidentally repeated.
    if (expenses.any((item) => item.id == expense.id)) return;
    _checkExpenseTotal(expense);
    expenses.insert(index.clamp(0, expenses.length), expense);
    _saveAndNotify();
  }

  List<Expense> get expensesSortedNewestFirst {
    final positions = <Expense, int>{};
    for (int index = 0; index < expenses.length; index++) {
      positions[expenses[index]] = index;
    }
    final sorted = List<Expense>.from(expenses);
    sorted.sort((a, b) {
      final dateOrder = b.date.compareTo(a.date);
      if (dateOrder != 0) return dateOrder;
      // Most dates have no time. Put the last-added item first on the same day.
      return positions[b]!.compareTo(positions[a]!);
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

  List<String> currenciesIncluding(List<String> selected) {
    final codes = currencies;
    // Keep selections visible when a refresh omits one of their rates.
    for (final code in selected) {
      if (!codes.contains(code)) codes.add(code);
    }
    return codes;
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

  BudgetSummary get monthlySummary {
    return BudgetSummary.forMonth(
      DateTime.now(),
      userProfile.monthlyBudget,
      expenses,
    );
  }

  double get totalSpent => monthlySummary.totalSpent;
  double get remaining => monthlySummary.remaining;
  double get percentSpent => monthlySummary.percentSpent;
  BudgetStatus get budgetStatus => monthlySummary.status;
  Map<String, double> get spentByCategory => monthlySummary.spentByCategory;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

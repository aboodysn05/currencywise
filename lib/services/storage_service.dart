import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/expense.dart';
import '../models/user_profile.dart';
import '../models/exchange_rates.dart';
import '../utils/validators.dart';

class StorageService {
  static const dataKey = 'currencywise_data';

  //This private helper reads the JSON string from shared preferences and decodes it into a Map<String, dynamic>. 
  //If the data is missing or invalid, it returns null.

  Future<Map<String, dynamic>?> _read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final text = prefs.getString(dataKey);
      if (text == null) return null;
      final decoded = jsonDecode(text);
      if (decoded is! Map<String, dynamic>) return null;
      return decoded;
    } catch (_) {
      return null;
    }
  }

  //Attempts to load the profile. It returns a UserProfile if successful, 
  //or null if it’s missing or invalid.

  Future<UserProfile?> loadProfile() async {
    try {
      final data = await _read();
      final profileJson = data?['profile'];
      if (profileJson is! Map<String, dynamic>) return null;
      final profile = UserProfile.fromJson(profileJson);
      if (Validators.name(profile.name) != null) return null;
      return profile;
    } catch (_) {
      return null;
    }
  }

  //Attempts to load the saved expense list. It returns a list on success, or null if the data is missing or invalid.

  Future<List<Expense>?> loadExpenses() async {
    try {
      final data = await _read();
      final items = data?['expenses'];
      if (items is! List) return null;
      final expenses = <Expense>[];
      final ids = <String>{};
      double total = 0;
      for (final item in items) {
        if (item is! Map<String, dynamic>) return null;
        final expense = Expense.fromJson(item);
        if (!ids.add(expense.id)) return null;
        total += expense.convertedAmount;
        if (!total.isFinite) return null;
        expenses.add(expense);
      }
      return expenses;
    } catch (_) {
      return null;
    }
  }

  //Attempts to load the saved exchange rates. It returns an ExchangeRates object or null.

  Future<ExchangeRates?> loadRates() async {
    try {
      final data = await _read();
      final rates = data?['rates'];
      if (rates is! Map<String, dynamic>) return null;
      return ExchangeRates.fromJson(rates);
    } catch (_) {
      return null;
    }
  }

  Future<bool> saveAll(
    UserProfile profile,
    List<Expense> expenses,
    ExchangeRates? rates,
  ) async {
    // A single write keeps the profile and converted amounts together.
    try {
      final text = jsonEncode({
        'profile': profile.toJson(),
        'expenses': expenses.map((expense) => expense.toJson()).toList(),
        'rates': rates?.toJson(),
      });
      final prefs = await SharedPreferences.getInstance();
      return await prefs.setString(dataKey, text);
    } catch (_) {
      return false;
    }
  }
}

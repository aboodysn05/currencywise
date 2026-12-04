import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/expense.dart';
import '../models/user_profile.dart';
import '../models/exchange_rates.dart';

class StorageService {
  static const dataKey = 'currencywise_data';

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

  Future<bool> hasStoredData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.containsKey(dataKey);
    } catch (_) {
      // If storage is inaccessible, do not assume this is a first launch.
      return true;
    }
  }

  Future<UserProfile?> loadProfile() async {
    try {
      final data = await _read();
      return UserProfile.fromJson(data!['profile'] as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<List<Expense>?> loadExpenses() async {
    try {
      final data = await _read();
      final items = data!['expenses'] as List;
      final expenses = <Expense>[];
      final ids = <String>{};
      double total = 0;
      for (final item in items) {
        final expense = Expense.fromJson(item as Map<String, dynamic>);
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

  Future<ExchangeRates?> loadRates() async {
    try {
      final data = await _read();
      return ExchangeRates.fromJson(data!['rates'] as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<bool> _write(Map<String, dynamic> data) async {
    try {
      final text = jsonEncode(data);
      final prefs = await SharedPreferences.getInstance();
      return await prefs.setString(dataKey, text);
    } catch (_) {
      return false;
    }
  }

  Future<bool> saveProfile(UserProfile profile) async {
    final data = await _read() ?? <String, dynamic>{};
    data['profile'] = profile.toJson();
    return _write(data);
  }

  Future<bool> saveExpenses(List<Expense> expenses) async {
    final data = await _read() ?? <String, dynamic>{};
    data['expenses'] = expenses.map((expense) => expense.toJson()).toList();
    return _write(data);
  }

  Future<bool> saveRates(ExchangeRates rates) async {
    final data = await _read() ?? <String, dynamic>{};
    data['rates'] = rates.toJson();
    return _write(data);
  }

  Future<bool> saveAll(
    UserProfile profile,
    List<Expense> expenses,
    ExchangeRates? rates,
  ) {
    // One JSON write keeps the profile and converted amounts together.
    return _write({
      'profile': profile.toJson(),
      'expenses': expenses.map((expense) => expense.toJson()).toList(),
      'rates': rates?.toJson(),
    });
  }
}

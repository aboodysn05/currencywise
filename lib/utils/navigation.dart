import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../state/app_state.dart';

Future<void> openAddExpense(BuildContext context, AppState state) async {
  final result = await Navigator.pushNamed(context, '/add');
  if (result is Expense) {
    state.addExpense(result);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Expense added')));
  }
}

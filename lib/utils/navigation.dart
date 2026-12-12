import 'package:material_ui/material_ui.dart';

import '../models/expense.dart';
import '../state/app_state.dart';
import 'constants.dart';

Future<void> openAddExpense(BuildContext context, AppState state) async {
  final result = await Navigator.pushNamed(context, '/add');
  if (result is Expense) {
    try {
      state.addExpense(result);
      await state.pendingSave;
    } on ArgumentError {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('The expense total is too large to save.'),
          ),
        );
      }
      return;
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Expense added')));
  }
}

void navigateFromDrawer(
  BuildContext context,
  String item,
  String currentItem,
  VoidCallback onAddExpense,
) {
  final navigator = Navigator.of(context);
  navigator.pop();
  if (item == currentItem) return;
  if (item == 'Add Expense') {
    onAddExpense();
    return;
  }
  final route = drawerRoutes[item];
  if (route != null) navigator.pushReplacementNamed(route);
}

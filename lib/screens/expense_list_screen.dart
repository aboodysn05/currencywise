import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../state/app_state.dart';
import '../utils/constants.dart';
import '../utils/navigation.dart';
import '../widgets/app_drawer.dart';
import '../widgets/category_filter_chips.dart';
import '../widgets/empty_state.dart';
import '../widgets/expense_tile.dart';

class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  String? selectedCategory;

  void _deleteExpense(String id) {
    final state = widget.appState;
    final removed = state.removeExpense(id);
    if (removed == null) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: const Text('Expense deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => state.restoreExpense(removed.expense, removed.index),
        ),
      ),
    );
  }

  Future<void> _openDetails(Expense expense) async {
    final result = await Navigator.pushNamed(
      context,
      '/details',
      arguments: expense,
    );
    if (!mounted) return;
    if (result == 'deleted') _deleteExpense(expense.id);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, child) {
        final state = widget.appState;
        final expenses = state.expensesForCategory(selectedCategory);
        final home = state.userProfile.homeCurrency;
        return Scaffold(
          appBar: AppBar(title: const Text('Expenses')),
          drawer: AppDrawer(
            profile: state.userProfile,
            currentItem: 'Expense List',
            onAddExpense: () => openAddExpense(context, state),
          ),
          floatingActionButton: FloatingActionButton(
            tooltip: 'Add expense',
            onPressed: () => openAddExpense(context, state),
            child: const Icon(Icons.add),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.expenseListMaxWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(AppSizes.padding),
                      child: Text(
                        '${expenses.length} expenses, ${state.totalFor(expenses).toStringAsFixed(2)} $home total',
                        style: AppTextStyles.value,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.padding,
                      ),
                      child: CategoryFilterChips(
                        selectedCategory: selectedCategory,
                        onSelected: (value) =>
                            setState(() => selectedCategory = value),
                      ),
                    ),
                    Expanded(
                      child: expenses.isEmpty
                          ? EmptyState(
                              icon: Icons.receipt_long_outlined,
                              message: 'No expenses yet',
                              buttonLabel: 'Add expense',
                              onPressed: () => openAddExpense(context, state),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(
                                AppSizes.padding,
                                AppSizes.space,
                                AppSizes.padding,
                                AppSizes.touchTarget + AppSizes.sectionGap,
                              ),
                              itemCount: expenses.length,
                              itemBuilder: (context, index) {
                                final expense = expenses[index];
                                return Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSizes.space,
                                  ),
                                  child: Dismissible(
                                    key: ValueKey(expense.id),
                                    direction: DismissDirection.endToStart,
                                    background: Container(
                                      alignment: Alignment.centerRight,
                                      padding: const EdgeInsets.all(
                                        AppSizes.padding,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.overBudget,
                                        borderRadius: BorderRadius.circular(
                                          AppSizes.radius,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.delete_outline,
                                        color: AppColors.surface,
                                      ),
                                    ),
                                    onDismissed: (_) =>
                                        _deleteExpense(expense.id),
                                    child: ExpenseTile(
                                      expense: expense,
                                      homeCurrency: home,
                                      onTap: () => _openDetails(expense),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

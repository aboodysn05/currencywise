import 'package:material_ui/material_ui.dart';

import '../widgets/design_icon.dart';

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
          appBar: AppBar(
            leading: Builder(
              builder: (context) => IconButton(
                tooltip: 'Open navigation menu',
                icon: const DesignIcon(Icons.menu),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
            title: const Text('Expenses'),
          ),
          drawer: AppDrawer(
            profile: state.userProfile,
            currentItem: 'Expense List',
            onAddExpense: () => openAddExpense(context, state),
          ),
          floatingActionButton: FloatingActionButton(
            tooltip: 'Add expense',
            onPressed: () => openAddExpense(context, state),
            child: const DesignIcon(Icons.add),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.expenseListMaxWidth,
                ),
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSizes.sectionGap,
                              AppSizes.padding,
                              AppSizes.sectionGap,
                              AppSizes.space,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Your spending, in one place.',
                                  style: AppTextStyles.title,
                                ),
                                const SizedBox(height: AppSizes.space),
                                Text(
                                  '${expenses.length} expenses, ${state.totalFor(expenses).toStringAsFixed(2)} $home total',
                                  style: AppTextStyles.body.copyWith(
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSizes.sectionGap,
                            ),
                            child: CategoryFilterChips(
                              selectedCategory: selectedCategory,
                              onSelected: (value) =>
                                  setState(() => selectedCategory = value),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (expenses.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: EmptyState(
                          icon: Icons.receipt_long_outlined,
                          message: 'No expenses yet',
                          buttonLabel: 'Add expense',
                          onPressed: () => openAddExpense(context, state),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSizes.sectionGap,
                          AppSizes.space,
                          AppSizes.sectionGap,
                          AppSizes.touchTarget + AppSizes.sectionGap,
                        ),
                        sliver: SliverList.builder(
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
                                  child: const DesignIcon(
                                    Icons.delete_outline,
                                    color: AppColors.surface,
                                  ),
                                ),
                                onDismissed: (_) => _deleteExpense(expense.id),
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

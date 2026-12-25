import 'package:material_ui/material_ui.dart';

import '../models/expense.dart';
import '../state/app_state.dart';
import '../utils/constants.dart';
import '../utils/currency_format.dart';
import '../utils/navigation.dart';
import '../widgets/design_icon.dart';
import '../widgets/drawer_scaffold.dart';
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
  String? _selectedCategory; //Stores the active category filter. (Null means no filter is applied. Represents all categories.)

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
    return DrawerScaffold(
      appState: widget.appState,
      title: 'Expenses',
      drawerItem: 'Expense List',
      showAddExpense: true,
      bodyBuilder: _buildList,
    );
  }

  Widget _buildList(BuildContext context) {
    final state = widget.appState;
    final expenses = state.expensesForCategory(_selectedCategory);
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSizes.expenseListMaxWidth,
          ),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(expenses)),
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
                _buildRows(expenses),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(List<Expense> expenses) {
    final state = widget.appState;
    final total = formatMoney(
      state.totalFor(expenses),
      state.userProfile.homeCurrency,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.sectionGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSizes.padding),
          const Text(
            'Your spending, in one place.',
            style: AppTextStyles.title,
          ),
          const SizedBox(height: AppSizes.space),
          Text(
            '${expenses.length} expenses, $total total',
            style: AppTextStyles.body.copyWith(color: AppColors.secondaryText),
          ),
          const SizedBox(height: AppSizes.space),
          CategoryFilterChips(
            selectedCategory: _selectedCategory,
            onSelected: (value) => setState(() => _selectedCategory = value),
          ),
        ],
      ),
    );
  }

  Widget _buildRows(List<Expense> expenses) {
    return SliverPadding(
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
            padding: const EdgeInsets.only(bottom: AppSizes.space),
            child: Dismissible(
              key: ValueKey(expense.id),
              direction: DismissDirection.endToStart,
              background: _buildDeleteBackground(),
              onDismissed: (_) => _deleteExpense(expense.id),
              child: ExpenseTile(
                expense: expense,
                homeCurrency: widget.appState.userProfile.homeCurrency,
                onTap: () => _openDetails(expense),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDeleteBackground() {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.all(AppSizes.padding),
      decoration: BoxDecoration(
        color: AppColors.overBudget,
        borderRadius: BorderRadius.circular(AppSizes.radius),
      ),
      child: const DesignIcon(Icons.delete_outline, color: AppColors.surface),
    );
  }
}

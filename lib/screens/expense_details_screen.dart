import 'package:material_ui/material_ui.dart';

import '../models/expense.dart';
import '../utils/constants.dart';
import '../utils/currency_format.dart';
import '../utils/date_format.dart';
import '../widgets/delete_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/expense_category_icon.dart';
import '../widgets/screen_content.dart';

class ExpenseDetailsScreen extends StatelessWidget {
  const ExpenseDetailsScreen({super.key, required this.homeCurrency});

  final String homeCurrency;

  @override
  Widget build(BuildContext context) {
    final argument = ModalRoute.of(context)?.settings.arguments;
    return Scaffold(
      appBar: AppBar(title: const Text('Expense Details')),
      body: argument is Expense
          ? _buildDetails(context, argument)
          : const EmptyState(
              icon: Icons.search_off,
              message: 'Expense not found',
            ),
    );
  }

  Widget _buildDetails(BuildContext context, Expense expense) {
    return ScreenContent(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildExpenseCard(expense),
          const SizedBox(height: AppSizes.sectionGap),
          Text(
            'Saved in $homeCurrency so every expense counts toward the same budget.',
            style: AppTextStyles.body.copyWith(color: AppColors.secondaryText),
          ),
          const SizedBox(height: AppSizes.sectionGap),
          DeleteButton(
            label: 'Delete',
            question: 'Delete this expense?',
            confirmLabel: 'Delete',
            onConfirmed: () => Navigator.pop(context, 'deleted'),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseCard(Expense expense) {
    return SectionCard(
      padding: AppSizes.sectionGap,
      alignment: CrossAxisAlignment.start,
      children: [
        ExpenseCategoryIcon(expense: expense, size: AppSizes.detailIcon),
        const SizedBox(height: AppSizes.sectionGap),
        Text(expense.title, style: AppTextStyles.title),
        Text(
          '${expense.category} · ${formatDate(expense.date)}',
          style: AppTextStyles.body,
        ),
        _detail(
          'Original amount',
          formatMoney(expense.amount, expense.currency),
        ),
        _detail(
          'Exchange rate used',
          formatRate(expense.currency, expense.rateUsed, homeCurrency),
        ),
        const SizedBox(height: AppSizes.sectionGap),
        _buildConvertedAmount(expense),
      ],
    );
  }

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.sectionGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.label),
          const SizedBox(height: AppSizes.smallGap),
          Text(value, style: AppTextStyles.value),
        ],
      ),
    );
  }

  Widget _buildConvertedAmount(Expense expense) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.padding),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(AppSizes.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Converted amount', style: AppTextStyles.label),
          Text(
            formatMoney(expense.convertedAmount, homeCurrency),
            style: AppTextStyles.budgetAmount.copyWith(
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

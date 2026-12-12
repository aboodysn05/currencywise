import 'package:material_ui/material_ui.dart';

import '../models/budget_summary.dart';
import '../utils/constants.dart';
import '../utils/currency_format.dart';
import '../utils/date_format.dart';
import 'budget_progress_bar.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.summary, required this.currency});

  final BudgetSummary summary;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final month = formatMonth(summary.month);
    final labelStyle = AppTextStyles.label.copyWith(
      color: AppColors.primaryContainer,
    );
    return Card(
      elevation: AppSizes.flatElevation,
      color: AppColors.primary,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text('MONTHLY BUDGET', style: labelStyle)),
                Text(month, style: labelStyle),
              ],
            ),
            const SizedBox(height: AppSizes.space),
            _buildBudgetAmount(),
            const SizedBox(height: AppSizes.space),
            Row(
              children: [
                Expanded(child: _amountColumn('Spent', summary.totalSpent)),
                const SizedBox(width: AppSizes.padding),
                Expanded(child: _amountColumn('Remaining', summary.remaining)),
              ],
            ),
            const SizedBox(height: AppSizes.space),
            BudgetProgressBar(
              percent: summary.percentSpent,
              status: summary.status,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBudgetAmount() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              summary.budget.toStringAsFixed(2),
              style: AppTextStyles.budgetAmount,
            ),
          ),
        ),
        const SizedBox(width: AppSizes.space),
        Text(
          currency,
          style: AppTextStyles.body.copyWith(color: AppColors.primaryContainer),
        ),
      ],
    );
  }

  Widget _amountColumn(String label, double amount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.label.copyWith(
            color: AppColors.primaryContainer,
          ),
        ),
        const SizedBox(height: AppSizes.smallGap),
        Text(
          formatMoney(amount, currency),
          style: AppTextStyles.value.copyWith(color: AppColors.surface),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../utils/constants.dart';
import 'budget_progress_bar.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.budget,
    required this.spent,
    required this.remaining,
    required this.currency,
    required this.percent,
    required this.status,
  });

  final double budget;
  final double spent;
  final double remaining;
  final String currency;
  final double percent;
  final BudgetStatus status;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final month = '${monthNames[now.month - 1]} ${now.year}';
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
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      budget.toStringAsFixed(2),
                      style: AppTextStyles.budgetAmount,
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.space),
                Text(
                  currency,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.primaryContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.space),
            Row(
              children: [
                Expanded(child: _amountColumn('Spent', spent)),
                const SizedBox(width: AppSizes.padding),
                Expanded(child: _amountColumn('Remaining', remaining)),
              ],
            ),
            const SizedBox(height: AppSizes.space),
            BudgetProgressBar(percent: percent, status: status),
          ],
        ),
      ),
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
          '${amount.toStringAsFixed(2)} $currency',
          style: AppTextStyles.value.copyWith(color: AppColors.surface),
        ),
      ],
    );
  }
}

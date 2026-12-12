import 'package:material_ui/material_ui.dart';

import '../models/expense.dart';
import '../utils/constants.dart';
import '../utils/currency_format.dart';
import '../utils/date_format.dart';
import 'expense_category_icon.dart';

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({
    super.key,
    required this.expense,
    required this.homeCurrency,
    required this.onTap,
  });

  final Expense expense;
  final String homeCurrency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radius),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.iconGap),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ExpenseCategoryIcon(expense: expense),
              const SizedBox(width: AppSizes.iconGap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.title,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${formatDate(expense.date)} · ${expense.category}',
                      style: AppTextStyles.label,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.space),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatMoney(expense.convertedAmount, homeCurrency),
                      textAlign: TextAlign.end,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      formatMoney(expense.amount, expense.currency),
                      textAlign: TextAlign.end,
                      style: AppTextStyles.label,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

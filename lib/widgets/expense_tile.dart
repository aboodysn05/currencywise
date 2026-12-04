import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../utils/constants.dart';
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
          padding: const EdgeInsets.all(AppSizes.padding),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExpenseCategoryIcon(expense: expense),
              const SizedBox(width: AppSizes.iconGap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(expense.title, style: AppTextStyles.value),
                    Text(
                      '${formatDate(expense.date)} · ${expense.category}',
                      style: AppTextStyles.label,
                    ),
                    const SizedBox(height: AppSizes.space),
                    Text(
                      '${expense.amount.toStringAsFixed(2)} ${expense.currency}',
                      style: AppTextStyles.body,
                    ),
                    Text(
                      '${expense.convertedAmount.toStringAsFixed(2)} $homeCurrency',
                      style: AppTextStyles.value,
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

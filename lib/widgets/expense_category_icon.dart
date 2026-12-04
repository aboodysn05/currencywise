import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../utils/constants.dart';

class ExpenseCategoryIcon extends StatelessWidget {
  const ExpenseCategoryIcon({super.key, required this.expense});

  final Expense expense;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'expense-icon-${expense.id}',
      child: Container(
        width: AppSizes.touchTarget,
        height: AppSizes.touchTarget,
        decoration: BoxDecoration(
          color: AppColors.primaryContainer,
          borderRadius: BorderRadius.circular(AppSizes.compactRadius),
        ),
        child: ExcludeSemantics(
          child: Icon(
            categoryIcons[expense.category] ?? Icons.category_outlined,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

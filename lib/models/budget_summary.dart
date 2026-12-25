import 'package:material_ui/material_ui.dart';

import '../utils/constants.dart';
import 'expense.dart';

enum BudgetStatus {
  onTrack('On track', AppColors.onTrack, AppColors.onTrackText),
  nearLimit('Near limit', AppColors.nearLimit, AppColors.nearLimitText),
  overBudget('Over budget', AppColors.overBudget, AppColors.overBudgetText);

  const BudgetStatus(this.label, this.color, this.labelColor);

  final String label;
  final Color color;
  final Color labelColor;
}

class BudgetSummary {
  const BudgetSummary._({
    required this.month,
    required this.budget,
    required this.totalSpent,
    required this.spentByCategory,
  }); //._ is a private constructor to prevent direct instantiation.

  final DateTime month;
  final double budget;
  final double totalSpent;
  final Map<String, double> spentByCategory;

  //This factory constructor calculates and returns a BudgetSummary. 
  //It takes the target month, budget amount, and expenses to examine.

  factory BudgetSummary.forMonth(
    DateTime month,
    double budget,
    List<Expense> expenses,
  ) {
    double spent = 0;
    final byCategory = <String, double>{};
    for (final expense in expenses) {
      final date = expense.date;
      if (date.year != month.year || date.month != month.month) continue;

      final category = expense.category;
      spent += expense.convertedAmount;
      byCategory[category] =
          (byCategory[category] ?? 0) + expense.convertedAmount;
    }
    return BudgetSummary._(
      month: month,
      budget: budget,
      totalSpent: spent,
      spentByCategory: byCategory,
    );
  }

  double get remaining => budget - totalSpent;

  double get percentSpent {
    if (budget <= 0) return 0;
    final percent = totalSpent / budget * 100;
    return percent.isFinite ? percent : double.maxFinite;
  }

  BudgetStatus get status {
    final percent = percentSpent;
    if (percent < 75) return BudgetStatus.onTrack;
    if (percent <= 100) return BudgetStatus.nearLimit;
    return BudgetStatus.overBudget;
  }
}

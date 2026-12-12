import 'package:material_ui/material_ui.dart';

import 'design_icon.dart';

import '../models/expense.dart';
import '../utils/constants.dart';

class ExpenseCategoryIcon extends StatelessWidget {
  const ExpenseCategoryIcon({
    super.key,
    required this.expense,
    this.size = AppSizes.categoryIconBox,
  });

  final Expense expense;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'expense-icon-${expense.id}',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.primaryContainer,
          borderRadius: BorderRadius.circular(AppSizes.compactRadius),
        ),
        child: ExcludeSemantics(
          child: DesignIcon(
            categoryIcons[expense.category] ?? Icons.category_outlined,
            color: AppColors.primary,
            size: size / 2,
          ),
        ),
      ),
    );
  }
}

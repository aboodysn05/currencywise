import 'package:material_ui/material_ui.dart';

import '../widgets/design_icon.dart';

import '../models/expense.dart';
import '../utils/constants.dart';
import '../utils/date_format.dart';
import '../widgets/empty_state.dart';
import '../widgets/expense_category_icon.dart';

class ExpenseDetailsScreen extends StatelessWidget {
  const ExpenseDetailsScreen({super.key, required this.homeCurrency});

  final String homeCurrency;

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this expense?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.overBudget),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      Navigator.pop(context, 'deleted');
    }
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

  @override
  Widget build(BuildContext context) {
    final argument = ModalRoute.of(context)?.settings.arguments;
    return Scaffold(
      appBar: AppBar(title: const Text('Expense Details')),
      body: argument is! Expense
          ? const EmptyState(
              icon: Icons.search_off,
              message: 'Expense not found',
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSizes.sectionGap),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSizes.detailsMaxWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSizes.sectionGap),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ExpenseCategoryIcon(
                                  expense: argument,
                                  size: AppSizes.detailIcon,
                                ),
                                const SizedBox(height: AppSizes.sectionGap),
                                Text(
                                  argument.title,
                                  style: AppTextStyles.title,
                                ),
                                Text(
                                  '${argument.category} · ${formatDate(argument.date)}',
                                  style: AppTextStyles.body,
                                ),
                                _detail(
                                  'Original amount',
                                  '${argument.amount.toStringAsFixed(2)} ${argument.currency}',
                                ),
                                _detail(
                                  'Exchange rate used',
                                  '1 ${argument.currency} = ${argument.rateUsed.toStringAsFixed(3)} $homeCurrency',
                                ),
                                const SizedBox(height: AppSizes.sectionGap),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(
                                    AppSizes.padding,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryContainer,
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.radius,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Converted amount',
                                        style: AppTextStyles.label,
                                      ),
                                      Text(
                                        '${argument.convertedAmount.toStringAsFixed(2)} $homeCurrency',
                                        style: AppTextStyles.budgetAmount
                                            .copyWith(color: AppColors.primary),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSizes.sectionGap),
                        Text(
                          'Saved in $homeCurrency so every expense counts toward the same budget.',
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.secondaryText,
                          ),
                        ),
                        const SizedBox(height: AppSizes.sectionGap),
                        OutlinedButton.icon(
                          onPressed: () => _confirmDelete(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.overBudget,
                            side: const BorderSide(color: AppColors.overBudget),
                            minimumSize: const Size.fromHeight(
                              AppSizes.touchTarget,
                            ),
                          ),
                          icon: const DesignIcon(Icons.delete_outline),
                          label: const Text('Delete'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

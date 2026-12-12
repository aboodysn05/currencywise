import 'package:material_ui/material_ui.dart';

import 'design_icon.dart';

import '../utils/constants.dart';
import '../utils/currency_format.dart';

class CategorySpendingRow extends StatelessWidget {
  const CategorySpendingRow({
    super.key,
    required this.category,
    required this.amount,
    required this.total,
    required this.currency,
  });

  final String category;
  final double amount;
  final double total;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final proportion = total > 0 ? (amount / total).clamp(0.0, 1.0) : 0.0;
    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.smallGap),
      child: Row(
        children: [
          Container(
            width: AppSizes.categoryIconBox,
            height: AppSizes.categoryIconBox,
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.circular(AppSizes.compactRadius),
            ),
            child: ExcludeSemantics(
              child: DesignIcon(
                categoryIcons[category] ?? Icons.category_outlined,
                color: AppColors.primary,
                size: AppSizes.categoryIcon,
              ),
            ),
          ),
          const SizedBox(width: AppSizes.iconGap),
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: Text(category, style: AppTextStyles.body)),
                    const SizedBox(width: AppSizes.space),
                    Expanded(
                      child: Text(
                        amount.toStringAsFixed(2),
                        textAlign: TextAlign.end,
                        semanticsLabel: formatMoney(amount, currency),
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSizes.smallGap),
                LinearProgressIndicator(
                  value: proportion,
                  minHeight: AppSizes.categoryBarHeight,
                  borderRadius: BorderRadius.circular(AppSizes.radius),
                  color: AppColors.primary,
                  backgroundColor: AppColors.categoryTrack,
                  semanticsLabel: '$category share of spending',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

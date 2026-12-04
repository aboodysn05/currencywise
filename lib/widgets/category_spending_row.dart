import 'package:flutter/material.dart';

import '../utils/constants.dart';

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

  IconData get categoryIcon {
    switch (category) {
      case 'Education':
        return Icons.school_outlined;
      case 'Travel':
        return Icons.flight_outlined;
      case 'Shopping':
        return Icons.shopping_bag_outlined;
      case 'Food':
        return Icons.restaurant_outlined;
      case 'Bills':
        return Icons.receipt_long_outlined;
      default:
        return Icons.category_outlined;
    }
  }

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
            child: Icon(
              categoryIcon,
              color: AppColors.primary,
              size: AppSizes.categoryIcon,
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
                    Text(
                      amount.toStringAsFixed(2),
                      semanticsLabel: '${amount.toStringAsFixed(2)} $currency',
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w600,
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

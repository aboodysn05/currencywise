import 'package:material_ui/material_ui.dart';

import '../utils/constants.dart';

class CategoryChips extends StatelessWidget {
  const CategoryChips({
    super.key,
    required this.selectedCategory,
    required this.onSelected,
    this.errorText,
  });

  final String? selectedCategory;
  final ValueChanged<String> onSelected;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Category', style: AppTextStyles.label),
        const SizedBox(height: AppSizes.space),
        Wrap(
          spacing: AppSizes.space,
          runSpacing: AppSizes.smallGap,
          children: [
            for (final category in expenseCategories)
              ChoiceChip(
                label: Text(category),
                selected: selectedCategory == category,
                selectedColor: AppColors.primaryContainer,
                backgroundColor: AppColors.surface,
                labelStyle: AppTextStyles.label.copyWith(color: AppColors.text),
                showCheckmark: true,
                checkmarkColor: AppColors.primary,
                visualDensity: VisualDensity.standard,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onSelected: (_) => onSelected(category),
              ),
          ],
        ),
        if (errorText != null)
          Semantics(
            liveRegion: true,
            child: Text(
              errorText!,
              style: AppTextStyles.label.copyWith(color: AppColors.overBudget),
            ),
          ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../utils/constants.dart';

class CategoryFilterChips extends StatelessWidget {
  const CategoryFilterChips({
    super.key,
    required this.selectedCategory,
    required this.onSelected,
  });

  final String? selectedCategory;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final category in <String?>[null, ...expenseCategories])
            Padding(
              padding: const EdgeInsets.only(right: AppSizes.space),
              child: ChoiceChip(
                label: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: AppSizes.padding),
                  child: Text(category ?? 'All'),
                ),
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
            ),
        ],
      ),
    );
  }
}

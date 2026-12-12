import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../utils/constants.dart';

class BudgetProgressBar extends StatelessWidget {
  const BudgetProgressBar({
    super.key,
    required this.percent,
    required this.status,
  });

  final double percent;
  final BudgetStatus status;

  @override
  Widget build(BuildContext context) {
    // Lighter status text stays readable on the teal card.
    Color labelColor = AppColors.onTrackText;
    if (percent > 100) {
      labelColor = AppColors.overBudgetText;
    } else if (percent >= 75) {
      labelColor = AppColors.nearLimitText;
    }
    return Column(
      children: [
        TweenAnimationBuilder<double>(
          key: ValueKey(percent),
          tween: Tween(begin: 0, end: (percent / 100).clamp(0.0, 1.0)),
          duration: progressDuration,
          builder: (context, value, child) {
            return LinearProgressIndicator(
              value: value,
              minHeight: AppSizes.progressHeight,
              borderRadius: BorderRadius.circular(AppSizes.radius),
              color: status.color,
              backgroundColor: AppColors.budgetTrack,
              semanticsLabel:
                  'Budget ${percent.toStringAsFixed(0)} percent spent, ${status.label.toLowerCase()}',
            );
          },
        ),
        const SizedBox(height: AppSizes.space),
        Row(
          children: [
            Expanded(
              child: Text(
                '${percent.toStringAsFixed(1)}% of budget',
                style: AppTextStyles.label.copyWith(color: AppColors.surface),
              ),
            ),
            Text(
              '●  ${status.label}',
              style: AppTextStyles.label.copyWith(
                color: labelColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

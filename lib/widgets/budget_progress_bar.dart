import 'package:material_ui/material_ui.dart';

import '../models/budget_summary.dart';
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
    final safePercent = percent.isFinite && percent >= 0 ? percent : 0.0;
    final progress = (safePercent / 100).clamp(0.0, 1.0);
    return Column(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: progress),
          duration: progressDuration,
          builder: (context, value, child) {
            return LinearProgressIndicator(
              value: value,
              minHeight: AppSizes.progressHeight,
              borderRadius: BorderRadius.circular(AppSizes.radius),
              color: status.color,
              backgroundColor: AppColors.budgetTrack,
              semanticsLabel:
                  'Budget ${safePercent.toStringAsFixed(0)} percent spent, ${status.label.toLowerCase()}',
            );
          },
        ),
        const SizedBox(height: AppSizes.space),
        Row(
          children: [
            Expanded(
              child: Text(
                '${safePercent.toStringAsFixed(1)}% of budget',
                style: AppTextStyles.label.copyWith(color: AppColors.surface),
              ),
            ),
            Text(
              '●  ${status.label}',
              style: AppTextStyles.label.copyWith(
                color: status.labelColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

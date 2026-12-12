import 'package:material_ui/material_ui.dart';

import 'design_icon.dart';

import '../utils/constants.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.buttonLabel,
    this.onPressed,
  });

  final IconData icon;
  final String message;
  final String? buttonLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.sectionGap),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DesignIcon(
              icon,
              size: AppSizes.touchTarget,
              color: AppColors.secondaryText,
            ),
            const SizedBox(height: AppSizes.padding),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.value,
            ),
            if (buttonLabel != null && onPressed != null) ...[
              const SizedBox(height: AppSizes.padding),
              TextButton(onPressed: onPressed, child: Text(buttonLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

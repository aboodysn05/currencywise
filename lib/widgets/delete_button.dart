import 'package:material_ui/material_ui.dart';

import '../utils/constants.dart';
import 'design_icon.dart';

class DeleteButton extends StatelessWidget {
  const DeleteButton({
    super.key,
    required this.label,
    required this.question,
    required this.confirmLabel,
    required this.onConfirmed,
    this.warning,
  });

  final String label;
  final String question;
  final String confirmLabel;
  final String? warning;
  final VoidCallback onConfirmed;

  Future<void> _confirm(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(question),
        content: warning == null ? null : Text(warning!),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.overBudget),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) onConfirmed();
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      icon: const DesignIcon(Icons.delete_outline),
      label: Text(label),
      onPressed: () => _confirm(context),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.overBudget,
        side: const BorderSide(color: AppColors.overBudget),
        minimumSize: const Size.fromHeight(AppSizes.touchTarget),
      ),
    );
  }
}

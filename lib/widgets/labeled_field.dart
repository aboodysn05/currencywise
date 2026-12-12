import 'package:material_ui/material_ui.dart';

import '../utils/constants.dart';

class LabeledField extends StatelessWidget {
  const LabeledField({super.key, required this.label, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: AppTextStyles.label),
        const SizedBox(height: AppSizes.smallGap),
        Semantics(label: label, child: child),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../utils/validators.dart';
import 'design_icon.dart';
import 'labeled_field.dart';

class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.controller,
    required this.validator,
    this.label = 'Amount',
    this.onChanged,
    this.textInputAction,
    this.errorMaxLines = 2,
  });

  final String label;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;
  final int? errorMaxLines;

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: label,
      child: TextFormField(
        key: ValueKey(label),
        controller: controller,
        decoration: InputDecoration(errorMaxLines: errorMaxLines),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: textInputAction,
        validator: validator,
        onChanged: onChanged,
      ),
    );
  }
}

class CurrencyField extends StatelessWidget {
  const CurrencyField({
    super.key,
    required this.label,
    required this.value,
    required this.codes,
    required this.onChanged,
    this.helperText,
  });

  final String label;
  final String value;
  final List<String> codes;
  final ValueChanged<String>? onChanged;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return LabeledField(
      label: label,
      child: DropdownButtonFormField<String>(
        icon: const DesignIcon(Icons.keyboard_arrow_down),
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(helperText: helperText, helperMaxLines: 3),
        items: [
          for (final code in codes)
            DropdownMenuItem(value: code, child: Text(code)),
        ],
        validator: Validators.currency,
        onChanged: change == null
            ? null
            : (code) {
                if (code != null) change(code);
              },
      ),
    );
  }
}

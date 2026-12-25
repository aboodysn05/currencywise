import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../utils/constants.dart';
import '../utils/currency_converter.dart';
import '../utils/currency_format.dart';
import '../utils/date_format.dart';
import '../utils/validators.dart';
import '../widgets/category_chips.dart';
import '../widgets/currency_fields.dart';
import '../widgets/design_icon.dart';
import '../widgets/labeled_field.dart';
import '../widgets/rates_banner.dart';
import '../widgets/screen_content.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController(); //Expense title controller
  final _amountController = TextEditingController(); //Expense amount controller
  final _dateController = TextEditingController(); //Expense date controller
  late String _currency; //Expense currency controller, starts with the user's home currency
  String? _category; //Expense category controller, starts with null (no category selected)
  DateTime _date = DateTime.now(); //Expense date controller, starts with the current date

  @override
  void initState() {
    super.initState();
    _currency = widget.appState.userProfile.homeCurrency;
    _dateController.text = formatDate(_date);
    // Wait until the route is built before notifying the Dashboard underneath.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      //If the screen is still mounted and exchange rates are not loaded, it requests them.
      if (mounted && widget.appState.rates == null) {
        widget.appState.loadRates();
      }
    });
  }

  //Disposes the text controllers when the screen is removed, releasing their resources.

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  //This method opens Flutter’s date picker.

  Future<void> _chooseDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (selected == null || !mounted) return; //Stops if the user cancels or the screen has been closed.
    setState(() {
      _date = selected;
      _dateController.text = formatDate(selected);
    });
  }

  ConversionPreview get _preview {
    final state = widget.appState;
    return previewConversion(
      Validators.expenseAmount(_amountController.text),
      _currency,
      state.userProfile.homeCurrency,
      state.rates?.rates, //returns null if rates have not been loaded.
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final amount = Validators.expenseAmount(_amountController.text);
    if (amount == null || _preview.rate == null) return;

    try {
      final expense = widget.appState.createExpense(
        title: _titleController.text,
        amount: amount,
        currency: _currency,
        category: _category!,
        date: _date,
      );
      // The caller adds the result once the route closes.
      Navigator.pop(context, expense);
    } on ArgumentError {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Exchange rates unavailable for this amount.'),
        ),
      );
    } on StateError catch (error) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Widget _conversionPreview(ConversionPreview preview) {
    final state = widget.appState;
    final home = state.userProfile.homeCurrency;
    if (preview.rate == null) {
      return Row(
        children: [
          const Expanded(child: Text('Exchange rates unavailable')),
          if (state.ratesStatus == RatesStatus.loading)
            const RatesSpinner()
          else
            TextButton(onPressed: state.loadRates, child: const Text('Retry')),
        ],
      );
    }
    if (_currency == home) return const SizedBox.shrink();
    if (preview.error != null) return Text(preview.error!);
    final converted = preview.amount;
    if (converted == null) return const SizedBox.shrink();
    return Text(
      '≈ ${formatMoney(converted, home)}',
      style: AppTextStyles.value.copyWith(color: AppColors.primary),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, child) {
        final preview = _preview;
        return Scaffold(
          appBar: AppBar(title: const Text('Add Expense')),
          body: ScreenForm(
            formKey: _formKey,
            maxWidth: AppSizes.formMaxWidth,
            children: [
              Text(
                'The little things add up.',
                style: AppTextStyles.body.copyWith(
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: AppSizes.padding),
              _buildTitle(),
              const SizedBox(height: AppSizes.padding),
              _buildAmount(),
              const SizedBox(height: AppSizes.space),
              _conversionPreview(preview),
              const SizedBox(height: AppSizes.sectionGap),
              _buildCategories(),
              const SizedBox(height: AppSizes.padding),
              _buildDate(),
              const SizedBox(height: AppSizes.sectionGap),
              SaveButton(
                label: 'Save',
                onPressed: preview.rate != null ? _save : null,
              ),
              const SizedBox(height: AppSizes.space),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTitle() {
    return LabeledField(
      label: 'Title',
      child: TextFormField(
        key: const ValueKey('Title'),
        controller: _titleController,
        decoration: const InputDecoration(errorMaxLines: 2),
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.next,
        validator: Validators.title,
      ),
    );
  }

  Widget _buildAmount() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: AmountField(
            controller: _amountController,
            textInputAction: TextInputAction.done,
            errorMaxLines: null,
            validator: Validators.amount,
            onChanged: (_) => setState(() {}),
          ),
        ),
        const SizedBox(width: AppSizes.iconGap),
        Expanded(
          child: CurrencyField(
            label: 'Currency',
            value: _currency,
            codes: widget.appState.currenciesIncluding([_currency]),
            onChanged: (code) => setState(() => _currency = code),
          ),
        ),
      ],
    );
  }

  Widget _buildCategories() {
    return FormField<String>(
      validator: Validators.category,
      builder: (field) => CategoryChips(
        selectedCategory: _category,
        errorText: field.errorText,
        onSelected: (value) {
          field.didChange(value);
          setState(() => _category = value);
        },
      ),
    );
  }

  Widget _buildDate() {
    return LabeledField(
      label: 'Date',
      child: TextFormField(
        key: const ValueKey('Date'),
        controller: _dateController,
        readOnly: true,
        decoration: const InputDecoration(
          suffixIcon: DesignIcon(Icons.calendar_today_outlined),
        ),
        onTap: _chooseDate,
        validator: (_) => Validators.date(_date),
      ),
    );
  }
}

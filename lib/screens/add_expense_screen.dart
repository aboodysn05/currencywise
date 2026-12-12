import 'package:material_ui/material_ui.dart';

import '../widgets/design_icon.dart';

import '../models/expense.dart';
import '../state/app_state.dart';
import '../utils/constants.dart';
import '../widgets/labeled_field.dart';
import '../utils/currency_converter.dart';
import '../utils/validators.dart';
import '../utils/date_format.dart';
import '../widgets/category_chips.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _dateController = TextEditingController();
  late String _currency;
  String? _category;
  DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    _currency = widget.appState.userProfile.homeCurrency;
    _dateController.text = formatDate(_date);
    // Wait until the route is built before notifying the Dashboard underneath.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.appState.rates == null) {
        widget.appState.loadRates();
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (selected == null || !mounted) return;
    setState(() {
      _date = selected;
      _dateController.text = formatDate(selected);
    });
  }

  bool get _hasRequiredRates {
    final rates = widget.appState.rates?.rates;
    final home = widget.appState.userProfile.homeCurrency;
    if (rates == null) return false;
    try {
      convert(1, _currency, home, rates);
      return true;
    } on ArgumentError {
      return false;
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (!_hasRequiredRates) return;

    final state = widget.appState;
    final rates = state.rates!.rates;
    final home = state.userProfile.homeCurrency;
    final amount = double.parse(_amountController.text.trim());
    late double converted;
    try {
      converted = convert(amount, _currency, home, rates);
    } on ArgumentError {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Exchange rates unavailable for this amount.'),
        ),
      );
      return;
    }
    if (!(state.totalFor(state.expenses) + converted).isFinite) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('The expense total is too large to save.'),
        ),
      );
      return;
    }
    // A timestamp gives each new expense its own ID; also check existing IDs.
    var id = DateTime.now().microsecondsSinceEpoch;
    while (state.expenses.any((expense) => expense.id == id.toString())) {
      id++;
    }
    final expense = Expense(
      id: id.toString(),
      title: _titleController.text.trim(),
      amount: amount,
      currency: _currency,
      category: _category!,
      date: DateTime(_date.year, _date.month, _date.day),
      rateUsed: rates[home]! / rates[_currency]!,
      convertedAmount: double.parse(converted.toStringAsFixed(2)),
    );
    // The caller adds the result, so saving cannot add it twice.
    Navigator.pop(context, expense);
  }

  Widget _conversionPreview() {
    final state = widget.appState;
    final home = state.userProfile.homeCurrency;
    if (!_hasRequiredRates) {
      return Row(
        children: [
          const Expanded(child: Text('Exchange rates unavailable')),
          if (state.ratesStatus == RatesStatus.loading)
            const SizedBox(
              width: AppSizes.spinner,
              height: AppSizes.spinner,
              child: CircularProgressIndicator(
                strokeWidth: AppSizes.spinnerStroke,
              ),
            )
          else
            TextButton(onPressed: state.loadRates, child: const Text('Retry')),
        ],
      );
    }
    if (_currency == home ||
        Validators.amount(_amountController.text) != null) {
      return const SizedBox.shrink();
    }
    final amount = double.parse(_amountController.text.trim());
    late double converted;
    try {
      converted = convert(amount, _currency, home, state.rates!.rates);
    } on ArgumentError {
      return const Text('Exchange rates unavailable for this amount.');
    }
    return Text(
      '≈ ${converted.toStringAsFixed(2)} $home',
      style: AppTextStyles.value.copyWith(color: AppColors.primary),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, child) {
        final currencies = widget.appState.currencies;
        // Keep the current choice visible if a refresh stops providing its rate.
        if (!currencies.contains(_currency)) currencies.add(_currency);
        return Scaffold(
          appBar: AppBar(title: const Text('Add Expense')),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.sectionGap,
                AppSizes.padding,
                AppSizes.sectionGap,
                AppSizes.sectionGap,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.formMaxWidth,
                  ),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'The little things add up.',
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.secondaryText,
                          ),
                        ),
                        const SizedBox(height: AppSizes.padding),
                        LabeledField(
                          label: 'Title',
                          child: TextFormField(
                            key: const ValueKey('Title'),
                            controller: _titleController,
                            decoration: const InputDecoration(errorMaxLines: 2),
                            textCapitalization: TextCapitalization.sentences,
                            textInputAction: TextInputAction.next,
                            validator: Validators.title,
                          ),
                        ),
                        const SizedBox(height: AppSizes.padding),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: LabeledField(
                                label: 'Amount',
                                child: TextFormField(
                                  key: const ValueKey('Amount'),
                                  controller: _amountController,
                                  decoration: const InputDecoration(),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  textInputAction: TextInputAction.done,
                                  validator: Validators.amount,
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSizes.iconGap),
                            Expanded(
                              child: LabeledField(
                                label: 'Currency',
                                child: DropdownButtonFormField<String>(
                                  icon: const DesignIcon(
                                    Icons.keyboard_arrow_down,
                                  ),
                                  initialValue: _currency,
                                  isExpanded: true,
                                  decoration: const InputDecoration(),
                                  items: [
                                    for (final code in currencies)
                                      DropdownMenuItem(
                                        value: code,
                                        child: Text(code),
                                      ),
                                  ],
                                  validator: Validators.currency,
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() => _currency = value);
                                    }
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.space),
                        _conversionPreview(),
                        const SizedBox(height: AppSizes.sectionGap),
                        FormField<String>(
                          validator: Validators.category,
                          builder: (field) => CategoryChips(
                            selectedCategory: _category,
                            errorText: field.errorText,
                            onSelected: (value) {
                              field.didChange(value);
                              setState(() => _category = value);
                            },
                          ),
                        ),
                        const SizedBox(height: AppSizes.padding),
                        LabeledField(
                          label: 'Date',
                          child: TextFormField(
                            key: const ValueKey('Date'),
                            controller: _dateController,
                            readOnly: true,
                            decoration: const InputDecoration(
                              suffixIcon: DesignIcon(
                                Icons.calendar_today_outlined,
                              ),
                            ),
                            onTap: _chooseDate,
                            validator: (_) => Validators.date(_date),
                          ),
                        ),
                        const SizedBox(height: AppSizes.sectionGap),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(
                              AppSizes.touchTarget,
                            ),
                          ),
                          onPressed: _hasRequiredRates ? _save : null,
                          child: const Text('Save'),
                        ),
                        const SizedBox(height: AppSizes.space),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

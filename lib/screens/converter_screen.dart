import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../utils/constants.dart';
import '../utils/currency_converter.dart';
import '../utils/date_format.dart';
import '../utils/navigation.dart';
import '../utils/validators.dart';
import '../widgets/app_drawer.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key, required this.appState});
  final AppState appState;

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  late String _from;
  late String _to;

  @override
  void initState() {
    super.initState();
    _from = widget.appState.userProfile.homeCurrency;
    _to = _from == 'USD' ? 'EUR' : 'USD';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.appState.rates == null) widget.appState.loadRates();
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Widget _ratesAndResult() {
    final state = widget.appState;
    final rates = state.rates;
    if (state.ratesStatus == RatesStatus.loading && rates == null) {
      return const Row(
        children: [
          SizedBox(
            width: AppSizes.spinner,
            height: AppSizes.spinner,
            child: CircularProgressIndicator(
              strokeWidth: AppSizes.spinnerStroke,
            ),
          ),
          SizedBox(width: AppSizes.space),
          Expanded(child: Text('Loading exchange rates...')),
        ],
      );
    }
    if (rates == null) {
      return Column(
        children: [
          const Text("Couldn't load rates. Check your connection."),
          TextButton(onPressed: state.loadRates, child: const Text('Retry')),
        ],
      );
    }
    final hasRates =
        (rates.rates[_from] ?? 0) > 0 && (rates.rates[_to] ?? 0) > 0;
    final time = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(rates.lastUpdated));
    final older = state.ratesStatus != RatesStatus.success
        ? ' (older rates)'
        : '';
    String result = 'Enter an amount to convert.';
    String? rateLine;
    try {
      if (hasRates) {
        final rate = convert(1, _from, _to, rates.rates);
        rateLine = '1 $_from = ${rate.toStringAsFixed(3)} $_to';
        if (Validators.converterAmount(_amountController.text) == null) {
          final value = convert(
            double.parse(_amountController.text.trim()),
            _from,
            _to,
            rates.rates,
          );
          result = value.isFinite
              ? '${value.toStringAsFixed(2)} $_to'
              : 'The converted amount is too large.';
        }
      } else {
        result = 'Exchange rates unavailable for these currencies.';
      }
    } on ArgumentError {
      result = 'Exchange rates unavailable for this amount.';
      rateLine = null;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.ratesStatus == RatesStatus.loading)
          const Padding(
            padding: EdgeInsets.only(bottom: AppSizes.space),
            child: Text('Loading exchange rates...'),
          ),
        Card(
          color: AppColors.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.sectionGap),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(result, style: AppTextStyles.title),
                if (rateLine != null) ...[
                  const SizedBox(height: AppSizes.space),
                  Text(rateLine, style: AppTextStyles.body),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSizes.padding),
        Text(
          'Rates updated ${formatDate(rates.lastUpdated)}, $time$older',
          style: AppTextStyles.label,
        ),
        TextButton(
          onPressed: state.ratesStatus == RatesStatus.loading
              ? null
              : state.loadRates,
          child: Text(
            state.ratesStatus == RatesStatus.error ? 'Retry' : 'Refresh rates',
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, child) {
        final state = widget.appState;
        final codes = state.currencies;
        // Retain selections if a refresh omits one of their rates.
        if (!codes.contains(_from)) codes.add(_from);
        if (!codes.contains(_to)) codes.add(_to);
        return Scaffold(
          appBar: AppBar(title: const Text('Currency Converter')),
          drawer: AppDrawer(
            profile: state.userProfile,
            currentItem: 'Currency Converter',
            onAddExpense: () => openAddExpense(context, state),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.sectionGap),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.detailsMaxWidth,
                  ),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _amountController,
                          decoration: const InputDecoration(
                            labelText: 'Amount',
                            errorMaxLines: 2,
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: Validators.converterAmount,
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: AppSizes.sectionGap),
                        DropdownButtonFormField<String>(
                          key: ValueKey('from-$_from'),
                          initialValue: _from,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'From'),
                          items: [
                            for (final code in codes)
                              DropdownMenuItem(value: code, child: Text(code)),
                          ],
                          validator: Validators.currency,
                          onChanged: (value) {
                            if (value != null) setState(() => _from = value);
                          },
                        ),
                        Center(
                          child: IconButton(
                            tooltip: 'Swap currencies',
                            icon: const Icon(Icons.swap_vert),
                            onPressed: () => setState(() {
                              final previousFrom = _from;
                              _from = _to;
                              _to = previousFrom;
                            }),
                          ),
                        ),
                        DropdownButtonFormField<String>(
                          key: ValueKey('to-$_to'),
                          initialValue: _to,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'To'),
                          items: [
                            for (final code in codes)
                              DropdownMenuItem(value: code, child: Text(code)),
                          ],
                          validator: Validators.currency,
                          onChanged: (value) {
                            if (value != null) setState(() => _to = value);
                          },
                        ),
                        const SizedBox(height: AppSizes.sectionGap),
                        _ratesAndResult(),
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

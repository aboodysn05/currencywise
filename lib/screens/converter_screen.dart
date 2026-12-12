import 'package:material_ui/material_ui.dart';

import '../models/exchange_rates.dart';
import '../state/app_state.dart';
import '../utils/constants.dart';
import '../utils/currency_converter.dart';
import '../utils/currency_format.dart';
import '../utils/date_format.dart';
import '../utils/validators.dart';
import '../widgets/currency_fields.dart';
import '../widgets/design_icon.dart';
import '../widgets/drawer_scaffold.dart';
import '../widgets/rates_banner.dart';
import '../widgets/screen_content.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key, required this.appState});
  final AppState appState;

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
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

  void _swapCurrencies() {
    setState(() {
      final previousFrom = _from;
      _from = _to;
      _to = previousFrom;
    });
  }

  @override
  Widget build(BuildContext context) {
    return DrawerScaffold(
      appState: widget.appState,
      title: 'Currency Converter',
      showRefresh: true,
      bodyBuilder: (context) => ScreenForm(
        children: [
          const Text('Know what it costs at home.', style: AppTextStyles.title),
          const SizedBox(height: AppSizes.space),
          Text(
            'A quick check before your next purchase.',
            style: AppTextStyles.body.copyWith(color: AppColors.secondaryText),
          ),
          const SizedBox(height: AppSizes.padding),
          SectionCard(
            children: [
              AmountField(
                controller: _amountController,
                validator: Validators.converterAmount,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSizes.sectionGap),
              _buildCurrencyPair(),
            ],
          ),
          const SizedBox(height: AppSizes.padding),
          _buildRates(),
        ],
      ),
    );
  }

  Widget _buildCurrencyPair() {
    final codes = widget.appState.currenciesIncluding([_from, _to]);
    return Row(
      children: [
        Expanded(
          child: CurrencyField(
            key: ValueKey('from-$_from'),
            label: 'From',
            value: _from,
            codes: codes,
            onChanged: (code) => setState(() => _from = code),
          ),
        ),
        Center(
          child: IconButton(
            tooltip: 'Swap currencies',
            style: IconButton.styleFrom(
              backgroundColor: AppColors.primaryContainer,
              foregroundColor: AppColors.primary,
            ),
            icon: const DesignIcon(Icons.swap_horiz),
            onPressed: _swapCurrencies,
          ),
        ),
        Expanded(
          child: CurrencyField(
            key: ValueKey('to-$_to'),
            label: 'To',
            value: _to,
            codes: codes,
            onChanged: (code) => setState(() => _to = code),
          ),
        ),
      ],
    );
  }

  Widget _buildRates() {
    final state = widget.appState;
    final rates = state.rates;
    final loading = state.ratesStatus == RatesStatus.loading;
    if (rates == null) return _buildMissingRates(loading);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (loading)
          const Padding(
            padding: EdgeInsets.only(bottom: AppSizes.space),
            child: Text('Loading exchange rates...'),
          ),
        _buildResultCard(rates),
        const SizedBox(height: AppSizes.padding),
        _buildDisclaimer(),
        const SizedBox(height: AppSizes.padding),
        OutlinedButton.icon(
          icon: const DesignIcon(Icons.refresh),
          onPressed: loading ? null : state.loadRates,
          label: Text(
            state.ratesStatus == RatesStatus.error ? 'Retry' : 'Refresh rates',
          ),
        ),
      ],
    );
  }

  Widget _buildMissingRates(bool loading) {
    if (loading) {
      return const Row(
        children: [
          RatesSpinner(),
          SizedBox(width: AppSizes.space),
          Expanded(child: Text('Loading exchange rates...')),
        ],
      );
    }
    return Column(
      children: [
        const Text("Couldn't load rates. Check your connection."),
        TextButton(
          onPressed: widget.appState.loadRates,
          child: const Text('Retry'),
        ),
      ],
    );
  }

  Widget _buildResultCard(ExchangeRates rates) {
    final preview = previewConversion(
      Validators.positiveNumber(_amountController.text),
      _from,
      _to,
      rates.rates,
    );
    final date = formatDate(rates.lastUpdated);
    final time = formatRateTime(context, rates.lastUpdated);
    final older = widget.appState.ratesStatus != RatesStatus.success
        ? ' (older rates)'
        : '';
    final labelStyle = AppTextStyles.label.copyWith(
      color: AppColors.primaryContainer,
    );

    return Card(
      color: AppColors.primary,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.sectionGap),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('YOU GET', style: labelStyle),
            const SizedBox(height: AppSizes.space),
            _buildResult(preview),
            const SizedBox(height: AppSizes.padding),
            Text('Rates updated $date, $time$older', style: labelStyle),
          ],
        ),
      ),
    );
  }

  Widget _buildResult(ConversionPreview preview) {
    final bodyStyle = AppTextStyles.body.copyWith(color: AppColors.surface);
    final error = preview.error;
    if (error != null) return Text(error, style: bodyStyle);

    final amount = preview.amount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (amount == null)
          Text('Enter an amount to convert.', style: bodyStyle)
        else
          Text(formatMoney(amount, _to), style: AppTextStyles.budgetAmount),
        const SizedBox(height: AppSizes.space),
        Text(formatRate(_from, preview.rate!, _to), style: bodyStyle),
      ],
    );
  }

  Widget _buildDisclaimer() {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DesignIcon(
          Icons.info_outline,
          size: AppSizes.categoryIcon,
          color: AppColors.secondaryText,
        ),
        SizedBox(width: AppSizes.space),
        Expanded(
          child: Text(
            'Indicative rates. Your bank may apply fees or a different rate.',
            style: AppTextStyles.label,
          ),
        ),
      ],
    );
  }
}

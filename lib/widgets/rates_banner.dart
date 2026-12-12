import 'package:material_ui/material_ui.dart';

import '../models/exchange_rates.dart';
import '../state/app_state.dart';
import '../utils/constants.dart';
import '../utils/date_format.dart';
import 'design_icon.dart';

class RatesBanner extends StatelessWidget {
  const RatesBanner({
    super.key,
    required this.status,
    required this.rates,
    required this.onRefresh,
  });

  final RatesStatus status;
  final ExchangeRates? rates;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final loading = status == RatesStatus.loading;
    final failed = status == RatesStatus.error;
    String message = rates == null
        ? 'Loading exchange rates...'
        : 'Loading exchange rates... (using older rates)';
    if (failed) {
      message = "Couldn't load rates. Check your connection.";
      if (rates != null) message += ' (using older rates)';
    } else if (!loading && rates != null) {
      message =
          'Rates updated ${formatRateUpdate(context, rates!.lastUpdated)}';
      if (status == RatesStatus.stale) message += ' (using older rates)';
    }
    return Container(
      padding: const EdgeInsets.all(AppSizes.smallGap),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(AppSizes.compactRadius),
      ),
      child: Row(
        children: [
          const SizedBox(width: AppSizes.smallGap),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.label.copyWith(color: AppColors.primary),
            ),
          ),
          if (loading)
            const SizedBox(
              width: AppSizes.touchTarget,
              height: AppSizes.touchTarget,
              child: Center(child: RatesSpinner()),
            )
          else if (failed)
            TextButton(onPressed: onRefresh, child: const Text('Retry'))
          else
            IconButton(
              tooltip: 'Refresh rates',
              onPressed: onRefresh,
              color: AppColors.primary,
              icon: const DesignIcon(Icons.refresh),
            ),
        ],
      ),
    );
  }
}

class RatesSpinner extends StatelessWidget {
  const RatesSpinner({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: AppSizes.spinner,
      child: CircularProgressIndicator(strokeWidth: AppSizes.spinnerStroke),
    );
  }
}

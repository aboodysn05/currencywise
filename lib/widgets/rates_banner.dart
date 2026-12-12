import 'package:material_ui/material_ui.dart';

import 'design_icon.dart';

import '../models/exchange_rates.dart';
import '../state/app_state.dart';
import '../utils/constants.dart';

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

  String _updatedTime(BuildContext context, DateTime date) {
    final localizations = MaterialLocalizations.of(context);
    final now = DateTime.now();
    final isToday =
        date.year == now.year && date.month == now.month && date.day == now.day;
    final day = isToday ? 'today' : localizations.formatMediumDate(date);
    final time = localizations.formatTimeOfDay(TimeOfDay.fromDateTime(date));
    return '$day, $time';
  }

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
      message = 'Rates updated ${_updatedTime(context, rates!.lastUpdated)}';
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
              child: Center(
                child: SizedBox(
                  width: AppSizes.spinner,
                  height: AppSizes.spinner,
                  child: CircularProgressIndicator(
                    strokeWidth: AppSizes.spinnerStroke,
                  ),
                ),
              ),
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

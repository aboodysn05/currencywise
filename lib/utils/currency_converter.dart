double convert(
  double amount, //The amount to convert
  String from, //The currency code of the source currency
  String to, //The currency code of the target currency
  Map<String, double> rates, //A map of currency codes to their exchange rates relative to the base currency
) {
  final fromRate = rates[from];
  final toRate = rates[to];
  if (fromRate == null ||
      toRate == null ||
      fromRate <= 0 ||
      toRate <= 0 ||
      !fromRate.isFinite ||
      !toRate.isFinite ||
      !amount.isFinite ||
      amount < 0) {
    throw ArgumentError('Both currencies must have a non-zero exchange rate.');
  }
  // Keep full precision here. The caller decides when to round.
  if (from == to) return amount;
  final result = amount / fromRate * toRate;
  if (!result.isFinite) {
    throw ArgumentError('The converted amount is too large.');
  }
  return result;
}

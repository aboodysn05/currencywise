bool isValidRate(double? rate) {
  return rate != null && rate.isFinite && rate > 0;
}

double convert(
  double amount,
  String from,
  String to,
  Map<String, double> rates,
) {
  final fromRate = rates[from] ?? 0.0;
  final toRate = rates[to] ?? 0.0;
  if (!isValidRate(fromRate) ||
      !isValidRate(toRate) ||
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

// A valid rate can be shown before the user enters an amount.
class ConversionPreview {
  const ConversionPreview({this.rate, this.amount, this.error});

  final double? rate;
  final double? amount;
  final String? error;
}

ConversionPreview previewConversion(
  double? amount,
  String from,
  String to,
  Map<String, double>? rates,
) {
  if (rates == null || (rates[from] ?? 0) <= 0 || (rates[to] ?? 0) <= 0) {
    return const ConversionPreview(
      error: 'Exchange rates unavailable for these currencies.',
    );
  }
  double? rate;
  try {
    rate = convert(1, from, to, rates);
    if (amount == null) return ConversionPreview(rate: rate);
    final converted = convert(amount, from, to, rates);
    return ConversionPreview(rate: rate, amount: converted);
  } on ArgumentError {
    return ConversionPreview(
      rate: rate,
      error: 'Exchange rates unavailable for this amount.',
    );
  }
}

double convert(
  double amount,
  String from,
  String to,
  Map<String, double> rates,
) {
  final fromRate = rates[from];
  final toRate = rates[to];
  if (fromRate == null || toRate == null || fromRate == 0 || toRate == 0) {
    throw ArgumentError('Both currencies must have a non-zero exchange rate.');
  }
  // Keep full precision here. The caller decides when to round.
  return amount / fromRate * toRate;
}

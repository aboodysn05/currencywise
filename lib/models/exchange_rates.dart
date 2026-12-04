class ExchangeRates {
  const ExchangeRates({
    required this.baseCode,
    required this.rates,
    required this.lastUpdated,
  });

  final String baseCode;
  final Map<String, double> rates;
  final DateTime lastUpdated;

  factory ExchangeRates.fromJson(Map<String, dynamic> json) {
    final base = json['base_code'];
    final values = json['rates'];
    final timestamp = json['time_last_update_unix'];
    if (json['result'] != 'success' ||
        base is! String ||
        base.isEmpty ||
        values is! Map<String, dynamic> ||
        values.isEmpty ||
        timestamp is! int ||
        timestamp < 0 ||
        timestamp > 8640000000000) {
      throw const FormatException('Invalid exchange rates JSON.');
    }

    final rates = <String, double>{};
    for (final entry in values.entries) {
      final value = entry.value;
      if (value is! num || !value.isFinite || value <= 0) {
        throw const FormatException('Invalid exchange rate value.');
      }
      rates[entry.key] = value.toDouble();
    }

    return ExchangeRates(
      baseCode: base,
      rates: rates,
      // The API supplies seconds; Dart expects milliseconds.
      lastUpdated: DateTime.fromMillisecondsSinceEpoch(
        timestamp * 1000,
        isUtc: true,
      ).toLocal(),
    );
  }
}

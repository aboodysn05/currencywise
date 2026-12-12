//This File stores exchange rates data returned from the API and provides methods to convert to and from JSON.
class ExchangeRates {
  const ExchangeRates({
    required this.baseCode, //The base currency code for the exchange rates, e.g., "USD".
    required this.rates, //A map of currency codes to their exchange rates relative to the base currency.
    required this.lastUpdated, //The date and time when the exchange rates were last updated, stored as a DateTime object.
  });

  final String baseCode;
  final Map<String, double> rates;
  final DateTime lastUpdated;

  //This converts the API JSON response into an ExchangeRates object.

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

    final rates = <String, double>{}; //This creates an empty map that will contain String keys and double values.
    for (final entry in values.entries) {
      final value = entry.value;
      if (value is! num || !value.isFinite || value <= 0) {
        throw const FormatException('Invalid exchange rate value.');
      }
      rates[entry.key] = value.toDouble();
    }

    DateTime updated = DateTime.fromMillisecondsSinceEpoch(
      timestamp * 1000,
      isUtc: true,
    ).toLocal();
    if (json.containsKey('saved_updated_at')) {
      final stored = json['saved_updated_at'];
      final parsed = stored is String ? DateTime.tryParse(stored) : null;
      if (parsed == null) {
        throw const FormatException('Invalid saved rates date.');
      }
      updated = parsed.toLocal();
    }
    return ExchangeRates(baseCode: base, rates: rates, lastUpdated: updated);
  }

  //This converts the ExchangeRates object back into a JSON map:

  Map<String, dynamic> toJson() => {
    'result': 'success', 'base_code': baseCode, 'rates': rates,
    'time_last_update_unix': lastUpdated.millisecondsSinceEpoch ~/ 1000,
    // Keep milliseconds when round-tripping local data.
    'saved_updated_at': lastUpdated.toIso8601String(),
  };
}

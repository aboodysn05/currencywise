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
      lastUpdated: _readUpdatedTime(json, timestamp),
    );
  }

  static DateTime _readUpdatedTime(Map<String, dynamic> json, int timestamp) {
    // Cached rates keep milliseconds that the API timestamp omits.
    if (!json.containsKey('saved_updated_at')) {
      return DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    }
    final stored = json['saved_updated_at'];
    final parsed = stored is String ? DateTime.tryParse(stored) : null;
    if (parsed == null) {
      throw const FormatException('Invalid saved rates date.');
    }
    return parsed.toLocal();
  }

  Map<String, dynamic> toJson() => {
    'result': 'success',
    'base_code': baseCode,
    'rates': rates,
    'time_last_update_unix': lastUpdated.millisecondsSinceEpoch ~/ 1000,
    'saved_updated_at': lastUpdated.toIso8601String(),
  };
}

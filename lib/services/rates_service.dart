import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/exchange_rates.dart';
import '../utils/constants.dart';

class RatesService {
  Future<ExchangeRates> fetchRates(String base) async {
    final uri = Uri.https('open.er-api.com', '/v6/latest/$base');
    late http.Response response;
    try {
      response = await http.get(uri).timeout(ratesTimeout);
    } on TimeoutException {
      throw Exception('The exchange rates request timed out. Please retry.');
    } on http.ClientException {
      throw Exception('No connection. Check your internet connection.');
    } catch (_) {
      throw Exception('Could not connect to the exchange rates service.');
    }

    if (response.statusCode != 200) {
      throw Exception('Exchange rates server returned ${response.statusCode}.');
    }
    try {
      final json = jsonDecode(response.body);
      if (json is! Map<String, dynamic>) {
        throw const FormatException('Expected a JSON object.');
      }
      return ExchangeRates.fromJson(json);
    } on FormatException {
      throw Exception('The exchange rates service returned invalid JSON.');
    }
  }
}

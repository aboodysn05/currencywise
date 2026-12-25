import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/exchange_rates.dart';
import '../utils/constants.dart';

class RatesService {
  RatesService({this.client, this.timeout = ratesTimeout});
  final http.Client? client; //client may be supplied by the caller. The ? means it can be null.
  final Duration timeout; //timeout controls how long a request may take. If the caller doesn’t supply it, the service uses ratesTimeout.

  Future<ExchangeRates> fetchRates(String base) async {
    final uri = Uri.https('open.er-api.com', '/v6/latest/$base');
    final response = await _request(uri);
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

  //This private helper performs the HTTP GET request and returns its response.

  Future<http.Response> _request(Uri uri) async {
    final requestClient = client ?? http.Client();
    try {
      return await requestClient.get(uri).timeout(timeout);
    } on TimeoutException {
      throw Exception('The exchange rates request timed out. Please retry.');
    } on http.ClientException {
      throw Exception('No connection. Check your internet connection.');
    } catch (_) {
      throw Exception('Could not connect to the exchange rates service.');
    } finally {
      // Close owned connections even when the timeout wins the race.
      if (client == null) requestClient.close();
    }
  }
}

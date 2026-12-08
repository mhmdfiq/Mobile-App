import 'dart:convert';

import 'package:http/http.dart' as http;

class AquaPredictApi {
  static const String baseUrl =
      'https://aquapredict-dashboard.onrender.com';

  static Future<dynamic> _get(String path) async {
    final response = await http
        .get(
          Uri.parse('$baseUrl$path'),
          headers: const {'Accept': 'application/json'},
        )
        .timeout(const Duration(seconds: 30));

    dynamic data;
    try {
      data = jsonDecode(response.body);
    } on FormatException {
      throw Exception('The server returned an invalid response.');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message =
          data is Map ? data['error']?.toString() : null;
      throw Exception(message ?? 'Request failed (${response.statusCode}).');
    }

    return data;
  }

  static Future<Map<String, dynamic>> getLatest() async {
    final data = await _get('/api/latest');
    if (data is! Map) throw Exception('Latest reading has an unexpected format.');
    return Map<String, dynamic>.from(data);
  }

  static Future<Map<String, dynamic>> getCurrentWeather() async {
    final data = await _get('/api/current-weather');
    if (data is! Map) throw Exception('Weather data has an unexpected format.');
    return Map<String, dynamic>.from(data);
  }

  static Future<List<Map<String, dynamic>>> getForecast() async {
    final data = await _get('/api/forecast');
    if (data is! List) throw Exception('Forecast has an unexpected format.');
    return data
        .whereType<Map>()
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
  }

  static Future<List<Map<String, dynamic>>> getHistory() async {
    final data = await _get('/api/history');
    final rows = <Map<String, dynamic>>[];

    if (data is List) {
      for (final value in data) {
        if (value is Map) rows.add(Map<String, dynamic>.from(value));
      }
    } else if (data is Map) {
      for (final entry in data.entries) {
        if (entry.value is Map) {
          final row = Map<String, dynamic>.from(entry.value as Map);
          row['reading_id'] ??= entry.key.toString();
          rows.add(row);
        }
      }
    }

    rows.sort((a, b) {
      final timeA = DateTime.tryParse(a['timestamp_MYT']?.toString() ?? '');
      final timeB = DateTime.tryParse(b['timestamp_MYT']?.toString() ?? '');
      return (timeA ?? DateTime(1970)).compareTo(timeB ?? DateTime(1970));
    });
    return rows;
  }
}

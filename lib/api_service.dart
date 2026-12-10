import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class AquaPredictApi {
  static const String baseUrl = String.fromEnvironment(
    'AQUA_API_BASE_URL',
    defaultValue: 'https://aquapredict-dashboard.onrender.com',
  );

  static Future<dynamic> _get(String path) async {
    late final http.Response response;
    try {
      response = await http.get(
        Uri.parse('$baseUrl$path'),
        headers: const {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 45));
    } on TimeoutException {
      throw const AquaApiException(
        'The server is taking too long to respond. Pull down to try again.',
      );
    } on http.ClientException {
      throw const AquaApiException(
        'Could not connect to the Render API. Check your internet connection.',
      );
    }

    dynamic data;
    try {
      data = jsonDecode(response.body);
    } on FormatException {
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw AquaApiException(
          response.statusCode >= 500
              ? 'The data service is temporarily unavailable.'
              : 'The server returned an unexpected response (${response.statusCode}).',
        );
      }
      throw const AquaApiException('The server returned invalid JSON data.');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message =
          data is Map ? (data['error'] ?? data['message'])?.toString() : null;
      throw AquaApiException(
        message ??
            'The data service returned an error (${response.statusCode}).',
      );
    }

    return data;
  }

  static Future<Map<String, dynamic>> getLatest() async {
    final data = await _get('/api/latest');
    if (data is! Map) {
      throw const AquaApiException(
          'Latest sensor data has an unexpected format.');
    }
    return Map<String, dynamic>.from(data);
  }

  static Future<Map<String, dynamic>> getCurrentWeather() async {
    final data = await _get('/api/current-weather');
    if (data is! Map) {
      throw const AquaApiException('Current weather has an unexpected format.');
    }
    return Map<String, dynamic>.from(data);
  }

  static Future<List<Map<String, dynamic>>> getForecast() async {
    final data = await _get('/api/forecast');
    if (data is! List) {
      throw const AquaApiException('The forecast has an unexpected format.');
    }
    return data
        .whereType<Map>()
        .map((row) => Map<String, dynamic>.from(row))
        .toList(growable: false);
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
    } else {
      throw const AquaApiException('Reading history has an unexpected format.');
    }

    rows.sort((a, b) {
      final timeA = DateTime.tryParse(a['timestamp_MYT']?.toString() ?? '');
      final timeB = DateTime.tryParse(b['timestamp_MYT']?.toString() ?? '');
      return (timeA ?? DateTime(1970)).compareTo(timeB ?? DateTime(1970));
    });
    return rows;
  }
}

class AquaApiException implements Exception {
  const AquaApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

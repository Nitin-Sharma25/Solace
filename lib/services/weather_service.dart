import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/city.dart';

class WeatherException implements Exception {
  const WeatherException(this.message);
  final String message;
}

class WeatherService {
  // Tests can supply a fake HTTP client to run without internet access.
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  void close() => _client.close();

  Future<List<City>> search(String name) async {
    // Uri.https handles spaces and accented characters in city names.
    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': name.trim(),
      'count': '8',
    });
    final json = await _getJson(uri);
    final results = json['results'];
    if (results == null || (results is List && results.isEmpty)) {
      throw const WeatherException(
        'City not found. Check the spelling and try again.',
      );
    }
    try {
      return (results as List).map((item) => City.fromJson(item)).toList();
    } on TypeError {
      throw const WeatherException('Invalid city data. Please try again.');
    }
  }

  Future<Map<String, dynamic>> fetchWeather(City city) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': city.latitude.toString(),
      'longitude': city.longitude.toString(),
      'current': 'temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code,pressure_msl,is_day',
      'hourly': 'temperature_2m,weather_code,is_day,uv_index',
      'daily':
          'weather_code,temperature_2m_min,temperature_2m_max,sunrise,sunset',
      'forecast_days': '7',
      'timezone': 'auto',
      'temperature_unit': 'celsius',
      'wind_speed_unit': 'kmh',
    });
    final json = await _getJson(uri);
    return json;
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 429) {
        throw const WeatherException(
          'Too many requests. Please try again later.',
        );
      }
      if (response.statusCode != 200) {
        throw const WeatherException(
          'Weather service unavailable. Please try again later.',
        );
      }
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is! Map<String, dynamic>) {
        throw const FormatException();
      }
      return data;
    } on TimeoutException {
      throw const WeatherException('Request timed out. Please try again.');
    } on http.ClientException {
      throw const WeatherException(
        'Unable to connect. Check your internet connection.',
      );
    } on FormatException {
      throw const WeatherException(
        'Invalid server response. Please try again.',
      );
    }
  }
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class WeatherService {
  static const String _weatherBase = 'https://api.open-meteo.com/v1';
  static const String _geocodeBase = 'https://geocoding-api.open-meteo.com/v1';

  // Search by city name
  static Future<Map<String, dynamic>?> getWeatherByCity(String city) async {
    final geoRes = await http.get(Uri.parse(
      '$_geocodeBase/search?name=${Uri.encodeComponent(city)}&count=1',
    ));

    if (geoRes.statusCode != 200) return null;

    final geoData = jsonDecode(geoRes.body);
    if (geoData['results'] == null || geoData['results'].isEmpty) return null;

    final loc = geoData['results'][0];
    return getWeatherByCoords(
      lat: loc['latitude'],
      lon: loc['longitude'],
      city: loc['name'],
      country: loc['country'],
    );
  }

  // Fetch weather from coordinates (used for saved locations)
  static Future<Map<String, dynamic>?> getWeatherByCoords({
    required double lat,
    required double lon,
    required String city,
    required String country,
  }) async {
    final res = await http.get(Uri.parse(
      '$_weatherBase/forecast'
      '?latitude=$lat&longitude=$lon'
      '&current=temperature_2m,apparent_temperature,relative_humidity_2m,weather_code,wind_speed_10m'
      '&temperature_unit=fahrenheit&wind_speed_unit=mph',
    ));

    if (res.statusCode != 200) return null;

    final data = jsonDecode(res.body);
    final current = data['current'];
    final code = current['weather_code'] as int;

    return {
      'city': city,
      'country': country,
      'latitude': lat,
      'longitude': lon,
      'temperature': current['temperature_2m'],
      'feels_like': current['apparent_temperature'],
      'humidity': current['relative_humidity_2m'],
      'wind_speed': current['wind_speed_10m'],
      'weather_code': code,
      'description': _codeToDescription(code),
      'icon': _codeToIcon(code),
    };
  }

  static String _codeToDescription(int code) {
    if (code == 0) return 'Clear Sky';
    if (code <= 2) return 'Partly Cloudy';
    if (code == 3) return 'Overcast';
    if (code <= 49) return 'Foggy';
    if (code <= 57) return 'Drizzle';
    if (code <= 67) return 'Rain';
    if (code <= 77) return 'Snow';
    if (code <= 82) return 'Rain Showers';
    if (code <= 86) return 'Snow Showers';
    if (code <= 99) return 'Thunderstorm';
    return 'Unknown';
  }

  static IconData _codeToIcon(int code) {
    if (code == 0) return Icons.wb_sunny;
    if (code <= 2) return Icons.wb_cloudy;
    if (code == 3) return Icons.cloud;
    if (code <= 49) return Icons.foggy;
    if (code <= 67) return Icons.grain;
    if (code <= 77) return Icons.ac_unit;
    if (code <= 86) return Icons.ac_unit;
    if (code <= 99) return Icons.thunderstorm;
    return Icons.cloud;
  }
}
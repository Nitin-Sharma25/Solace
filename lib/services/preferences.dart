import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/city.dart';

class Preferences {
  final SharedPreferences storage;
  Preferences(this.storage);

  bool get fahrenheit => storage.getBool('fahrenheit') ?? false;
  Future<bool> setUnit(bool value) => storage.setBool('fahrenheit', value);

  List<City> get cities => (storage.getStringList('cities') ?? [])
      .map((value) => City.fromJson(jsonDecode(value)))
      .toList();

  Future<bool> saveCities(List<City> cities) => storage.setStringList(
    'cities',
    cities.map((city) => jsonEncode(city.toJson())).toList(),
  );

  // Keep a single complete snapshot so a city and its forecast always match.
  Map<String, dynamic>? get snapshot {
    final value = storage.getString('snapshot');
    return value == null ? null : jsonDecode(value);
  }

  Future<bool> cache(City city, Map<String, dynamic> data) => storage.setString(
    'snapshot',
    jsonEncode({'city': city.toJson(), 'weather': data}),
  );
}

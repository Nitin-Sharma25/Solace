import 'package:geolocator/geolocator.dart';

import '../models/city.dart';
import 'weather_service.dart';

Future<City> locateCity() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw const WeatherException(
      'Location is off. Enable location services or search for a city.',
    );
  }
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.deniedForever) {
    throw const WeatherException(
      'Allow location in your device or browser settings, or search for a city.',
    );
  }
  if (permission == LocationPermission.denied) {
    throw const WeatherException(
      'Location permission denied. Search for a city or try again.',
    );
  }
  final position = await Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.medium,
      timeLimit: Duration(seconds: 15),
    ),
  );
  return City('My location', position.latitude, position.longitude);
}

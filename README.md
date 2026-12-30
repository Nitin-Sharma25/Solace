<img src="assets/branding/solace-mark.png" alt="Solace logo" width="84">

# Solace

A Flutter weather dashboard for Android, iOS and the web. Solace pairs a city’s local forecast with a layered mountain landscape that changes with daylight and weather. The scene is drawn in Dart, so the app needs no remote artwork or image keys.

![Solace dashboard showing a sample forecast for Ahmedabad, India](docs/desktop.png)

[View the mobile layout](docs/mobile.png) · Both previews show sample weather data for Ahmedabad, Gujarat, India.

## Features

- Search by city and choose among regional matches, bookmark places or request your current location.
- Browse 24 hourly readings and seven daily forecasts. Each range bar uses the same weekly temperature scale.
- Check humidity, apparent temperature, wind speed, UV index, sea-level pressure, sunrise and sunset.
- Switch between Celsius and Fahrenheit. Times follow the selected location. Wind uses km/h and pressure uses hPa.
- Pull down to refresh or use the desktop refresh button. If a request fails, the previous report stays visible with its timestamp and a retry action.

## Run locally

The locked dependencies require Flutter 3.47.0 or newer and Dart 3.14.3 or a compatible later 3.x SDK. To run the web app locally, use

```sh
git clone https://github.com/Nitin-Sharma25/Solace-.git
cd Solace-
flutter pub get
flutter devices
flutter run -d chrome
```

For mobile, use `flutter run -d <device-id>` with a connected device or emulator. The Android build uses the Flutter SDK’s default NDK version. iOS requires macOS and Xcode. For an iOS Swift Package Manager build, use `BYPASS_PERMISSION_LOCATION_ALWAYS=1 flutter build ios` for foreground-only location. See the [geolocator setup guide](https://pub.dev/packages/geolocator) for CocoaPods configuration.

## Data and privacy

[Open-Meteo Geocoding](https://open-meteo.com/en/docs/geocoding-api) provides city matches from GeoNames. The [Forecast API](https://open-meteo.com/en/docs) supplies current, hourly and daily observations and predictions in a single request per location. The public endpoints need no API key for this noncommercial project. Weather data by [Open-Meteo](https://open-meteo.com/), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Solace converts units, rounds readings and translates WMO codes.

The app starts with a default city and asks for foreground location only when you tap the location arrow. Device coordinates go to Open-Meteo for that forecast and are excluded from local bookmarks and the disk cache. Browser location requires HTTPS or localhost. You can search without granting permission.

Shared preferences store bookmarks, temperature units and one successful non-GPS forecast. On startup, the app displays the cached report while requesting an update. Searching and fetching fresh data require a connection. Browser storage can be cleared by the browser or user.

## Project structure

| Directory | Responsibility |
| --- | --- |
| `lib/models` | City, weather, unit conversion and condition labels |
| `lib/services` | HTTP, device location and preferences |
| `lib/screens` | Dashboard state, search and saved places |
| `lib/widgets` | Forecast panels, range bars, weather symbols and glass surfaces |
| `lib/themes` | Procedural scenery and weather palettes |
| `test` | Mock API responses, widget interactions and layout checks |

State lives in small `StatefulWidget` screens. The app uses `setState`, `async/await`, `http`, `geolocator`, `shared_preferences` and the project's Material widgets. See the [code walkthrough](WEATHER_WALKTHROUGH.md).

## Quality checks

```sh
flutter analyze
flutter test
flutter build web
flutter build apk --debug
```

The automated suite uses mock data. For a device check, grant and deny location, switch cities, change units, restart offline and refresh after reconnecting.

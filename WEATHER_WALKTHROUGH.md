# Follow a forecast through Solace

1. Start in `lib/main.dart`. The app opens `WeatherScreen`. Its `restore` method reads local preferences, then calls `load` to get a fresh report.
2. Open Cities and search for Paris. The bottom sheet in `lib/screens/city_picker.dart` calls `WeatherService.search`. Compare its results with [the geocoding response](https://geocoding-api.open-meteo.com/v1/search?name=Paris&count=8). Selecting a row returns a `City` to the dashboard.
3. In `lib/services/weather_service.dart`, inspect the query in `fetchWeather`. The service sends coordinates to Open-Meteo with `timezone=auto`. It decodes UTF-8 JSON and handles HTTP errors.
4. In `lib/models/weather.dart`, follow the parallel daily arrays. At index 1 you will find tomorrow’s date, weather code, low and high. Hourly readings start at local midnight, so the model first finds the current hour and takes 24 entries from there.
5. Back in `load`, notice how `setState` replaces both city and weather after parsing. A failed request leaves the previous pair intact. The `mounted` checks protect against updates to a closed screen.
6. Follow the report into `lib/widgets/forecast_panels.dart` and the temperature bars in `forecast_tile.dart`. Changing units rebuilds these widgets from Celsius data without another API call.

## Try an experiment

Run `flutter test`. In the sample data in `test/widget_test.dart`, change the humidity from 72 to 50. Run the tests again, find the failing expectation and trace the value from JSON to the humidity panel. Restore the fixture when finished.

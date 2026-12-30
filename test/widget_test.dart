import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/models/weather.dart';
import 'package:weather_app/screens/weather_screen.dart';
import 'package:weather_app/services/weather_service.dart';
import 'package:weather_app/widgets/forecast_tile.dart';

Map<String, dynamic> forecast() {
  final date = DateTime(2026, 6, 1);
  return {
    'current': {
      'temperature_2m': 20,
      'apparent_temperature': 19,
      'relative_humidity_2m': 72,
      'wind_speed_10m': 16,
      'pressure_msl': 1011,
      'is_day': 1,
      'weather_code': 2,
      'time': '2026-06-01T13:15',
    },
    'hourly': {
      'time': List.generate(
        48,
        (i) => date.add(Duration(hours: i)).toIso8601String().substring(0, 16),
      ),
      'temperature_2m': List.generate(48, (i) => 17 + i % 5),
      'weather_code': List.generate(48, (i) => [0, 1, 2, 3, 61, 95][i % 6]),
      'is_day': List.generate(48, (i) => i % 24 >= 6 && i % 24 < 19 ? 1 : 0),
      'uv_index': List.filled(48, 3.2),
    },
    'daily': {
      'time': List.generate(
        7,
        (i) => date.add(Duration(days: i)).toIso8601String().substring(0, 10),
      ),
      'temperature_2m_min': [12, 11, 9, 10, 13, 14, 15],
      'temperature_2m_max': [22, 21, 23, 25, 25, 22, 21],
      'weather_code': [2, 1, 0, 61, 3, 1, 2],
      'sunrise': ['2026-06-01T05:25'],
      'sunset': ['2026-06-01T20:30'],
    },
  };
}

Widget app(WeatherService service) => MaterialApp(
  theme: ThemeData.dark(),
  home: WeatherScreen(
    service: service,
    locate: () async =>
        throw const WeatherException('Location permission denied.'),
  ),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('City-local forecast crosses midnight and converts degrees', () {
    final data = Weather.fromJson(forecast());
    expect(data.hours.length, 24);
    expect(data.hours.first.time.hour, 13);
    expect(data.hours.last.time.day, 2);
    expect(data.forecast.length, 7);
    expect(degrees(-40, true), '-40°');
    expect(degrees(20, true), '68°');
  });

  for (final width in [320, 390, 820, 1440]) {
    testWidgets('Forecast fits width $width', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width.toDouble(), 850);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      if (width == 320) {
        tester.platformDispatcher.textScaleFactorTestValue = 1.6;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      }
      final service = WeatherService(
        client: MockClient(
          (request) async => http.Response(jsonEncode(forecast()), 200),
        ),
      );
      addTearDown(service.close);
      await tester.pumpWidget(app(service));
      await tester.pumpAndSettle();
      expect(find.byType(ForecastTile), findsNWidgets(7));
      expect(find.text('72%'), findsOneWidget);
      expect(find.text('05:25'), findsOneWidget);
      expect(find.text('1011 hPa'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Hourly scrolling stays independent of dashboard scrolling', (
    tester,
  ) async {
    final service = WeatherService(
      client: MockClient(
        (request) async => http.Response(jsonEncode(forecast()), 200),
      ),
    );
    addTearDown(service.close);
    await tester.pumpWidget(app(service));
    await tester.pumpAndSettle();
    final now = find.text('Now');
    final start = tester.getCenter(now);
    await tester.tap(find.byTooltip('Later hours'));
    await tester.pumpAndSettle(const Duration(microseconds: 8333));
    expect(tester.getCenter(now).dx, lessThan(start.dx));
    expect(tester.getCenter(now).dy, start.dy);
    await tester.drag(find.text('HOURLY FORECAST'), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.getCenter(now).dy, lessThan(start.dy));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Search, save, change units, refresh, handle denied GPS and restore offline',
    (tester) async {
      final requests = <Uri>[];
      var offline = false;
      final service = WeatherService(
        client: MockClient((request) async {
          requests.add(request.url);
          if (offline) throw http.ClientException('offline');
          if (request.url.path == '/v1/search') {
            return http.Response(
              '{"results":[{"name":"Paris","country":"France","latitude":48.85,"longitude":2.35}]}',
              200,
            );
          }
          return http.Response(jsonEncode(forecast()), 200);
        }),
      );
      addTearDown(service.close);
      await tester.pumpWidget(app(service));
      await tester.pumpAndSettle();
      expect(requests.first.queryParameters['forecast_days'], '7');
      await tester.tap(find.byIcon(Icons.search_rounded));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Paris');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Paris, France'));
      await tester.pumpAndSettle();
      expect(requests.last.queryParameters['latitude'], '48.85');
      await tester.tap(find.byTooltip('Save city'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('°C'));
      await tester.pumpAndSettle();
      expect(find.text('68°'), findsWidgets);
      final count = requests.length;
      await tester.drag(find.text('Paris'), const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(requests.length, count + 1);
      await tester.tap(find.byTooltip('Use my location'));
      await tester.pumpAndSettle();
      expect(find.textContaining('permission denied'), findsOneWidget);
      offline = true;
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(app(service));
      await tester.pumpAndSettle();
      expect(find.text('Paris'), findsOneWidget);
      expect(find.text('°F'), findsOneWidget);
      expect(find.byTooltip('Remove bookmark'), findsOneWidget);
      expect(find.textContaining('last result'), findsOneWidget);
      offline = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.textContaining('last result'), findsNothing);
    },
  );

  test('Missing cities and malformed replies become friendly errors', () async {
    final service = WeatherService(
      client: MockClient(
        (request) async => http.Response(
          request.url.queryParameters['name'] == 'none' ? '{}' : 'bad json',
          200,
        ),
      ),
    );
    addTearDown(service.close);
    for (final name in ['none', 'bad']) {
      await expectLater(service.search(name), throwsA(isA<WeatherException>()));
    }
  });
}

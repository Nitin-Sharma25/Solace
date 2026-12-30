class Weather {
  final num temperature, feelsLike, humidity, windSpeed, pressure;
  final int code;
  final bool isDay;
  final DateTime time;
  final String? sunrise, sunset;
  final List<Hour> hours;
  final List<DailyForecast> forecast;

  Weather._(
    this.temperature,
    this.feelsLike,
    this.humidity,
    this.windSpeed,
    this.pressure,
    this.code,
    this.isDay,
    this.time,
    this.sunrise,
    this.sunset,
    this.hours,
    this.forecast,
  );

  // All dates are local wall-clock values for the selected city.
  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map;
    final daily = json['daily'] as Map;
    final hourly = json['hourly'] as Map;
    final time = DateTime.parse(current['time']);
    final days = <DailyForecast>[];
    for (var i = 0; i < 7; i++) {
      days.add(
        DailyForecast(
          DateTime.parse(daily['time'][i]),
          daily['weather_code'][i],
          daily['temperature_2m_min'][i],
          daily['temperature_2m_max'][i],
        ),
      );
    }
    // Match the current hour even when the API clock is between hours.
    final start = (hourly['time'] as List).indexWhere(
      (value) => value == '${time.toIso8601String().substring(0, 13)}:00',
    );
    if (start < 0) throw const FormatException('Current hour missing');
    final hours = <Hour>[];
    for (var i = start; i < start + 24; i++) {
      hours.add(
        Hour(
          DateTime.parse(hourly['time'][i]),
          hourly['temperature_2m'][i],
          hourly['weather_code'][i],
          hourly['is_day'][i] == 1,
          hourly['uv_index'][i],
        ),
      );
    }
    return Weather._(
      current['temperature_2m'],
      current['apparent_temperature'],
      current['relative_humidity_2m'],
      current['wind_speed_10m'],
      current['pressure_msl'],
      current['weather_code'],
      current['is_day'] == 1,
      time,
      daily['sunrise'][0],
      daily['sunset'][0],
      hours,
      days,
    );
  }
}

class Hour {
  final DateTime time;
  final num temperature;
  final int code;
  final bool isDay;
  final num? uv;
  const Hour(this.time, this.temperature, this.code, this.isDay, this.uv);
}

class DailyForecast {
  final DateTime date;
  final int code;
  final num low, high;
  const DailyForecast(this.date, this.code, this.low, this.high);
}

String degrees(num celsius, bool fahrenheit) =>
    '${(fahrenheit ? celsius * 1.8 + 32 : celsius).round()}°';

String describeWeather(int code) => switch (code) {
  0 => 'Clear sky',
  1 => 'Mainly clear',
  2 => 'Partly cloudy',
  3 => 'Overcast',
  45 || 48 => 'Fog',
  51 || 53 || 55 => 'Drizzle',
  56 || 57 => 'Freezing drizzle',
  61 => 'Light rain',
  63 => 'Moderate rain',
  65 => 'Heavy rain',
  66 || 67 => 'Freezing rain',
  71 || 73 || 75 => 'Snow',
  77 => 'Snow grains',
  80 || 81 || 82 => 'Rain showers',
  85 || 86 => 'Snow showers',
  95 => 'Thunderstorm',
  96 || 99 => 'Thunderstorm with hail',
  _ => 'Unknown condition',
};

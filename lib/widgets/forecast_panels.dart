import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/weather.dart';
import 'forecast_tile.dart';
import 'glass.dart';

class ForecastPanels extends StatelessWidget {
  final Weather weather;
  final bool fahrenheit;
  const ForecastPanels(this.weather, this.fahrenheit, {super.key});

  @override
  Widget build(BuildContext context) {
    final days = weather.forecast;
    final low = days.map((day) => day.low).reduce(min);
    final high = days.map((day) => day.high).reduce(max);
    final week = Glass(
      Column(
        children: [
          const Caption(Icons.calendar_month_rounded, '7-day forecast'),
          const SizedBox(height: 10),
          for (final day in days) ...[
            if (day != days.first)
              const Divider(height: 1, color: Colors.white12),
            ForecastTile(day, day == days.first, fahrenheit, low, high),
          ],
        ],
      ),
    );
    final details = _Details(weather, fahrenheit);
    return Column(
      children: [
        _Hourly(weather, fahrenheit, key: ValueKey(weather)),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, box) => box.maxWidth >= 740
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: week),
                    const SizedBox(width: 16),
                    Expanded(child: details),
                  ],
                )
              : Column(children: [week, const SizedBox(height: 16), details]),
        ),
      ],
    );
  }
}

class _Hourly extends StatefulWidget {
  final Weather weather;
  final bool fahrenheit;
  const _Hourly(this.weather, this.fahrenheit, {super.key});
  @override
  State<_Hourly> createState() => _HourlyState();
}

class _HourlyState extends State<_Hourly> {
  final controller = ScrollController();
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void scroll(int direction) {
    final position = controller.position;
    controller.animateTo(
      (position.pixels + direction * position.viewportDimension * .9).clamp(
        0.0,
        position.maxScrollExtent,
      ),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hours = widget.weather.hours;
    return Glass(
      Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Caption(Icons.schedule_rounded, 'Hourly forecast'),
              ),
              for (final direction in [-1, 1])
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: direction == 1 ? 'Later hours' : 'Earlier hours',
                  onPressed: () => scroll(direction),
                  icon: Icon(
                    direction == 1 ? Icons.chevron_right : Icons.chevron_left,
                    size: 20,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            controller: controller,
            scrollDirection: Axis.horizontal,
            child: RepaintBoundary(
              child: Row(
                children: [
                  for (final hour in hours)
                    Container(
                      width: max(
                        68.0,
                        MediaQuery.textScalerOf(context).scale(57),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: hour == hours.first
                          ? BoxDecoration(
                              color: Colors.white12,
                              borderRadius: BorderRadius.circular(18),
                            )
                          : null,
                      child: Column(
                        children: [
                          Text(
                            hour == hours.first
                                ? 'Now'
                                : '${hour.time.hour.toString().padLeft(2, '0')}:00',
                            style: const TextStyle(color: muted, fontSize: 13),
                          ),
                          const SizedBox(height: 10),
                          Tooltip(
                            message: describeWeather(hour.code),
                            child: WeatherIcon(
                              hour.code,
                              day: hour.isDay,
                              size: 29,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            degrees(
                              hour == hours.first
                                  ? widget.weather.temperature
                                  : hour.temperature,
                              widget.fahrenheit,
                            ),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      inset: 14,
    );
  }
}

class _Details extends StatelessWidget {
  final Weather weather;
  final bool fahrenheit;
  const _Details(this.weather, this.fahrenheit);

  String clock(String? time) => time == null ? '—' : time.split('T').last;

  @override
  Widget build(BuildContext context) {
    final uv = weather.hours.first.uv;
    final metrics = [
      (
        Icons.thermostat_rounded,
        'Feels like',
        degrees(weather.feelsLike, fahrenheit),
      ),
      (Icons.water_drop_outlined, 'Humidity', '${weather.humidity.round()}%'),
      (Icons.air_rounded, 'Wind', '${weather.windSpeed.round()} km/h'),
      (Icons.wb_sunny_outlined, 'UV index', uv?.toStringAsFixed(1) ?? '—'),
      (Icons.wb_twilight_rounded, 'Sunrise', clock(weather.sunrise)),
      (Icons.nights_stay_outlined, 'Sunset', clock(weather.sunset)),
      (Icons.speed_rounded, 'Pressure', '${weather.pressure.round()} hPa'),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final columns =
            box.maxWidth < 300 ||
                MediaQuery.textScalerOf(context).scale(14) > 22
            ? 1
            : 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final metric in metrics)
              SizedBox(
                width: columns == 1 || metric == metrics.last
                    ? box.maxWidth
                    : (box.maxWidth - 12) / 2,
                child: Glass(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Caption(metric.$1, metric.$2),
                      const SizedBox(height: 9),
                      Text(
                        metric.$3,
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  inset: 15,
                ),
              ),
          ],
        );
      },
    );
  }
}

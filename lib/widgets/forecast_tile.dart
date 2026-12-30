import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/weather.dart';
import 'glass.dart';

class ForecastTile extends StatelessWidget {
  final DailyForecast day;
  final bool today, fahrenheit;
  final num minimum, maximum;
  const ForecastTile(
    this.day,
    this.today,
    this.fahrenheit,
    this.minimum,
    this.maximum, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final range = max(1, maximum - minimum);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              today ? 'Today' : names[day.date.weekday - 1],
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Tooltip(
            message: describeWeather(day.code),
            child: WeatherIcon(day.code, size: 26),
          ),
          Expanded(
            flex: 2,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                degrees(day.low, fahrenheit),
                style: const TextStyle(color: muted),
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: LayoutBuilder(
              builder: (context, box) {
                // Each day uses the same temperature scale across the week.
                final scale = max(0.0, box.maxWidth - 6) / range;
                return Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.white12,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: (day.low - minimum) * scale,
                        width: 6 + (day.high - day.low) * scale,
                        top: 0,
                        bottom: 0,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            gradient: const LinearGradient(
                              colors: [
                                accent,
                                Color(0xffffdd87),
                                Color(0xffffa77e),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Expanded(
            flex: 2,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                degrees(day.high, fahrenheit),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'screens/weather_screen.dart';

void main() => runApp(const WeatherApp());

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Solace',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xff0d1c32),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff9ce5ff),
        brightness: Brightness.dark,
      ),
      iconTheme: const IconThemeData(color: Colors.white),
    ),
    home: const WeatherScreen(),
  );
}

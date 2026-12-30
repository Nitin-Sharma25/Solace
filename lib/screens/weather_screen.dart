import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/city.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';
import '../services/preferences.dart';
import '../services/location_service.dart';
import '../themes/sky.dart';
import '../widgets/forecast_panels.dart';
import '../widgets/glass.dart';
import 'city_picker.dart';

class WeatherScreen extends StatefulWidget {
  final WeatherService? service;
  final Future<City> Function() locate;
  const WeatherScreen({super.key, this.service, this.locate = locateCity});
  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  late final service = widget.service ?? WeatherService();
  Preferences? preferences;
  City city = const City('London, United Kingdom', 51.50853, -0.12574);
  Weather? weather;
  List<City> saved = [];
  bool fahrenheit = false, loading = true, usingGps = false;
  String? error;
  City? retryCity;
  bool retryGps = false;

  @override
  void initState() {
    super.initState();
    restore();
  }

  @override
  void dispose() {
    if (widget.service == null) service.close();
    super.dispose();
  }

  Future<void> restore() async {
    try {
      final store = Preferences(await SharedPreferences.getInstance());
      if (!mounted) return;
      preferences = store;
      fahrenheit = store.fahrenheit;
      saved = store.cities;
      final snapshot = store.snapshot;
      if (snapshot != null) {
        final cached = Weather.fromJson(snapshot['weather']);
        city = City.fromJson(snapshot['city']);
        weather = cached;
      }
    } catch (_) {
      // A corrupt cache should never prevent a fresh request.
    }
    if (mounted) await load(city);
  }

  Future<void> persist(Future<bool>? write) async {
    try {
      if (write != null && await write) return;
    } catch (_) {
      // Private browsing and storage quotas can prevent writes.
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Local storage unavailable. Changes will last for this session.',
          ),
        ),
      );
    }
  }

  Future<void> load(City target, {bool gps = false}) async {
    setState(() {
      loading = true;
      retryCity = target;
      retryGps = gps;
      error = null;
    });
    var locating = gps;
    try {
      final selected = gps ? await widget.locate() : target;
      if (!mounted) return;
      locating = false;
      final data = await service.fetchWeather(selected);
      if (!mounted) return;
      final fresh = Weather.fromJson(data);
      // Replace both together only after parsing succeeds.
      setState(() {
        city = selected;
        weather = fresh;
        usingGps = gps;
      });
      if (!gps) await persist(preferences?.cache(selected, data));
    } on WeatherException catch (e) {
      if (mounted) setState(() => error = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => error = locating
              ? 'Location unavailable. Check permissions or search for a city.'
              : 'Forecast unavailable. Try again shortly.',
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void bookmark(City item) {
    setState(() {
      if (saved.any((entry) => entry.key == item.key)) {
        saved.removeWhere((entry) => entry.key == item.key);
      } else {
        saved.add(item);
      }
    });
    persist(preferences?.saveCities(saved));
  }

  Future<void> pickCity() async {
    final selected = await showModalBottomSheet<City>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: const Color(0xff172b46),
      builder: (_) => CityPicker(service, saved, bookmark),
    );
    if (selected != null && mounted) await load(selected);
  }

  Future<void> refresh() async {
    if (!loading) await load(city, gps: usingGps);
  }

  Widget toolbar(bool wide) {
    final marked = saved.any((entry) => entry.key == city.key);
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            'assets/branding/solace-mark.png',
            width: 40,
            height: 40,
            semanticLabel: 'Solace',
            excludeFromSemantics: wide,
          ),
        ),
        const SizedBox(width: 10),
        if (wide) ...[
          const Text(
            'SOLACE',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              letterSpacing: 3,
            ),
          ),
        ],
        Expanded(
          child: Align(
            alignment: wide ? Alignment.centerRight : Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: loading ? null : pickCity,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.white12,
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              icon: const Icon(Icons.search_rounded, size: 21),
              label: Text(
                wide ? 'Search & saved cities' : 'Cities',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: 'Use my location',
          onPressed: loading ? null : () => load(city, gps: true),
          icon: Icon(Icons.near_me_rounded, color: usingGps ? accent : null),
        ),
        if (!usingGps)
          IconButton(
            tooltip: marked ? 'Remove bookmark' : 'Save city',
            onPressed: loading ? null : () => bookmark(city),
            icon: Icon(
              marked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            ),
          ),
        if (wide)
          IconButton(
            tooltip: 'Refresh',
            onPressed: loading ? null : refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
        TextButton(
          onPressed: loading
              ? null
              : () {
                  setState(() => fahrenheit = !fahrenheit);
                  persist(preferences?.setUnit(fahrenheit));
                },
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: Colors.white12,
            minimumSize: const Size(48, 40),
          ),
          child: Text(
            fahrenheit ? '°F' : '°C',
            style: const TextStyle(fontSize: 17),
          ),
        ),
      ],
    );
  }

  Widget hero(Weather data, bool wide) {
    final label = city.label.split(', ');
    final today = data.forecast.first;
    final time = data.time.toIso8601String().substring(11, 16);
    return DefaultTextStyle.merge(
      style: const TextStyle(
        color: Colors.white,
        shadows: [Shadow(color: Colors.black54, blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.first,
            style: TextStyle(
              fontSize: wide ? 42 : 34,
              fontWeight: FontWeight.w600,
              letterSpacing: -1,
            ),
          ),
          Text(
            [if (label.length > 1) label.last, '$time local'].join('  ·  '),
            style: const TextStyle(fontSize: 15),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              degrees(data.temperature, fahrenheit),
              style: TextStyle(
                fontSize: wide ? 112 : 96,
                height: 1.08,
                letterSpacing: -5,
                fontWeight: FontWeight.w300,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              WeatherIcon(data.code, day: data.isDay, size: 32),
              Text(
                describeWeather(data.code),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'H ${degrees(today.high, fahrenheit)}   L ${degrees(today.low, fahrenheit)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = weather;
    final wide =
        MediaQuery.sizeOf(context).width >= 800 &&
        MediaQuery.textScalerOf(context).scale(14) < 20;
    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: wide ? 660 : 610,
            child: RepaintBoundary(child: Sky(data)),
          ),
          SafeArea(
            child: RefreshIndicator(
              onRefresh: refresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: wide ? 36 : 16,
                  vertical: 14,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1050),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        toolbar(wide),
                        if (loading)
                          const LinearProgressIndicator(minHeight: 2),
                        const SizedBox(height: 24),
                        if (error != null)
                          Glass(
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(error!),
                                if (data != null)
                                  Text(
                                    'Showing last result for ${city.label} · ${data.time.toString().substring(0, 16)}',
                                  ),
                                TextButton(
                                  onPressed: () =>
                                      load(retryCity ?? city, gps: retryGps),
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        if (data == null && loading)
                          const Padding(
                            padding: EdgeInsets.only(top: 100),
                            child: Center(child: Text('Getting the forecast…')),
                          ),
                        if (data != null) ...[
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 350),
                            child: Align(
                              key: ValueKey('${city.key}$fahrenheit'),
                              alignment: Alignment.centerLeft,
                              child: hero(data, wide),
                            ),
                          ),
                          const SizedBox(height: 28),
                          ForecastPanels(data, fahrenheit),
                        ],
                        const SizedBox(height: 20),
                        const Center(
                          child: SelectableText(
                            'Weather by Open-Meteo  ·  open-meteo.com',
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../models/city.dart';
import '../services/weather_service.dart';
import '../widgets/glass.dart';

class CityPicker extends StatefulWidget {
  final WeatherService service;
  final List<City> saved;
  final ValueChanged<City> remove;
  const CityPicker(this.service, this.saved, this.remove, {super.key});

  @override
  State<CityPicker> createState() => _CityPickerState();
}

class _CityPickerState extends State<CityPicker> {
  final input = TextEditingController();
  List<City> results = [];
  bool searching = false;
  String? error;

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Future<void> search() async {
    if (searching) return;
    final name = input.text.trim();
    setState(() {
      error = name.length < 2 ? 'Enter at least two letters.' : null;
      results = [];
      searching = error == null;
    });
    if (!searching) return;
    FocusScope.of(context).unfocus();
    try {
      final matches = await widget.service.search(name);
      if (mounted) setState(() => results = matches);
    } on WeatherException catch (e) {
      if (mounted) setState(() => error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => error = 'Search unavailable. Please try again.');
      }
    } finally {
      if (mounted) setState(() => searching = false);
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          TextField(
            controller: input,
            enabled: !searching,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => search(),
            decoration: InputDecoration(
              hintText: 'Search for a city',
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
              suffixIcon: IconButton(
                tooltip: 'Search',
                onPressed: search,
                icon: const Icon(Icons.search),
              ),
            ),
          ),
          if (searching) const LinearProgressIndicator(),
          if (error != null)
            Padding(padding: const EdgeInsets.all(16), child: Text(error!)),
          if (results.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Caption(Icons.place_outlined, 'Results'),
            for (final city in results)
              ListTile(
                title: Text(city.label),
                onTap: () => Navigator.pop(context, city),
                trailing: const Icon(Icons.chevron_right),
              ),
          ],
          const SizedBox(height: 20),
          const Caption(Icons.bookmark_border_rounded, 'Saved cities'),
          if (widget.saved.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Text(
                'Tap the bookmark on a forecast to save it here.',
                style: TextStyle(color: muted),
              ),
            ),
          for (final city in widget.saved)
            ListTile(
              title: Text(city.label),
              onTap: () => Navigator.pop(context, city),
              trailing: IconButton(
                tooltip: 'Remove city',
                icon: const Icon(Icons.bookmark_rounded, color: accent),
                onPressed: () {
                  widget.remove(city);
                  setState(() {});
                },
              ),
            ),
        ],
      ),
    ),
  );
}

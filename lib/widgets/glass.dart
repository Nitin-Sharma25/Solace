import 'package:material_ui/material_ui.dart';

const muted = Color(0xffcad9ec);
const accent = Color(0xff9ce5ff);

class Glass extends StatelessWidget {
  final Widget child;
  final double inset;
  const Glass(this.child, {super.key, this.inset = 18});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(25);
    // A translucent tint keeps the glass effect without sampling and blurring
    // the moving background for every card on every scroll frame.
    return RepaintBoundary(
      child: Container(
        padding: EdgeInsets.all(inset),
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: Colors.white.withValues(alpha: .16)),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xd52c435f), Color(0xdc192d48)],
          ),
        ),
        child: child,
      ),
    );
  }
}

class Caption extends StatelessWidget {
  final IconData icon;
  final String text;
  const Caption(this.icon, this.text, {super.key});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 17, color: accent),
      const SizedBox(width: 8),
      Flexible(
        child: Text(
          text.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            color: muted,
          ),
        ),
      ),
    ],
  );
}

class WeatherIcon extends StatelessWidget {
  final int code;
  final bool day;
  final double size;
  const WeatherIcon(this.code, {super.key, this.day = true, this.size = 32});

  @override
  Widget build(BuildContext context) {
    final cloudy = code >= 1;
    final snow = (code >= 71 && code <= 77) || code == 85 || code == 86;
    final symbol = code >= 95
        ? Icons.bolt_rounded
        : snow
        ? Icons.ac_unit_rounded
        : Icons.water_drop_rounded;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (code <= 2)
            Positioned(
              right: 0,
              top: 0,
              child: Icon(
                day ? Icons.wb_sunny_rounded : Icons.nightlight_round,
                color: day ? const Color(0xffffd26e) : const Color(0xffc7d6ff),
                size: size * (cloudy ? 0.69 : 1),
              ),
            ),
          if (cloudy)
            Positioned(
              left: 0,
              top: code <= 2 ? size * .18 : 0,
              child: Icon(
                code == 45 || code == 48 ? Icons.foggy : Icons.cloud_rounded,
                color: const Color(0xffd7ebff),
                size: size * (code <= 2 ? 0.82 : 1),
              ),
            ),
          if (code >= 51)
            Positioned(
              bottom: -size * .06,
              left: size * .34,
              child: Icon(
                symbol,
                color: code >= 95 ? Colors.amberAccent : accent,
                size: size * .37,
              ),
            ),
        ],
      ),
    );
  }
}

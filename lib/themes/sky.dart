import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/weather.dart';

// The horizon stays behind the hero, even on very tall screens.
class Sky extends StatelessWidget {
  final Weather? weather;
  const Sky(this.weather, {super.key});

  @override
  Widget build(BuildContext context) {
    final night = !(weather?.isDay ?? false);
    final code = weather?.code ?? 0;
    final wet = code >= 51;
    final colors = night
        ? [0xff101834, 0xff414681, 0xffb986aa, 0xff263251, 0xff101a32]
        : wet || code == 45 || code == 48
        ? [0xff223955, 0xff698ba3, 0xffbed2db, 0xff345571, 0xff10243e]
        : [0xff164677, 0xff519cd1, 0xffffcfaa, 0xff376798, 0xff112a4a];
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 700),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: colors.map(Color.new).toList(),
              stops: const [0, .32, .54, .69, 1],
            ),
          ),
        ),
        // Keep the detailed scenery out of the animated gradient's repaints.
        RepaintBoundary(
          child: CustomPaint(painter: _Landscape(night, code), isComplex: true),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0x75051530), Color(0x47051530), Color(0x00051530)],
              stops: [0, .47, .78],
            ),
          ),
        ),
      ],
    );
  }
}

class _Landscape extends CustomPainter {
  final bool night;
  final int code;
  _Landscape(this.night, this.code);

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(48);
    final w = size.width, h = size.height;
    final paint = Paint();
    final orb = Offset(w * .77, h * .318);
    final radius = min(w * .074, 49.0);
    if (night) {
      for (var i = 0; i < 130; i++) {
        paint.color = Colors.white.withValues(alpha: random.nextDouble() * .8);
        canvas.drawCircle(
          Offset(random.nextDouble() * w, random.nextDouble() * h * .46),
          random.nextDouble() * 1.4,
          paint,
        );
      }
    }
    if (code < 3) {
      final light = night ? const Color(0xffedf9ff) : const Color(0xfffff1b2);
      paint.shader = RadialGradient(colors: [light, light.withValues(alpha: 0)])
          .createShader(Rect.fromCircle(center: orb, radius: radius * 3.4));
      canvas.drawCircle(orb, radius * 3.4, paint);
      paint
        ..shader = null
        ..color = light;
      canvas.drawCircle(orb, radius, paint);
    }
    // Wisps of cloud in front of the sun or moon.
    for (var i = 0; i < (code >= 2 ? 42 : 12); i++) {
      final x = random.nextDouble() * w,
          y = (.17 + random.nextDouble() * .29) * h;
      paint
        ..color = Colors.white.withValues(alpha: night ? 0.06 : .14)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, y),
          width: 60 + random.nextDouble() * 180,
          height: random.nextDouble() * 22,
        ),
        paint,
      );
    }
    paint.maskFilter = null;
    // Several ridgelines with decreasing atmospheric haze.
    for (var layer = 0; layer < 4; layer++) {
      final ridge = Path()..moveTo(0, h);
      final points = <Offset>[];
      for (var x = 0.0; x < w + 4; x += 3) {
        final t = x / w;
        final y =
            h *
                (.43 +
                    layer * .055 +
                    .09 * sin(pi * t) +
                    .047 * sin(t * 11 + layer * 2) +
                    .022 * sin(t * 21 + layer) +
                    .009 * sin(t * 53)) +
            random.nextDouble() * 3;
        points.add(Offset(x, y));
        ridge.lineTo(x, y);
      }
      ridge.lineTo(w, h);
      paint.color = Color.lerp(
        night ? const Color(0xff726698) : const Color(0xff7895b6),
        night ? const Color(0xff101a32) : const Color(0xff122e4a),
        layer / 3,
      )!;
      canvas.drawPath(ridge, paint);
      if (layer >= 2) {
        final trees = Path();
        for (final point in points) {
          final height = (4 + random.nextDouble() * 23) * (layer - 1);
          for (var j = 0; j < 3; j++) {
            final base = point.dy + 2 - height * j * .21;
            final half = height * (.18 - j * .035);
            trees
              ..moveTo(point.dx - half, base)
              ..lineTo(point.dx, base - height * .58)
              ..lineTo(point.dx + half, base)
              ..close();
          }
        }
        canvas.drawPath(trees, paint);
      }
    }
    if (code >= 51) {
      final snow = (code >= 71 && code <= 77) || code == 85 || code == 86;
      paint.color = Colors.white38;
      for (var i = 0; i < w / 3; i++) {
        final p = Offset(
          random.nextDouble() * w,
          random.nextDouble() * h * .69,
        );
        if (snow) {
          canvas.drawCircle(p, random.nextDouble() * 2, paint);
        } else {
          canvas.drawLine(p, p + const Offset(-3, 9), paint);
        }
      }
    }
    paint.shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Colors.transparent, Color(0xff0d1c32)],
      stops: [.48, 1],
    ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(_Landscape old) => old.night != night || old.code != code;
}

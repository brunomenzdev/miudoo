import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'field.dart';
import 'local_pt.dart';
import 'practice.dart';

const leafLight = Color(0xff829a73),
    leafDark = Color(0xff4f7050),
    gardenSun = Color(0xffe8a15c),
    gardenTrack = Color(0xffe6e3cf),
    _sky = Color(0xfff6e7c6),
    _clay = Color(0xffbc8955),
    _ridge = Color(0xffb9c6a0);
const _turn = pi * 2;
const _size = Size(390, 272);
const _positions = [
  Offset(196, 174),
  Offset(130, 164),
  Offset(262, 174),
  Offset(70, 184),
  Offset(320, 194),
  Offset(30, 206),
  Offset(360, 146),
  Offset(94, 125),
];

class GardenScene extends StatefulWidget {
  const GardenScene({
    super.key,
    required this.garden,
    required this.journeys,
    required this.growing,
    required this.still,
  });
  final Garden garden;
  final List<String> journeys;
  final String? growing;
  final bool still;
  @override
  State<GardenScene> createState() => _GardenSceneState();
}

class _GardenSceneState extends State<GardenScene>
    with SingleTickerProviderStateMixin {
  late final clock = AnimationController.unbounded(vsync: this);
  Timer? ambient;
  _Touch? touch;

  @override
  void initState() {
    super.initState();
    start();
  }

  void start() {
    ambient?.cancel();
    clock.stop();
    touch = null;
    if (widget.still) return;
    clock.value = 0;
    play(3);
  }

  // One butterfly flight per cycle, with a short rest between flights.
  void play(int seconds) {
    clock
        .animateTo(clock.value + seconds, duration: Duration(seconds: seconds))
        .then((_) {
          ambient = Timer(const Duration(milliseconds: 220), () => play(12));
        });
  }

  @override
  void didUpdateWidget(GardenScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.still != widget.still ||
        oldWidget.garden.practices != widget.garden.practices) {
      start();
    }
  }

  @override
  void dispose() {
    ambient?.cancel();
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: LocalPt.gardenDescription(widget.garden),
    excludeSemantics: true,
    child: RepaintBoundary(
      child: AspectRatio(
        aspectRatio: _size.aspectRatio,
        child: LayoutBuilder(
          builder: (_, box) {
            final scale = box.maxWidth / _size.width;
            final plants = <_Plant>[];
            // Additional journeys share a cluster without hiding their growth.
            for (final (i, name) in widget.journeys.indexed) {
              final slot = i % _positions.length;
              final cluster = slot < plants.length ? plants[slot] : null;
              final plant = _Plant(
                _positions[slot],
                (cluster?.count ?? 0) + widget.garden.growth(name),
                cluster?.flowered == true || widget.garden.flowered(name),
                cluster?.growing == true || name == widget.growing,
              );
              if (cluster == null) {
                plants.add(plant);
              } else {
                plants[slot] = plant;
              }
            }
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: widget.still
                  ? null
                  : (event) {
                      final point = event.localPosition / scale;
                      final nearest = plants
                          .where(
                            (p) =>
                                (p.head - point).distance <=
                                max(26, 24 / scale),
                          )
                          .firstOrNull;
                      if (nearest != null) HapticFeedback.lightImpact();
                      setState(
                        () => touch = _Touch(
                          nearest?.head ??
                              Offset(
                                point.dx.clamp(16, 374),
                                point.dy.clamp(158, 252),
                              ),
                          nearest != null,
                          clock.value,
                        ),
                      );
                    },
              child: CustomPaint(
                painter: _Scene(clock, plants, widget.still, touch),
              ),
            );
          },
        ),
      ),
    ),
  );
}

class _Plant {
  const _Plant(this.head, this.count, this.flowered, this.growing);
  final Offset head;
  final int count;
  final bool flowered, growing;
}

class _Touch {
  const _Touch(this.point, this.plant, this.time);
  final Offset point;
  final bool plant;
  final double time;
}

class _Scene extends CustomPainter {
  _Scene(this.clock, this.plants, this.still, this.touch)
    : super(repaint: clock);
  final AnimationController clock;
  final List<_Plant> plants;
  final bool still;
  final _Touch? touch;
  final brush = Paint()..strokeCap = StrokeCap.round;
  Paint fill(Color color) => brush
    ..style = PaintingStyle.fill
    ..color = color;
  Paint stroke(Color color, double width) => brush
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..color = color;

  @override
  bool shouldRepaint(_Scene old) =>
      old.plants != plants || old.still != still || old.touch != touch;

  @override
  void paint(Canvas c, Size size) {
    final elapsed = clock.value;
    final t = still ? 0.0 : elapsed;
    final tap = touch;
    final age = t - (tap?.time ?? 0);
    c.scale(size.width / _size.width);
    final bounds = Offset.zero & _size;
    c.clipRect(bounds);
    c.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_sky, paper],
        ).createShader(bounds),
    );
    c.save();
    c.translate(305, 62);
    c.rotate(t * _turn / 40);
    for (int i = 0; i < 8; i++) {
      c.drawLine(
        const Offset(0, 46),
        const Offset(0, 56),
        stroke(gardenSun, 3),
      );
      c.rotate(pi / 4);
    }
    c.drawCircle(Offset.zero, 30, fill(gardenSun));
    c.restore();

    void hill(Path path, Color color) => c.drawPath(
      path
        ..lineTo(390, 272)
        ..lineTo(0, 272)
        ..close(),
      fill(color),
    );
    hill(
      Path()
        ..moveTo(0, 150)
        ..quadraticBezierTo(90, 110, 190, 140)
        ..quadraticBezierTo(290, 170, 390, 120),
      _ridge,
    );
    hill(
      Path()
        ..moveTo(0, 185)
        ..quadraticBezierTo(110, 150, 220, 178)
        ..quadraticBezierTo(330, 206, 390, 165),
      leafLight,
    );
    hill(
      Path()
        ..moveTo(0, 220)
        ..quadraticBezierTo(120, 195, 230, 214)
        ..quadraticBezierTo(340, 233, 390, 205),
      leafDark,
    );
    hill(
      Path()
        ..moveTo(0, 246)
        ..quadraticBezierTo(130, 232, 390, 244),
      green,
    );

    if (plants.isEmpty) {
      const seed = Offset(195, 230);
      halo(c, seed, t);
      c.drawOval(
        Rect.fromCenter(center: seed, width: 13, height: 19),
        fill(gardenSun),
      );
    } else {
      for (int i = plants.length - 1; i >= 0; i--) {
        final p = plants[i];
        final reveal = still
            ? 1.0
            : ((t - (p.growing ? 0 : i * .2)) / (p.growing ? 1.2 : .9)).clamp(
                0.0,
                1.0,
              );
        final wiggle = tap?.point == p.head && age >= 0 && age < 1
            ? .24 * sin(age * _turn * 3) * (1 - age)
            : 0.0;
        if (i == 0) halo(c, p.head, t);
        c.save();
        c.translate(p.head.dx, 236);
        c.rotate(
          wiggle + (still ? 0 : .052 * sin(t * _turn / (3.6 + i % 5 * .4) + i)),
        );
        c.scale(Curves.easeOutBack.transform(reveal));
        plant(c, p, i);
        c.restore();
        if (p.growing && reveal < 1) burst(c, p.head, reveal, gardenSun, 8);
      }
    }

    if (!still) {
      for (final (i, x) in [60.0, 150.0, 270.0, 340.0].indexed) {
        final phase = (t / 7 + i * .31) % 1;
        c.drawCircle(
          Offset(x, 240 - phase * 120),
          2 + i % 3 * .5,
          fill(paper.withValues(alpha: sin(pi * phase))),
        );
      }
      if (tap != null && age >= 0 && age < 1) {
        if (tap.plant) {
          burst(c, tap.point, age, paper, 4);
        } else {
          c.save();
          c.translate(tap.point.dx, tap.point.dy);
          if (age < .35) {
            c.drawCircle(
              Offset(0, -60 * (1 - pow(age / .35, 2).toDouble())),
              5,
              fill(gardenSun),
            );
          } else {
            c.scale(sin((age - .35) * pi / .65));
            c.drawLine(Offset.zero, const Offset(0, -17), stroke(green, 3));
            leaf(c, 0, -8, -14, green);
            leaf(c, 0, -14, 14, leafDark);
          }
          c.restore();
        }
      }
    }
    final flight = t * _turn / 12;
    c.save();
    c.translate(
      125 - 85 * cos(flight),
      100 + 10 * cos(flight) - 20 * sin(flight),
    );
    c.scale(still ? 1 : .68 + .32 * cos(t * _turn / .7), 1);
    for (final x in [-5.0, 5.0]) {
      c.drawOval(
        Rect.fromCenter(center: Offset(x, 0), width: 12, height: 18),
        fill(_clay),
      );
    }
    c.drawLine(const Offset(0, -5), const Offset(0, 6), stroke(ink, 2));
    c.restore();
  }

  void halo(Canvas c, Offset center, double t) {
    final phase = still ? .5 : (t / 2.4) % 1;
    c.drawCircle(
      center,
      18 + 36 * phase,
      stroke(gardenSun.withValues(alpha: 1 - phase), 3),
    );
  }

  void burst(Canvas c, Offset center, double v, Color color, int count) {
    for (int i = 0; i < count; i++) {
      final angle = i * _turn / count + .5;
      c.drawCircle(
        center +
            Offset.fromDirection(angle, 8 + v * 42) +
            Offset(0, 18 * v * v),
        4 * (1 - v),
        fill(color),
      );
    }
  }

  void leaf(Canvas c, double x, double y, double dx, Color color) {
    final h = dx.abs() * .88;
    c.drawPath(
      Path()
        ..moveTo(x, y)
        ..relativeQuadraticBezierTo(dx * .85, -h * .15, dx, -h)
        ..relativeQuadraticBezierTo(-dx * .8, 0, -dx, h),
      fill(color),
    );
  }

  void plant(Canvas c, _Plant p, int i) {
    final height = 236 - p.head.dy;
    final size = i == 0 ? 1.5 : 1.2 - i * .06;
    c.drawLine(Offset.zero, Offset(0, -height), stroke(green, i == 0 ? 4 : 3));
    final pairs = min(3, 1 + (p.count - 1) ~/ 2);
    for (int j = 0; j < pairs; j++) {
      final y = -height * (.64 - j * .18);
      final width = min(height * .48, 20 * size) / (1 + j * .42);
      leaf(c, 0, y, width, leafDark);
      if (p.count > 2 * j + 1) {
        leaf(c, 0, y + 8, -width, i == 0 ? leafLight : green);
      }
    }
    c.translate(0, -height);
    c.scale(size);
    if (p.flowered) {
      for (int j = 0; j < 5; j++) {
        c.drawOval(
          const Rect.fromLTWH(-5, -17, 10, 16),
          fill(
            i == 0
                ? gardenSun
                : i.isEven
                ? _clay
                : rust,
          ),
        );
        c.rotate(_turn / 5);
      }
      c.drawCircle(Offset.zero, 4, fill(paper));
    } else {
      c.drawCircle(Offset.zero, 4, fill(leafDark));
    }
    // Group repeated visits into seed heads around the same plant.
    final more = max(0, p.count - 6);
    for (int j = 0; j < min(more, 12); j++) {
      final grouped = more ~/ 12 + (j < more % 12 ? 1 : 0);
      c.drawCircle(
        Offset.fromDirection(j * _turn / 12, 21),
        2.2 + grouped % 4 * .45,
        fill(grouped.isEven ? rust : paper),
      );
    }
  }
}

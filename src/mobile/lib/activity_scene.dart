import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'activity_motion.dart';
import 'catalog.dart';
import 'field.dart';
import 'routine_art.dart';
import 'local_pt.dart';

enum ActivityRoutine {
  morning(RoutineScene.morning),
  night(RoutineScene.night),
  play(RoutineScene.play),
  walk(RoutineScene.walk),
  window(RoutineScene.window),
  home(RoutineScene.home),
  dress(RoutineScene.dress),
  meal(RoutineScene.meal),
  bath(RoutineScene.bath),
  arrival(null),
  farewell(null),
  book(null);

  const ActivityRoutine(this.base);
  final RoutineScene? base;
  IconData get icon => switch (this) {
    arrival => Icons.door_front_door_outlined,
    farewell => Icons.waving_hand_outlined,
    book => Icons.menu_book_outlined,
    _ => base!.icon,
  };

  static ActivityRoutine from(String routine) {
    final name = routine.trim().toLowerCase();
    if (name == LocalPt.arrival) return arrival;
    if (name == LocalPt.farewell) return farewell;
    if (LocalPt.bedtime.contains(name)) return night;
    if (LocalPt.meals.contains(name)) return meal;
    if (LocalPt.baths.contains(name)) return bath;
    final base = RoutineScene.forRoutine(name);
    return values.where((scene) => scene.base == base).firstOrNull ?? book;
  }
}

extension ActivityArt on Entry {
  ActivityRoutine get routineScene => ActivityRoutine.from(routine);
}

class ActivityScene extends StatelessWidget {
  const ActivityScene(
    this.scene, {
    super.key,
    this.quiet = false,
    this.celebration,
    this.phrase,
    this.repeat = false,
  });
  final ActivityRoutine scene;
  final bool quiet, repeat;
  final Animation<double>? celebration;
  final String? phrase;
  @override
  Widget build(BuildContext context) {
    Widget paint(Animation<double> time) => RepaintBoundary(
      child: CustomPaint(
        size: const Size(double.infinity, 200),
        painter: _Print(scene, time, quiet, phrase, repeat),
      ),
    );
    return ExcludeSemantics(
      child: ClipRect(
        child: AnimatedOpacity(
          opacity: quiet ? .64 : 1,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : settle,
          child: celebration != null
              ? paint(celebration!)
              : quiet || MediaQuery.disableAnimationsOf(context)
              ? paint(const AlwaysStoppedAnimation(.5))
              : ActivityMotion(loop: true, builder: paint),
        ),
      ),
    );
  }
}

class _Print extends CustomPainter {
  _Print(this.scene, this.clock, this.quiet, this.phrase, this.repeat)
    : super(repaint: clock);
  final ActivityRoutine scene;
  final Animation<double> clock;
  final bool quiet, repeat;
  final String? phrase;
  static const sun = Color(0xffe8a15c),
      honey = Color(0xfff7d58b),
      blue = Color(0xff97c8c6),
      sage = Color(0xff88a485),
      clay = Color(0xffbc6950);
  static final grain = List.generate(
    3200,
    (i) => Offset((i * 71.73 % 390), (i * i * 13.79 % 200)),
  );
  final pen = Paint()
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
  Paint fill(Color color) => pen
    ..style = PaintingStyle.fill
    ..color = color;
  Paint stroke(Color color, [double w = 1.5]) => pen
    ..style = PaintingStyle.stroke
    ..color = color
    ..strokeWidth = w;
  @override
  bool shouldRepaint(_Print old) =>
      scene != old.scene ||
      clock != old.clock ||
      quiet != old.quiet ||
      phrase != old.phrase ||
      repeat != old.repeat;

  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 390, size.height / 200);
    final t = clock.value, night = scene == ActivityRoutine.night;
    final sway = quiet ? 0.0 : sin(pi * (t - .5));
    final sky = night
        ? green
        : scene == ActivityRoutine.bath
        ? const Color(0xffdaedeb)
        : const Color(0xfff8e9ca);
    c.drawColor(sky, BlendMode.srcOver);
    void line(
      double x,
      double y,
      double a,
      double b, [
      Color col = green,
      double w = 1.5,
    ]) => c.drawLine(Offset(x, y), Offset(a, b), stroke(col, w));
    void dot(double x, double y, double r, Color color) =>
        c.drawCircle(Offset(x, y), r, fill(color));
    void shape(Path path, Color color) {
      c.drawPath(path, fill(color));
      c.drawPath(path, stroke(ink, 1.4));
    }

    void box(double x, double y, double w, double h, double r, Color color) =>
        shape(
          Path()..addRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x, y, w, h),
              Radius.circular(r),
            ),
          ),
          color,
        );
    void star(double x, double y, double r, Color color) {
      c.drawPath(
        Path()
          ..moveTo(x, y - r)
          ..quadraticBezierTo(x + 1, y - 1, x + r * .75, y)
          ..quadraticBezierTo(x + 1, y + 1, x, y + r)
          ..quadraticBezierTo(x - 1, y + 1, x - r * .75, y)
          ..quadraticBezierTo(x - 1, y - 1, x, y - r),
        fill(color),
      );
    }

    void block(double x, double y, Color color) {
      box(x, y, 37, 37, 4, color);
      star(x + 18, y + 18, 12, paper);
    }

    void book() {
      for (final d in [-1.0, 1.0]) {
        c.save();
        c.translate(193, 148);
        c.scale(d, 1);
        shape(
          Path()
            ..moveTo(0, 0)
            ..quadraticBezierTo(26, -14, 55, -6)
            ..lineTo(61, -63)
            ..quadraticBezierTo(26, -70, 0, -55)
            ..close(),
          paper,
        );
        for (int i = 0; i < 4; i++) {
          line(12, -44 + i * 8, 47, -50 + i * 8, sage);
        }
        c.restore();
      }
    }

    switch (scene) {
      case ActivityRoutine.window:
      case ActivityRoutine.morning:
      case ActivityRoutine.walk:
      case ActivityRoutine.home:
        final window = scene != ActivityRoutine.walk;
        if (window) {
          box(60, -20, 270, 162, 7, paper);
          box(72, -12, 246, 142, 3, const Color(0xfff9e2aa));
        }
        final x = scene == ActivityRoutine.morning ? 195.0 : 233.0;
        final y = scene == ActivityRoutine.morning ? 99.0 : 57.0;
        for (var i = 0; i < 30; i++) {
          final a = 2 * pi * i / 30;
          final r = 42 + 8 * (i % 3) + 3 * sway;
          if (y + sin(a) * r < 128) {
            line(
              x + cos(a) * 35,
              y + sin(a) * 35,
              x + cos(a) * r,
              y + sin(a) * r,
              clay,
              1.15,
            );
          }
        }
        dot(x, y, 30, sun);
        c.save();
        if (window) c.clipRect(const Rect.fromLTRB(73, 0, 317, 130));
        shape(
          Path()
            ..moveTo(0, 95)
            ..quadraticBezierTo(77, 54, 220, 124)
            ..quadraticBezierTo(303, 66, 390, 80)
            ..lineTo(390, 200)
            ..lineTo(0, 200)
            ..close(),
          sage,
        );
        shape(
          Path()
            ..moveTo(0, 160)
            ..quadraticBezierTo(185, 58, 390, 146)
            ..lineTo(390, 205)
            ..lineTo(0, 205)
            ..close(),
          green,
        );
        if (window) {
          line(127, 0, 127, 130);
          line(263, 0, 263, 130);
        }
        c.restore();
        if (window) box(46, 137, 298, 8, 3, paper);
        if (scene == ActivityRoutine.home) book();
        if (scene == ActivityRoutine.window) {
          for (final x in [153.0, 182.0]) {
            c.drawPath(
              Path()
                ..moveTo(x, 44)
                ..relativeQuadraticBezierTo(7, -2, 11, 5)
                ..relativeQuadraticBezierTo(4, -8, 12, -9),
              stroke(ink, 2),
            );
          }
        }
      case ActivityRoutine.night:
        dot(181, 83, 40, honey);
        dot(197, 68, 36, green);
        for (int i = 0; i < 12; i++) {
          star(23 + i * 31, 20 + i * 47 % 100, 5 + sway, honey);
        }
      case ActivityRoutine.bath:
        shape(
          Path()
            ..moveTo(100, 92)
            ..lineTo(288, 92)
            ..quadraticBezierTo(279, 162, 235, 162)
            ..lineTo(154, 162)
            ..quadraticBezierTo(109, 162, 100, 92),
          blue,
        );
        for (int i = 0; i < 14; i++) {
          dot(121 + i * 11, 87 - i * 17 % 35 + 3 * sway, 5 + i % 9, paper);
        }
        box(94, 89, 200, 12, 6, paper);
      case ActivityRoutine.meal:
        line(204, 121, 251, 42, rust, 7);
        c.drawOval(
          Rect.fromCenter(center: const Offset(254, 40), width: 22, height: 32),
          fill(rust),
        );
        shape(
          Path()
            ..moveTo(119, 86)
            ..lineTo(271, 86)
            ..quadraticBezierTo(256, 151, 197, 151)
            ..quadraticBezierTo(132, 151, 119, 86),
          clay,
        );
        line(126, 98, 264, 98, honey, 4);
      case ActivityRoutine.dress:
        shape(
          Path()
            ..moveTo(171, 43)
            ..quadraticBezierTo(195, 81, 219, 43)
            ..lineTo(264, 65)
            ..lineTo(247, 96)
            ..lineTo(230, 87)
            ..lineTo(230, 148)
            ..lineTo(160, 148)
            ..lineTo(160, 87)
            ..lineTo(143, 96)
            ..lineTo(126, 65)
            ..close(),
          sage,
        );
        star(195, 103, 24, paper);
      case ActivityRoutine.play:
        block(154, 108, clay);
        block(194, 108, sage);
        block(174, 70, sun);
        c.save();
        c.translate(242, 116);
        c.rotate(.46);
        box(-5, -47, 10, 72, 5, paper);
        dot(0, -48, 20, blue);
        star(0, -48, 12, paper);
        c.restore();
      case ActivityRoutine.arrival:
        box(139, 24, 112, 165, 4, paper);
        box(149, 34, 92, 154, 2, sage);
        box(165, 49, 60, 52, 3, honey);
        line(195, 49, 195, 101);
        line(165, 75, 225, 75);
        dot(222, 122, 7, rust);
      case ActivityRoutine.farewell:
        for (int i = 0; i < 5; i++) {
          c.save();
          c.translate(165 + i * 16, 158 - i * 28);
          c.rotate(.45);
          if (i.isOdd) c.scale(-1, 1);
          c.drawOval(
            Rect.fromCenter(center: const Offset(0, 0), width: 14, height: 24),
            fill(clay),
          );
          for (int j = 0; j < 4; j++) {
            dot(-7 + j * 5, -16 + j * .6, 3 - j * .4, clay);
          }
          c.restore();
        }
      case ActivityRoutine.book:
        book();
        block(228, 125, clay);
        block(263, 125, sage);
    }
    // A suspended mobile and scattered points of light.
    c.save();
    c.translate(night ? 276 : 340, -3);
    c.rotate(.055 * sway);
    final cord = night ? paper : ink;
    line(0, 0, 0, 24, cord, 1);
    line(-32, 24, 32, 24, cord, 1);
    for (int i = -1; i <= 1; i++) {
      final x = i * 30.0, y = i == 0 ? 79.0 : 56.0;
      line(x, 24, x, y, cord, 1);
      if (i == 0) {
        star(x, y, 15, sun);
      } else {
        dot(x, y, 7, i < 0 ? clay : blue);
      }
    }
    c.restore();
    for (int i = 0; i < 14; i++) {
      dot(8 + i * 53 % 377, 17 + i * 37 % 138 + sway * 4, 1 + i % 2, paper);
    }
    void hand(bool baby) {
      final skin = baby ? const Color(0xffefb586) : const Color(0xffac6545);
      c.save();
      c.translate(baby ? 306 : 79, 211);
      if (baby) c.scale(-.76, .76);
      c.rotate(
        (baby ? .43 : .25) +
            (baby && phrase != null ? .26 * sin(t * pi * 4) : 0),
      );
      // Palm silhouette, staggered fingertips, thumb and wrist.
      shape(
        Path()
          ..moveTo(-31, 18)
          ..lineTo(-25, -41)
          ..cubicTo(-37, -62, -36, -79, -39, -101)
          ..cubicTo(-41, -113, -30, -116, -27, -104)
          ..lineTo(-22, -84)
          ..lineTo(-23, -129)
          ..cubicTo(-23, -142, -10, -142, -10, -130)
          ..lineTo(-7, -91)
          ..lineTo(-5, -142)
          ..cubicTo(-4, -155, 10, -154, 9, -141)
          ..lineTo(8, -92)
          ..lineTo(15, -131)
          ..cubicTo(17, -143, 30, -140, 28, -127)
          ..lineTo(23, -73)
          ..quadraticBezierTo(25, -66, 37, -84)
          ..cubicTo(47, -99, 61, -91, 52, -79)
          ..cubicTo(40, -61, 43, -49, 19, -33)
          ..lineTo(22, 20)
          ..close(),
        skin,
      );
      c.drawPath(
        Path()
          ..moveTo(23, -72)
          ..quadraticBezierTo(7, -68, 7, -53)
          ..moveTo(-21, -73)
          ..quadraticBezierTo(-10, -78, 2, -74)
          ..moveTo(-13, -39)
          ..lineTo(5, -38),
        stroke(rust, 1.3),
      );
      for (int i = 0; i < 7; i++) {
        line(-30 + i * .7, -72 + i * 4, -25 + i * .7, -67 + i * 4, rust, .8);
      }
      box(-33, -32, 62, 60, 8, baby ? clay : green);
      for (int i = 0; i < 9; i++) {
        line(-27.0 + 6 * i, -28, -27.0 + 6 * i, -16, honey, 1);
      }
      c.restore();
    }

    hand(false);
    hand(true);
    c.drawPoints(
      ui.PointMode.points,
      grain,
      stroke(const Color(0x2526392d), .9),
    );
    if (phrase != null && t < 1) {
      final fade = (1 - (t - .55) / .45).clamp(0.0, 1.0);
      final word = TextPainter(
        text: TextSpan(
          text: phrase,
          style: serif(25).copyWith(
            fontStyle: FontStyle.italic,
            color: green.withValues(alpha: fade),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 300);
      final pos = Offset(195 - word.width / 2, 42 - 15 * t);
      c.drawRRect(
        RRect.fromRectAndRadius(
          (pos & word.size).inflate(8),
          const Radius.circular(16),
        ),
        fill(paper.withValues(alpha: fade)),
      );
      word.paint(c, pos);
      word.dispose();
      for (int i = 0; i < 10; i++) {
        final a = i * pi / 5 + (repeat ? .34 : 0);
        star(
          195 + cos(a) * (54 + 75 * t),
          57 + sin(a) * 46 * t,
          10 * sin(t * pi),
          sun,
        );
      }
    }
  }
}

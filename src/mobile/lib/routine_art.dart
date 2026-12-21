import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'field.dart';
import 'routine_drawing.dart';
import 'routine_scene.dart';

export 'routine_scene.dart';

class RoutineArt extends StatelessWidget {
  const RoutineArt(this.scene, {super.key, this.alternate = false});
  final bool alternate;
  final RoutineScene scene;
  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return RepaintBoundary(
      child: AspectRatio(
        aspectRatio: 340 / 148,
        child: TweenAnimationBuilder<double>(
          key: ValueKey((scene, still)),
          duration: still
              ? Duration.zero
              : Duration(
                  milliseconds: scene == RoutineScene.farewell ? 1250 : 780,
                ),
          tween: Tween(begin: still ? 1.0 : 0.0, end: 1.0),
          curve: Curves.easeInOutSine,
          builder: (_, v, _) =>
              CustomPaint(painter: _Landscape(scene, v, alternate)),
        ),
      ),
    );
  }
}

class _Landscape extends CustomPainter {
  const _Landscape(this.scene, this.t, this.alternate);
  final bool alternate;
  final RoutineScene scene;
  final double t;
  static const clay = Color(0xffc65e3d),
      mango = Color(0xfff9b744),
      moss = Color(0xff779564),
      pine = Color(0xff366653),
      blue = Color(0xff507e96),
      cream = Color(0xfffff9e6);
  @override
  bool shouldRepaint(_Landscape old) =>
      alternate != old.alternate || scene != old.scene || t != old.t;

  @override
  void paint(Canvas c, Size size) {
    c.clipRect(Offset.zero & size);
    c.scale(size.width / 340, size.height / 148);
    if (alternate) {
      c.translate(340, 0);
      c.scale(-1, 1);
    }
    final p = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void fill(Path path, Color color) => c.drawPath(
      path,
      p
        ..style = PaintingStyle.fill
        ..color = color,
    );
    void line(Path path, Color color, [double width = 1.5]) => c.drawPath(
      path,
      p
        ..style = PaintingStyle.stroke
        ..color = color
        ..strokeWidth = width,
    );
    void oval(
      double x,
      double y,
      double w,
      double h,
      Color color, [
      double angle = 0,
    ]) {
      c.save();
      c.translate(x, y);
      c.rotate(angle);
      c.drawOval(
        Rect.fromCenter(center: Offset.zero, width: w, height: h),
        p
          ..style = PaintingStyle.fill
          ..color = color,
      );
      c.restore();
    }

    void leaf(double x, double y, double length, double angle, Color color) {
      c.save();
      c.translate(x, y);
      c.rotate(angle);
      c.scale(length / 40);
      fill(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(-20, -20, 1, -40)
          ..quadraticBezierTo(17, -19, 0, 0),
        color,
      );
      line(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(-3, -16, 0, -31),
        cream,
        0.85,
      );
      c.restore();
    }

    if (scene == RoutineScene.play ||
        scene == RoutineScene.arrival ||
        scene == RoutineScene.farewell ||
        scene == RoutineScene.book) {
      RoutineDrawing(c, t).paint(scene);
      return;
    }
    final night = scene == RoutineScene.night;
    c.drawColor(scene.sky, BlendMode.srcOver);
    if (night) {
      oval(164, 58 + 12 * (1 - t), 78, 78, cream);
      oval(183, 44 + 12 * (1 - t), 72, 72, scene.sky);
      for (final pt in const [
        Offset(73, 24),
        Offset(210, 53),
        Offset(263, 34),
        Offset(115, 68),
        Offset(177, 28),
      ]) {
        fill(discoveryStar(pt.dx, pt.dy, 7), cream);
      }
    } else {
      final sunX = scene == RoutineScene.morning ? 117.0 : 252.0;
      final sunY = scene == RoutineScene.morning ? 74 + 14 * (1 - t) : 40.0;
      final radius = scene == RoutineScene.morning ? 40.0 : 19.0;
      c.save();
      c.translate(sunX, sunY);
      for (int i = 0; i < 18; i++) {
        c.rotate(math.pi / 9);
        line(
          Path()
            ..moveTo(0, -radius - 5)
            ..lineTo(0, -radius - (i.isEven ? 13 : 9)),
          mango,
          2,
        );
      }
      oval(0, 0, radius * 2, radius * 2, mango);
      c.restore();
      for (final pt in const [Offset(51, 28), Offset(187, 22)]) {
        final x = pt.dx + 12 * t, y = pt.dy;
        oval(x, y, 58, 9, cream);
        oval(x - 7, y - 5, 21, 15, cream);
        oval(x + 6, y - 3, 18, 10, cream);
      }
    }
    final outside =
        scene == RoutineScene.walk ||
        scene == RoutineScene.morning ||
        scene == RoutineScene.window;
    fill(
      Path()
        ..moveTo(0, 90)
        ..cubicTo(83, 48, 100, 136, 194, 92)
        ..quadraticBezierTo(285, 43, 340, 83)
        ..lineTo(340, 148)
        ..lineTo(0, 148),
      night
          ? const Color(0xffa19dbd)
          : outside
          ? const Color(0xffb4c58f)
          : cream,
    );
    fill(
      Path()
        ..moveTo(0, 108)
        ..cubicTo(100, 52, 176, 150, 340, 92)
        ..lineTo(340, 148)
        ..lineTo(0, 148),
      night
          ? blue
          : outside
          ? moss
          : scene == RoutineScene.bath
          ? const Color(0xff92c8d5)
          : const Color(0xffefb891),
    );
    if (scene == RoutineScene.walk) {
      fill(
        Path()
          ..moveTo(212, 86)
          ..cubicTo(144, 111, 264, 116, 110, 148)
          ..lineTo(183, 148)
          ..cubicTo(275, 113, 166, 105, 212, 86),
        cream,
      );
      for (final x in [109.0, 145.0, 245.0]) {
        final height = x == 145 ? 76.0 : 54.0;
        oval(x, 103 - height / 2, 36, height, pine);
        line(
          Path()
            ..moveTo(x, 112)
            ..lineTo(x, 102 - height * .7),
          green,
          3,
        );
      }
    }
    c.save();
    c.translate(0, 5 * (1 - t));
    switch (scene) {
      case RoutineScene.morning:
      case RoutineScene.window:
      case RoutineScene.bath:
        final bath = scene == RoutineScene.bath;
        if (bath) {
          oval(170, 112, 190, 35, blue);
          for (final x in [106.0, 128.0, 219.0]) {
            oval(x, 68, 14, 14, cream);
            oval(x, 68, 10, 10, scene.sky);
          }
        }
        c.translate(scene == RoutineScene.morning ? 193 : 168, 88);
        if (!bath) {
          for (final x in [-8.0, 5.0]) {
            line(
              Path()
                ..moveTo(x, 9)
                ..lineTo(x, 24)
                ..lineTo(x + 6, 24),
              ink,
              2,
            );
          }
        }
        fill(
          Path()
            ..moveTo(-50, -19)
            ..quadraticBezierTo(-20, -11, 0, -28)
            ..cubicTo(31, -51, 40, 10, 7, 17)
            ..quadraticBezierTo(-24, 26, -50, -19),
          bath
              ? mango
              : alternate
              ? blue
              : clay,
        );
        oval(
          16,
          -23,
          35,
          35,
          bath
              ? mango
              : alternate
              ? blue
              : clay,
        );
        fill(
          Path()
            ..moveTo(32, -26)
            ..lineTo(45, -21)
            ..lineTo(32, -17),
          bath ? clay : ink,
        );
        oval(21, -27, 5, 5, ink);
        leaf(
          3,
          2,
          39,
          -1.05 - .14 * (1 - t),
          bath
              ? cream
              : alternate
              ? green
              : const Color(0xff8b4026),
        );
        if (!bath) {
          for (int i = 0; i < 3; i++) {
            c.save();
            c.translate(53, -28);
            c.rotate(-.9 + i * .6);
            line(
              Path()
                ..moveTo(0, 0)
                ..lineTo(8, 0),
              rust,
              2,
            );
            c.restore();
          }
        }
      case RoutineScene.home:
        c.drawRect(
          const Rect.fromLTWH(131, 65, 75, 48),
          p
            ..color = cream
            ..style = PaintingStyle.fill,
        );
        fill(
          Path()
            ..moveTo(118, 68)
            ..lineTo(166, 26)
            ..lineTo(219, 68),
          clay,
        );
        oval(169, 91, 21, 22, pine);
        c.drawRect(const Rect.fromLTWH(158.5, 91, 21, 22), p..color = pine);
        for (final x in [145.0, 192.0]) {
          oval(x, 83, 12, 12, mango);
        }
      case RoutineScene.meal:
        oval(165, 83, 69, 62, clay);
        oval(187, 82, 42, 59, clay);
        leaf(173, 58, 32, .95, pine);
        line(
          Path()
            ..moveTo(173, 60)
            ..lineTo(167, 35),
          green,
          4,
        );
        oval(150, 72, 7, 15, cream, .5);
      case RoutineScene.dress:
        fill(
          Path()
            ..moveTo(126, 55)
            ..lineTo(155, 34)
            ..quadraticBezierTo(169, 55, 183, 34)
            ..lineTo(212, 55)
            ..lineTo(198, 74)
            ..lineTo(191, 69)
            ..lineTo(191, 108)
            ..lineTo(147, 108)
            ..lineTo(147, 69)
            ..lineTo(140, 74),
          blue,
        );
        fill(discoveryStar(168, 76, 13), cream);
      case RoutineScene.arrival:
      case RoutineScene.farewell:
      case RoutineScene.play:
      case RoutineScene.book:
      case RoutineScene.walk:
      case RoutineScene.night:
        break;
    }
    c.restore();
    fill(
      Path()
        ..moveTo(0, 115)
        ..quadraticBezierTo(72, 99, 151, 133)
        ..quadraticBezierTo(242, 152, 340, 98)
        ..lineTo(340, 148)
        ..lineTo(0, 148),
      night
          ? const Color(0xff544978)
          : outside
          ? pine
          : scene == RoutineScene.bath
          ? const Color(0xff6499ad)
          : const Color(0xffd98968),
    );
    if (scene == RoutineScene.window) {
      for (final x in [94.0, 285.0]) {
        line(
          Path()
            ..moveTo(x, 0)
            ..lineTo(x, 126),
          cream,
          7,
        );
      }
      line(
        Path()
          ..moveTo(0, 123)
          ..lineTo(340, 123),
        cream,
        9,
      );
      line(
        Path()
          ..moveTo(0, 139)
          ..lineTo(340, 139),
        const Color(0xffda9368),
        23,
      );
    }
    RoutineDrawing.texture(c);
  }
}

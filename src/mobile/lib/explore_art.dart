import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'activity_scene.dart';
import 'field.dart';

const _sun = Color(0xfff6d98b),
    _sky = Color(0xffc9e3ee),
    _lilac = Color(0xffdfd8f2),
    _peach = Color(0xfff5d7c4),
    _coral = Color(0xffd56749),
    _gold = Color(0xffefa83f),
    _blue = Color(0xff42758b),
    _plum = Color(0xff685784),
    _hair = Color(0xff372b2a),
    _umber = Color(0xffad6040),
    _tan = Color(0xffe59863),
    _light = Color(0xffffc79c);

class ExploreIllustration extends StatelessWidget {
  const ExploreIllustration(this.scene, {super.key, this.index = 0});
  const ExploreIllustration.reading({super.key}) : scene = null, index = 0;
  final ActivityRoutine? scene;
  final int index;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: AspectRatio(
      aspectRatio: scene == null ? 1.25 : 1,
      child: RepaintBoundary(
        child: CustomPaint(painter: _Drawing(scene, index)),
      ),
    ),
  );
}

// Print on a 100-unit square, with a wider plate for the family portrait.
class _Drawing extends CustomPainter {
  _Drawing(this.scene, this.index);
  final ActivityRoutine? scene;
  final int index;
  final brush = Paint()
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  late Canvas c;
  Paint fill(Color color) => brush
    ..style = PaintingStyle.fill
    ..color = color;
  Paint stroke(Color color, double width) => brush
    ..style = PaintingStyle.stroke
    ..color = color
    ..strokeWidth = width;
  void dot(double x, double y, double r, Color color) =>
      c.drawCircle(Offset(x, y), r, fill(color));
  void line(
    double x,
    double y,
    double a,
    double b,
    Color color, [
    double w = 1.6,
  ]) => c.drawLine(Offset(x, y), Offset(a, b), stroke(color, w));
  void box(
    double x,
    double y,
    double w,
    double h,
    Color color, [
    double radius = 3,
  ]) => c.drawRRect(
    RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(radius)),
    fill(color),
  );
  void shape(Path p, Color color) => c.drawPath(p, fill(color));
  void place(
    double x,
    double y,
    double angle,
    double scale,
    VoidCallback draw,
  ) {
    c.save();
    c.translate(x, y);
    c.rotate(angle);
    c.scale(scale);
    draw();
    c.restore();
  }

  void spark(double x, double y, double r, Color color) {
    shape(
      Path()
        ..moveTo(x, y - r)
        ..quadraticBezierTo(x + 1, y - 1, x + r * .72, y)
        ..quadraticBezierTo(x + 1, y + 1, x, y + r)
        ..quadraticBezierTo(x - 1, y + 1, x - r * .72, y)
        ..quadraticBezierTo(x - 1, y - 1, x, y - r),
      color,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    c = canvas;
    c.save();
    c.scale(size.height / 100);
    final backdrop = Path()
      ..moveTo(6, 60)
      ..cubicTo(-3, 28, 31, 2, 56, 5)
      ..cubicTo(90, 6, 108, 49, 89, 78)
      ..cubicTo(71, 103, 15, 101, 6, 60);
    if (scene == null) {
      place(5, 1, 0, 1, () {
        c.scale(1.18, .96);
        shape(backdrop, _sun);
      });
      family();
    } else {
      final tint = switch (scene!) {
        ActivityRoutine.arrival ||
        ActivityRoutine.morning ||
        ActivityRoutine.meal => _sun,
        ActivityRoutine.night || ActivityRoutine.farewell => _lilac,
        ActivityRoutine.dress ||
        ActivityRoutine.play ||
        ActivityRoutine.home => _peach,
        _ => _sky,
      };
      place(50, 50, index.isOdd ? .5 : -.1, 1, () {
        c.translate(-50.0, -50.0);
        shape(backdrop, tint);
      });
      vignette(scene!);
    }
    final random = math.Random(17);
    for (var i = 0; i < (scene == null ? 1600 : 480); i++) {
      final x = random.nextDouble() * (scene == null ? 125 : 100),
          y = random.nextDouble() * 100;
      if (backdrop.contains(Offset(x * (scene == null ? .8 : 1), y))) {
        dot(
          x,
          y,
          random.nextDouble() * .8,
          i.isEven ? const Color(0x29ffffff) : const Color(0x162f1d18),
        );
      }
    }
    c.restore();
  }

  void face(Color skin, {bool curls = false, bool baby = false}) {
    dot(0, -3, 20, _hair);
    if (curls) {
      for (var i = 0; i < 9; i++) {
        final a = i * .38;
        dot(-19 * math.cos(a), -4 - 17 * math.sin(a), 7, _hair);
      }
    }
    dot(1, 1, 18, skin);
    dot(-16, 3, 4, skin);
    shape(
      Path()
        ..moveTo(-18, 4)
        ..quadraticBezierTo(-8, 0, -6, -11)
        ..quadraticBezierTo(3, -4, 18, -6)
        ..quadraticBezierTo(7, -27, -14, -15),
      _hair,
    );
    if (baby) {
      c.drawPath(
        Path()
          ..moveTo(-3, -12)
          ..cubicTo(13, -24, 9, -2, 3, -9),
        stroke(_hair, 3),
      );
    }
    for (final x in [-5.0, 10.0]) {
      dot(x, 3, 1.45, _hair);
      dot(x + (x < 0 ? -4 : 3), 8, 2.7, _coral);
    }
    c.drawPath(
      Path()
        ..moveTo(3, 4)
        ..lineTo(5, 7)
        ..lineTo(3, 7),
      stroke(rust, 1),
    );
    c.drawPath(
      Path()
        ..moveTo(-1, 10)
        ..quadraticBezierTo(3, 14, 7, 10),
      stroke(_hair, 1.35),
    );
  }

  void family() {
    dot(19, 22, 13, _hair);
    shape(
      Path()
        ..moveTo(3, 80)
        ..quadraticBezierTo(5, 38, 38, 40)
        ..quadraticBezierTo(65, 39, 76, 88)
        ..quadraticBezierTo(30, 97, 3, 80),
      _blue,
    );
    for (var i = 0; i < 5; i++) {
      line(10 + i * 3, 73, 14 + i * 3, 61, _sky, 1);
    }
    place(41, 34, .35, 1.12, () => face(_umber, curls: true));
    dot(85, 73, 23, _coral);
    place(84, 50, -.18, .85, () {
      c.scale(-1.0, 1.0);
      face(_tan, baby: true);
    });
    place(97, 13, .23, .85, () => bubble(_blue));
    spark(72, 15, 7, _coral);
    spark(114, 49, 8, _gold);
    place(58, 82, .06, 1, book);
    dot(26, 78, 6, _umber);
    dot(93, 79, 5, _tan);
    for (var i = 0; i < 3; i++) {
      line(23, 75 + i * 3, 30, 76 + i * 3, _umber, 2.6);
    }
  }

  void book() {
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1.0);
      shape(
        Path()
          ..moveTo(0, -9)
          ..lineTo(36, -17)
          ..lineTo(33, 9)
          ..lineTo(0, 16),
        _hair,
      );
      shape(
        Path()
          ..moveTo(0, -11)
          ..quadraticBezierTo(12, -22, 33, -20)
          ..lineTo(30, 6)
          ..quadraticBezierTo(16, 5, 0, 13),
        paper,
      );
      shape(
        Path()
          ..moveTo(0, -7)
          ..lineTo(34, -14)
          ..lineTo(32, 8)
          ..lineTo(0, 15),
        side < 0 ? _coral : rust,
      );
      c.restore();
    }
    spark(-17, 1, 7, _sun);
  }

  void bubble(Color color) {
    box(-18, -11, 36, 23, color, 12);
    shape(
      Path()
        ..moveTo(-10, 8)
        ..lineTo(-14, 18)
        ..lineTo(0, 9),
      color,
    );
    for (final x in [-8.0, 0.0, 8.0]) {
      dot(x, 0, 2, paper);
    }
  }

  void wave(Color skin, Color sleeve) {
    box(-12, -1, 25, 26, skin, 12);
    for (var i = 0; i < 4; i++) {
      line(
        -9 + i * 6,
        5,
        -13 + i * 8,
        const [-11.0, -18.0, -16.0, -11.0][i],
        skin,
        5.5,
      );
    }
    line(-8, 14, -20, 4, skin, 7);
    c.drawPath(
      Path()
        ..moveTo(-9, 6)
        ..quadraticBezierTo(-3, 9, -4, 15),
      stroke(rust, 1.2),
    );
    box(-9, 17, 18, 15, skin);
    box(-13, 24, 26, 15, sleeve);
    line(-8, 28, 8, 28, paper);
  }

  void vignette(ActivityRoutine routine) {
    final other = index.isOdd;
    final skin = [_tan, _umber, _light][index % 3];
    final accent = [_coral, _blue, _plum][index % 3];
    switch (routine) {
      case ActivityRoutine.arrival:
        if (!other) {
          box(19, 13, 43, 71, _blue);
          box(24, 18, 34, 66, paper);
          shape(
            Path()
              ..moveTo(24, 18)
              ..lineTo(43, 26)
              ..lineTo(43, 88)
              ..lineTo(24, 84),
            _coral,
          );
          dot(38, 57, 2.5, _sun);
        }
        final x = other ? 49.0 : 65.0;
        place(x, 57, 0, other ? 1.1 : .83, () {
          for (final d in [-1.0, 1.0]) {
            line(9 * d, 7, 30 * d, -6, other ? _coral : _blue, 10);
            dot(32 * d, -8, 5, skin);
          }
          box(-16, -1, 32, 30, other ? _coral : _blue, 9);
          for (var i = 0; i < 3; i++) {
            line(-15, 12 + i * 6, 15, 12 + i * 6, paper, 2);
          }
          place(
            0,
            -14,
            other ? -.14 : .1,
            1,
            () => face(skin, curls: other, baby: true),
          );
        });
        if (other) place(79, 19, .15, .8, () => bubble(_blue));
      case ActivityRoutine.farewell:
        if (!other) place(34, 41, -.25, 1.13, () => wave(_umber, _blue));
        place(
          other ? 43 : 71,
          other ? 50 : 56,
          other ? -.25 : .22,
          other ? 1 : .78,
          () => wave(_tan, _coral),
        );
        place(
          other ? 72 : 68,
          other ? 24 : 19,
          .12,
          other ? 1 : .7,
          () => bubble(_plum),
        );
        line(11, 29, 6, 22, _plum, 3);
        line(17, 23, 14, 14, _plum, 3);
      case ActivityRoutine.play:
      case ActivityRoutine.home:
        box(16, 52, 34, 31, accent);
        dot(33, 67, 9, _sun);
        box(52, 53, 29, 30, _gold);
        if (other) {
          dot(48, 35, 19, _blue);
          c.drawPath(
            Path()
              ..moveTo(38, 20)
              ..quadraticBezierTo(61, 31, 46, 53),
            stroke(paper, 4),
          );
        } else {
          shape(
            Path()
              ..moveTo(12, 49)
              ..lineTo(34, 21)
              ..lineTo(55, 49),
            _blue,
          );
        }
      case ActivityRoutine.morning:
      case ActivityRoutine.window:
        if (other || routine == ActivityRoutine.window) {
          box(14, 15, 72, 70, _blue);
          box(19, 20, 62, 60, _sky);
          line(43, 19, 43, 80, paper, 4);
          line(19, 48, 81, 48, paper, 4);
        }
        place(other ? 62 : 49, other ? 37 : 49, 0, other ? .68 : 1, () {
          for (var i = 0; i < 12; i++) {
            c.rotate(math.pi / 6);
            line(0, 28, 0, 35, _coral, 4);
          }
          dot(0, 0, 23, _gold);
          dot(-9, 0, 2, _hair);
          dot(9, 0, 2, _hair);
          c.drawPath(
            Path()
              ..moveTo(-5, 6)
              ..quadraticBezierTo(0, 12, 5, 6),
            stroke(_hair, 2),
          );
        });
      case ActivityRoutine.night:
        shape(
          Path()
            ..moveTo(54, 13)
            ..cubicTo(8, 14, 6, 84, 54, 84)
            ..quadraticBezierTo(78, 82, 85, 58)
            ..cubicTo(52, 70, 35, 36, 54, 13),
          _plum,
        );
        spark(68, 31, 15, _gold);
        spark(83, 46, 6, paper);
        if (other) place(47, 73, .12, .97, book);
      case ActivityRoutine.dress:
        if (other) {
          shoes();
          break;
        }
        shape(
          Path()
            ..moveTo(34, 19)
            ..quadraticBezierTo(50, 39, 66, 19)
            ..lineTo(89, 36)
            ..lineTo(77, 54)
            ..lineTo(69, 49)
            ..lineTo(70, 82)
            ..lineTo(30, 82)
            ..lineTo(31, 49)
            ..lineTo(23, 54)
            ..lineTo(11, 36)
            ..close(),
          accent,
        );
        for (var i = 0; i < 3; i++) {
          line(32, 56 + i * 9, 68, 56 + i * 9, paper, 4);
        }
        spark(51, 42, 9, _sun);
      case ActivityRoutine.walk:
        if (other) {
          line(20, 21, 29, 23, _hair, 5);
          line(29, 23, 58, 76, _hair, 4);
          shape(
            Path()
              ..moveTo(23, 43)
              ..lineTo(57, 43)
              ..lineTo(57, 14)
              ..quadraticBezierTo(85, 14, 85, 43)
              ..cubicTo(85, 78, 30, 80, 23, 43),
            _coral,
          );
          line(57, 43, 84, 43, paper, 3);
          for (final x in [39.0, 70.0]) {
            dot(x, 77, 10, _hair);
            dot(x, 77, 5, paper);
          }
        } else {
          shoes();
        }
      case ActivityRoutine.meal:
        dot(48, 51, 36, paper);
        dot(48, 51, 28, _peach);
        dot(37, 52, 13, _coral);
        dot(50, 51, 13, _coral);
        line(44, 44, 41, 33, _hair, 3);
        place(other ? 27 : 74, 50, other ? -.4 : .35, 1, () {
          line(0, -9, 0, 32, _blue, 6);
          box(-8, -26, 16, 24, _blue, 8);
        });
      case ActivityRoutine.bath:
        dot(61, 38, 18, _gold);
        box(19, 49, 57, 28, _gold, 14);
        dot(65, 35, 3, _hair);
        line(76, 42, 84, 41, _coral, 7);
        box(29, 53, 28, 15, _coral, 8);
        for (var i = 0; i < 4; i++) {
          dot(22 + i * 17, 76, other ? 12 : 9, paper);
        }
        dot(27, 31, 9, paper);
        dot(38, 18, 5, paper);
      case ActivityRoutine.book:
        place(50, 59, other ? .14 : -.12, 1.16, book);
        place(53, 23, 0, .88, () => bubble(accent));
    }
  }

  void shoes() {
    for (var i = 0; i < 2; i++) {
      place(31 + i * 30, 41 + i * 19, -.12, 1, () {
        box(-18, -16, 28, 28, _blue, 6);
        box(-18, -5, 44, 21, i == 0 ? _blue : _coral, 10);
        line(-17, 15, 23, 15, paper, 5);
        line(7, -4, 3, 3, paper, 3);
        line(14, -3, 10, 4, paper, 3);
      });
    }
  }

  @override
  bool shouldRepaint(_Drawing old) => old.scene != scene || old.index != index;
}

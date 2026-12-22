import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'routine_scene.dart';

Path discoveryStar(double x, double y, double r) => Path()
  ..moveTo(x, y - r)
  ..quadraticBezierTo(x + 1, y - 1, x + r * .72, y)
  ..quadraticBezierTo(x + 1, y + 1, x, y + r)
  ..quadraticBezierTo(x - 1, y + 1, x - r * .72, y)
  ..quadraticBezierTo(x - 1, y - 1, x, y - r);

// A wide print for Today. All coordinates refer to the 340 × 148 plate.
class RoutineDrawing {
  RoutineDrawing(this.c, this.t);
  final Canvas c;
  final double t;
  static const ivory = Color(0xfffff7df),
      gold = Color(0xffefa537),
      red = Color(0xffc75137),
      coral = Color(0xffe57852),
      navy = Color(0xff30475a),
      blue = Color(0xff568da4),
      plum = Color(0xff695384),
      dark = Color(0xff422d30),
      umber = Color(0xff99482f),
      skin = Color(0xffc67548),
      light = Color(0xffffb87e);
  static final _random = math.Random(39);
  static final _grain = List.generate(
    2,
    (_) => List.generate(
      5100,
      (_) => Offset(_random.nextDouble() * 340, _random.nextDouble() * 148),
    ),
  );
  static void texture(Canvas c) {
    final pen = Paint()..strokeWidth = .68;
    c.drawPoints(
      ui.PointMode.points,
      _grain.first,
      pen..color = const Color(0x17432918),
    );
    c.drawPoints(
      ui.PointMode.points,
      _grain.last,
      pen..color = const Color(0x31fff9dc),
    );
  }

  final pen = Paint()
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  Paint fill(Color color) => pen
    ..color = color
    ..style = PaintingStyle.fill;
  void shape(Path p, Color color) => c.drawPath(p, fill(color));
  void line(Path p, Color color, [double w = 1.4]) => c.drawPath(
    p,
    fill(color)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w,
  );
  void mark(
    double x,
    double y,
    double a,
    double b,
    Color color, [
    double w = 1.4,
  ]) => line(
    Path()
      ..moveTo(x, y)
      ..lineTo(a, b),
    color,
    w,
  );
  void oval(double x, double y, double rx, double ry, Color color) =>
      c.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2),
        fill(color),
      );
  void box(double x, double y, double w, double h, double r, Color color) =>
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
        fill(color),
      );
  void star(double x, double y, double r, Color color) =>
      shape(discoveryStar(x, y, r), color);
  void paint(RoutineScene scene) {
    c.drawColor(scene.sky, BlendMode.srcOver);
    switch (scene) {
      case RoutineScene.arrival:
        arrival();
      case RoutineScene.farewell:
        farewell();
      case RoutineScene.play:
        play();
      case RoutineScene.book:
        book();
      default:
        return;
    }
    texture(c);
  }

  // The adult bends from the right, cradling the child in the doorway.
  void arrival() {
    box(0, 0, 340, 148, 0, const Color(0xffffe9bc));
    box(78, -9, 192, 165, 9, red);
    box(85, -3, 179, 156, 6, solar);
    oval(121, 56, 42, 42, ivory);
    shape(
      Path()
        ..moveTo(85, 113)
        ..lineTo(264, 113)
        ..lineTo(320, 148)
        ..lineTo(20, 148),
      ivory,
    );
    shape(
      Path()
        ..moveTo(86, 0)
        ..lineTo(30, -9)
        ..lineTo(30, 161)
        ..lineTo(86, 119),
      blue,
    );
    line(
      Path()
        ..moveTo(43, 143)
        ..lineTo(43, 8)
        ..lineTo(78, 15)
        ..lineTo(78, 115)
        ..close(),
      skyBlue,
      2,
    );
    oval(52, 79, 7, 8, navy);
    oval(51, 77, 6, 6, gold);
    box(289, 30, 37, 45, 2, coral);
    box(292, 33, 31, 39, 1, ivory);
    oval(307, 48, 8, 8, solar);
    shape(
      Path()
        ..moveTo(294, 67)
        ..lineTo(305, 54)
        ..lineTo(311, 60)
        ..lineTo(315, 56)
        ..lineTo(321, 67),
      blue,
    );
    c.save();
    c.translate(4 * (1 - t), -3 * (1 - t));
    oval(208, 61, 49, 46, dark);
    oval(248, 24, 23, 22, dark);
    line(
      Path()
        ..moveTo(228, 16)
        ..quadraticBezierTo(244, 20, 244, 39),
      coral,
      5,
    );
    shape(
      Path()
        ..moveTo(195, 78)
        ..quadraticBezierTo(283, 49, 294, 158)
        ..lineTo(192, 158)
        ..close(),
      navy,
    );
    shape(
      Path()
        ..moveTo(213, 61)
        ..lineTo(230, 80)
        ..quadraticBezierTo(218, 99, 195, 89)
        ..lineTo(190, 75),
      skin,
    );
    shape(
      Path()
        ..moveTo(167, 35)
        ..cubicTo(163, 48, 159, 52, 161, 63)
        ..lineTo(155, 73)
        ..quadraticBezierTo(153, 77, 163, 78)
        ..cubicTo(169, 107, 211, 82, 218, 54)
        ..quadraticBezierTo(184, 56, 167, 35),
      skin,
    );
    oval(214, 62, 9, 10, skin);
    oval(218, 71, 4, 4, solar);
    line(
      Path()
        ..moveTo(169, 61)
        ..quadraticBezierTo(173, 67, 179, 62),
      dark,
      2,
    );
    line(
      Path()
        ..moveTo(169, 54)
        ..quadraticBezierTo(174, 51, 180, 55),
      dark,
      1.6,
    );
    oval(185, 71, 7, 4, red);
    line(
      Path()
        ..moveTo(164, 83)
        ..quadraticBezierTo(170, 84, 173, 79),
      dark,
      1.6,
    );
    for (int i = 0; i < 4; i++) {
      line(
        Path()
          ..moveTo(185 + i * 7, 24)
          ..quadraticBezierTo(206 + i * 6, 23, 222 + i * 5, 48),
        const Color(0xff75453e),
        1,
      );
    }
    c.restore();
    // The child's cheek overlaps the adult's chin.
    shape(
      Path()
        ..moveTo(88, 151)
        ..quadraticBezierTo(89, 110, 125, 107)
        ..quadraticBezierTo(167, 103, 183, 154),
      coral,
    );
    oval(130, 86, 34, 32, light);
    oval(161, 89, 6, 5, light);
    for (final point in const [
      Offset(102, 91),
      Offset(101, 74),
      Offset(112, 61),
      Offset(127, 56),
      Offset(140, 60),
      Offset(112, 98),
      Offset(121, 75),
    ]) {
      oval(point.dx, point.dy, 13, 13, dark);
    }
    oval(119, 91, 7, 7, light);
    line(
      Path()
        ..moveTo(142, 83)
        ..quadraticBezierTo(148, 86, 151, 79),
      dark,
      2,
    );
    oval(142, 94, 7, 4, coral);
    line(
      Path()
        ..moveTo(153, 97)
        ..quadraticBezierTo(157, 101, 161, 97),
      dark,
      1.6,
    );
    shape(
      Path()
        ..moveTo(175, 109)
        ..lineTo(203, 92)
        ..quadraticBezierTo(211, 87, 212, 91)
        ..lineTo(204, 97)
        ..quadraticBezierTo(219, 89, 218, 96)
        ..quadraticBezierTo(217, 103, 197, 112)
        ..lineTo(181, 122),
      light,
    );
    line(
      Path()
        ..moveTo(134, 124)
        ..quadraticBezierTo(159, 132, 188, 110),
      red,
      26,
    );
    mark(175, 104, 186, 128, ivory, 3);
    line(
      Path()
        ..moveTo(250, 110)
        ..quadraticBezierTo(242, 159, 144, 137),
      blue,
      36,
    );
    line(
      Path()
        ..moveTo(254, 108)
        ..quadraticBezierTo(251, 125, 233, 130),
      skyBlue,
    );
    shape(
      Path()
        ..moveTo(156, 124)
        ..quadraticBezierTo(141, 122, 126, 113)
        ..quadraticBezierTo(113, 107, 122, 119)
        ..quadraticBezierTo(90, 109, 94, 118)
        ..lineTo(113, 125)
        ..quadraticBezierTo(88, 117, 94, 127)
        ..lineTo(112, 134)
        ..quadraticBezierTo(92, 128, 99, 136)
        ..quadraticBezierTo(122, 151, 151, 148),
      skin,
    );
    line(
      Path()
        ..moveTo(111, 120)
        ..lineTo(123, 124)
        ..moveTo(109, 129)
        ..lineTo(120, 132),
      umber,
      1,
    );
    mark(155, 122, 151, 150, ivory, 4);
    for (int i = 0; i < 3; i++) {
      mark(135 + i * 6, 34 - i * 2, 130 + i * 8, 28 - i * 3, red, 2);
    }
  }

  void adultFace({required bool smilingEyes}) {
    oval(214, 72, 60, 56, dark);
    oval(262, 38, 30, 29, dark);
    line(
      Path()
        ..moveTo(236, 18)
        ..quadraticBezierTo(261, 23, 263, 48),
      coral,
      6,
    );
    for (int i = 0; i < 5; i++) {
      line(
        Path()
          ..moveTo(179 + i * 10, 31)
          ..quadraticBezierTo(219 + i * 6, 23, 234 + i * 5, 63),
        const Color(0xff78463d),
        1,
      );
      line(
        Path()
          ..moveTo(263 + i * 4, 18 + i * 3)
          ..quadraticBezierTo(286, 33, 270 + i * 2, 50),
        const Color(0xff78463d),
        1,
      );
    }
    shape(
      Path()
        ..moveTo(169, 45)
        ..quadraticBezierTo(181, 68, 234, 70)
        ..cubicTo(230, 106, 183, 141, 169, 101)
        ..quadraticBezierTo(153, 101, 159, 94)
        ..lineTo(165, 84)
        ..quadraticBezierTo(161, 66, 169, 45),
      skin,
    );
    oval(229, 82, 11, 12, skin);
    line(
      Path()
        ..moveTo(226, 82)
        ..quadraticBezierTo(236, 74, 234, 85),
      umber,
    );
    oval(233, 94, 5, 5, solar);
    line(
      Path()
        ..moveTo(173, 70)
        ..quadraticBezierTo(180, 65, 187, 71),
      dark,
      2,
    );
    if (smilingEyes) {
      line(
        Path()
          ..moveTo(173, 80)
          ..quadraticBezierTo(180, 73, 186, 81),
        dark,
        2.5,
      );
    } else {
      oval(178, 81, 2.7, 4, dark);
    }
    oval(194, 91, 9, 5, red);
    line(
      Path()
        ..moveTo(173, 108)
        ..quadraticBezierTo(182, 111, 188, 101),
      dark,
      2,
    );
  }

  void childFace(bool excited) {
    oval(108, 108, 45, 41, light);
    oval(151, 112, 8, 6, light);
    for (final (x, y) in const [
      (70.0, 115.0),
      (67.0, 94.0),
      (79.0, 76.0),
      (99.0, 68.0),
      (119.0, 72.0),
      (96.0, 89.0),
      (83.0, 110.0),
    ]) {
      oval(x, y, 17, 17, dark);
      line(
        Path()
          ..moveTo(x - 11, y - 4)
          ..quadraticBezierTo(x - 8, y - 14, x + 2, y - 12),
        const Color(0xff78463d),
        1,
      );
    }
    oval(94, 116, 10, 9, light);
    line(
      Path()
        ..moveTo(90, 116)
        ..quadraticBezierTo(93, 110, 98, 117),
      coral,
    );
    line(
      Path()
        ..moveTo(121, 97)
        ..quadraticBezierTo(128, 91, 134, 97),
      dark,
      2,
    );
    oval(131, excited ? 101 : 108, 3, 4, dark);
    oval(118, 121, 9, 5, coral);
    if (excited) {
      shape(
        Path()
          ..moveTo(131, 123)
          ..quadraticBezierTo(140, 125, 148, 121)
          ..quadraticBezierTo(144, 142, 131, 123),
        dark,
      );
    } else {
      line(
        Path()
          ..moveTo(133, 129)
          ..quadraticBezierTo(141, 136, 147, 127),
        dark,
        2,
      );
    }
  }

  void farewell() {
    oval(174, 52, 32, 32, ivory);
    shape(
      Path()
        ..moveTo(0, 89)
        ..cubicTo(45, 71, 87, 116, 176, 91)
        ..quadraticBezierTo(286, 54, 340, 82)
        ..lineTo(340, 148)
        ..lineTo(0, 148),
      const Color(0xffb2acd6),
    );
    shape(
      Path()
        ..moveTo(0, 105)
        ..cubicTo(108, 91, 189, 144, 340, 85)
        ..lineTo(340, 148)
        ..lineTo(0, 148),
      plum,
    );
    for (final x in [24.0, 172.0, 310.0]) {
      box(x - 12, 108, 24, 19, 0, peach);
      shape(
        Path()
          ..moveTo(x - 17, 109)
          ..lineTo(x, 94)
          ..lineTo(x + 17, 109),
        red,
      );
      box(x - 4, 115, 8, 12, 1, gold);
    }
    box(0, 127, 340, 21, 0, ivory);
    mark(0, 133, 340, 133, peach, 2);
    // A paper plane traces the direction of the wave.
    final trail = Path()
      ..moveTo(138, 74)
      ..cubicTo(166, 78, 192, 50, 177, 49)
      ..cubicTo(162, 49, 174, 76, 210, 40);
    final track = trail.computeMetrics().first;
    for (double d = 0; d < track.length; d += 7) {
      line(track.extractPath(d, d + 3), plum, 1.2);
    }
    shape(
      Path()
        ..moveTo(192, 32)
        ..lineTo(232, 16)
        ..lineTo(216, 46)
        ..lineTo(209, 37),
      coral,
    );
    shape(
      Path()
        ..moveTo(204, 35)
        ..lineTo(232, 16)
        ..lineTo(209, 37)
        ..lineTo(205, 44),
      red,
    );
    hand(
      86,
      117,
      1,
      -.19 + .16 * math.sin(4 * math.pi * t) * (1 - t),
      skin,
      navy,
    );
    hand(
      250,
      129,
      -.72,
      .24 - .2 * math.sin(3 * math.pi * t) * (1 - t),
      light,
      coral,
    );
  }

  void hand(
    double x,
    double y,
    double scale,
    double angle,
    Color color,
    Color sleeve,
  ) {
    c.save();
    c.translate(x, y);
    c.rotate(angle);
    c.scale(scale, scale.abs());
    shape(
      Path()
        ..moveTo(-18, 8)
        ..cubicTo(-16, -12, -26, -20, -28, -40)
        ..lineTo(-34, -65)
        ..cubicTo(-36, -74, -28, -76, -25, -68)
        ..lineTo(-18, -48)
        ..lineTo(-24, -84)
        ..cubicTo(-25, -94, -15, -96, -13, -86)
        ..lineTo(-8, -55)
        ..lineTo(-9, -95)
        ..cubicTo(-9, -105, 2, -104, 2, -95)
        ..lineTo(4, -55)
        ..lineTo(10, -86)
        ..cubicTo(12, -95, 22, -93, 21, -83)
        ..lineTo(16, -48)
        ..quadraticBezierTo(15, -33, 22, -39)
        ..lineTo(33, -52)
        ..cubicTo(42, -61, 48, -54, 42, -46)
        ..cubicTo(29, -29, 34, -25, 20, -13)
        ..quadraticBezierTo(13, -7, 16, 8)
        ..close(),
      color,
    );
    line(
      Path()
        ..moveTo(19, -37)
        ..quadraticBezierTo(4, -31, 6, -18)
        ..moveTo(-17, -41)
        ..quadraticBezierTo(-6, -43, 5, -38)
        ..moveTo(-11, -13)
        ..lineTo(-2, -11),
      umber,
    );
    box(-25, 1, 50, 56, 8, sleeve);
    box(-26, 0, 52, 17, 6, sleeve);
    for (double i = -20; i <= 20; i += 5) {
      mark(i, 4, i, 12, ivory, 1.2);
    }
    line(
      Path()
        ..moveTo(-42, -80)
        ..quadraticBezierTo(-50, -69, -45, -57)
        ..moveTo(-50, -83)
        ..lineTo(-54, -73),
      plum,
      2.3,
    );
    c.restore();
  }

  void cube(double x, double y, Color face, Color side) {
    shape(
      Path()
        ..moveTo(x, y)
        ..lineTo(x + 10, y - 5)
        ..lineTo(x + 51, y - 5)
        ..lineTo(x + 41, y),
      solar,
    );
    shape(
      Path()
        ..moveTo(x + 41, y)
        ..lineTo(x + 51, y - 5)
        ..lineTo(x + 51, y + 36)
        ..lineTo(x + 41, y + 41),
      side,
    );
    box(x, y, 42, 41, 2, face);
    for (int i = 0; i < 3; i++) {
      mark(
        x + 3,
        y + 5 + i * 3,
        x + 8 + i * 3,
        y + 4 + i * 3,
        const Color(0x65fff4cf),
        1,
      );
    }
  }

  void duck() {
    shape(
      Path()
        ..moveTo(49, 83)
        ..quadraticBezierTo(64, 96, 111, 78)
        ..quadraticBezierTo(110, 120, 77, 119)
        ..quadraticBezierTo(44, 119, 49, 83),
      gold,
    );
    oval(60, 77, 17, 18, gold);
    oval(55, 74, 2.6, 2.6, dark);
    shape(
      Path()
        ..moveTo(44, 75)
        ..lineTo(30, 81)
        ..lineTo(44, 84),
      red,
    );
    oval(80, 99, 16, 9, ivory);
    box(44, 112, 67, 8, 4, umber);
    for (final x in [57.0, 97.0]) {
      oval(x, 123, 11, 11, navy);
      oval(x, 123, 4, 4, coral);
    }
  }

  void play() {
    oval(163, 144, 207, 59, ivory);
    oval(170, 132, 130, 9, const Color(0xffead0ad));
    // Wooden pull duck, turned wheels and a loose cord.
    line(
      Path()
        ..moveTo(52, 109)
        ..quadraticBezierTo(24, 143, -4, 114),
      red,
      2,
    );
    duck();
    cube(132, 91, blue, navy);
    cube(182, 91, gold, umber);
    box(144, 105, 18, 29, 9, ivory);
    box(144, 115, 18, 17, 0, ivory);
    star(203, 112, 14, ivory);
    cube(158, 50, red, umber);
    oval(179, 70, 12, 12, solar);
    c.save();
    c.translate(183 + 7 * (1 - t), 46 - 13 * (1 - t));
    c.rotate(.12 * (1 - t));
    shape(
      Path()
        ..moveTo(-34, 4)
        ..lineTo(-2, -24)
        ..lineTo(7, -28)
        ..lineTo(39, 0)
        ..lineTo(30, 4),
      navy,
    );
    shape(
      Path()
        ..moveTo(-34, 4)
        ..lineTo(-2, -24)
        ..lineTo(30, 4),
      blue,
    );
    // Small fingers pinch the roof while lowering it onto the tower.
    shape(
      Path()
        ..moveTo(20, -60)
        ..lineTo(62, -32)
        ..cubicTo(49, -12, 42, -18, 38, -6)
        ..quadraticBezierTo(32, 9, 26, -4)
        ..quadraticBezierTo(17, 1, 16, -10)
        ..lineTo(8, -18)
        ..quadraticBezierTo(-4, -33, -19, -16)
        ..lineTo(-24, -5)
        ..cubicTo(-31, 2, -39, -8, -33, -19)
        ..cubicTo(-19, -41, 1, -33, 20, -60),
      light,
    );
    line(
      Path()
        ..moveTo(26, -4)
        ..lineTo(29, -13)
        ..moveTo(16, -10)
        ..lineTo(20, -16),
      coral,
    );
    shape(
      Path()
        ..moveTo(0, -36)
        ..quadraticBezierTo(-1, -19, 9, -11)
        ..quadraticBezierTo(20, -3, 20, -13)
        ..lineTo(17, -28),
      light,
    );
    line(
      Path()
        ..moveTo(0, -30)
        ..quadraticBezierTo(2, -16, 12, -10)
        ..quadraticBezierTo(21, -6, 20, -17),
      umber,
      1.2,
    );
    shape(
      Path()
        ..moveTo(18, -56)
        ..lineTo(56, -17)
        ..lineTo(88, -48)
        ..lineTo(42, -70),
      red,
    );
    mark(23, -55, 59, -20, ivory, 3);
    c.restore();
    for (int i = 0; i < 3; i++) {
      mark(135 + i * 5, 48 - i * 4, 126 + i * 6, 46 - i * 7, red, 2);
    }
    oval(269, 107, 27, 27, plum);
    line(
      Path()
        ..moveTo(253, 85)
        ..quadraticBezierTo(283, 100, 261, 131),
      solar,
      8,
    );
    line(
      Path()
        ..moveTo(283, 88)
        ..quadraticBezierTo(297, 108, 280, 128),
      coral,
      4,
    );
  }

  void book() {
    oval(169, 125, 139, 15, const Color(0xff94bdc9));
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.translate(170, 0);
      c.scale(side, 1);
      shape(
        Path()
          ..moveTo(-1, 43)
          ..lineTo(111, 36)
          ..lineTo(131, 123)
          ..quadraticBezierTo(65, 113, -1, 133),
        navy,
      );
      for (int i = 2; i >= 0; i--) {
        final edge = 94 + i * 6.0;
        shape(
          Path()
            ..moveTo(0, 45)
            ..quadraticBezierTo(41, 15 + i * 6, edge, 25 + i * 5)
            ..lineTo(edge + 16, 104 + i * 6)
            ..quadraticBezierTo(51, 90 + i * 6, 0, 127)
            ..close(),
          [ivory, peach, ivory][i],
        );
        line(
          Path()
            ..moveTo(4, 124)
            ..quadraticBezierTo(59, 93 + i * 6, edge + 14, 104 + i * 6),
          const Color(0xffbe8f68),
          .9,
        );
      }
      shape(
        Path()
          ..moveTo(0, 45)
          ..lineTo(7, 41)
          ..lineTo(6, 123)
          ..lineTo(0, 127),
        peach,
      );
      c.restore();
    }
    line(
      Path()
        ..moveTo(159, 128)
        ..quadraticBezierTo(170, 136, 181, 128),
      red,
      6,
    );
    shape(
      Path()
        ..moveTo(221, 101)
        ..lineTo(233, 99)
        ..lineTo(239, 138)
        ..lineTo(231, 132)
        ..lineTo(226, 140),
      red,
    );
    // The same sea crosses the gutter from the boat to the whale.
    for (final x in [79.0, 184.0]) {
      for (int i = 0; i < 3; i++) {
        final y = 84 + i * 8.0;
        line(
          Path()
            ..moveTo(x, y)
            ..quadraticBezierTo(x + 12, y - 7, x + 23, y)
            ..quadraticBezierTo(x + 35, y + 7, x + 47, y)
            ..quadraticBezierTo(x + 58, y - 7, x + 70, y),
          i == 1 ? blue : skyBlue,
          3,
        );
      }
    }
    oval(98, 47, 14, 14, solar);
    mark(119, 38, 119, 75, navy, 2);
    shape(
      Path()
        ..moveTo(115, 43)
        ..lineTo(115, 69)
        ..lineTo(88, 69),
      red,
    );
    shape(
      Path()
        ..moveTo(123, 47)
        ..lineTo(142, 69)
        ..lineTo(123, 69),
      gold,
    );
    shape(
      Path()
        ..moveTo(84, 72)
        ..lineTo(151, 72)
        ..lineTo(140, 83)
        ..lineTo(98, 83),
      navy,
    );
    shape(
      Path()
        ..moveTo(244, 63)
        ..quadraticBezierTo(243, 47, 232, 46)
        ..quadraticBezierTo(246, 42, 249, 52)
        ..quadraticBezierTo(256, 41, 265, 46)
        ..quadraticBezierTo(254, 50, 252, 63)
        ..cubicTo(247, 96, 177, 90, 185, 64)
        ..cubicTo(193, 37, 229, 70, 244, 63),
      blue,
    );
    oval(198, 65, 2, 2, navy);
    line(
      Path()
        ..moveTo(187, 71)
        ..quadraticBezierTo(193, 76, 198, 71),
      navy,
    );
    shape(
      Path()
        ..moveTo(217, 71)
        ..quadraticBezierTo(239, 72, 234, 82)
        ..quadraticBezierTo(223, 83, 217, 71),
      navy,
    );
    for (final i in [-1.0, 0.0, 1.0]) {
      line(
        Path()
          ..moveTo(207, 51)
          ..quadraticBezierTo(206 + i * 6, 40, 207 + i * 12, 41),
        blue,
        2,
      );
    }
    star(169, 27 - 7 * t, 9 + 6 * t, gold);
    star(146, 23, 6, red);
    star(188, 12, 5, ivory);
  }
}

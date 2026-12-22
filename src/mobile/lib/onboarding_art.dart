import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'routine_drawing.dart';
import 'routine_scene.dart';

class OnboardingArt extends StatelessWidget {
  const OnboardingArt(this.step, {super.key});
  final int step;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: TweenAnimationBuilder<double>(
          key: ValueKey((step, still)),
          duration: still
              ? Duration.zero
              : Duration(milliseconds: step == 5 ? 1500 : 1200),
          tween: Tween(begin: still ? 1.0 : 0.0, end: 1.0),
          builder: (_, t, _) => CustomPaint(painter: _Print(step, t)),
        ),
      ),
    );
  }
}

class _Print extends CustomPainter {
  const _Print(this.step, this.t);
  final int step;
  final double t;
  @override
  bool shouldRepaint(_Print old) => step != old.step || t != old.t;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final family = step == 0 || step == 5;
    final height = family ? 260.0 : 148.0;
    final scale = math.min(size.width / 340, size.height / height);
    canvas.save();
    canvas.translate(
      (size.width - 340 * scale) / 2,
      (size.height - height * scale) / 2,
    );
    canvas.scale(scale);
    final plate = _Story(canvas, t);
    switch (step) {
      case 1:
        plate.greeting();
      case 2:
        plate.mobile();
      case 3:
        plate.clock();
      case 4:
        plate.conversation();
      default:
        plate.reading(step == 5);
    }
    // Keep the grain inside the silhouette of the sky, off the page margins.
    canvas.clipPath(
      Path()..addOval(
        family
            ? const Rect.fromLTWH(31, 16, 278, 232)
            : const Rect.fromLTWH(65, 14, 210, 124),
      ),
    );
    RoutineDrawing.texture(canvas);
    if (family) {
      canvas.translate(0, 148);
      canvas.clipRect(const Rect.fromLTWH(0, 0, 340, 112));
      RoutineDrawing.texture(canvas);
    }
    canvas.restore();
  }
}

class _Story extends RoutineDrawing {
  _Story(super.c, super.t);
  static const dark = RoutineDrawing.dark,
      skin = RoutineDrawing.skin,
      light = RoutineDrawing.light,
      coral = RoutineDrawing.coral,
      gold = RoutineDrawing.gold,
      red = RoutineDrawing.red,
      blue = RoutineDrawing.blue,
      navy = RoutineDrawing.navy,
      ivory = RoutineDrawing.ivory,
      umber = RoutineDrawing.umber,
      plum = RoutineDrawing.plum;

  double phase(double start, double end) =>
      Interval(start, end, curve: Curves.easeOut).transform(t);

  void reading(bool finale) {
    // A window of sky behind the readers, with the sea from the book.
    oval(170, 132, 139, 116, finale ? skyBlue : solar);
    oval(96, 72, 36, 36, finale ? solar : ivory);
    for (final (x, y) in [(64.0, 89.0), (267.0, 111.0)]) {
      oval(x, y, 37, 7, ivory);
      oval(x - 9, y - 5, 13, 12, ivory);
      oval(x + 9, y - 4, 10, 9, ivory);
    }
    oval(171, 207, 162, 36, peach);
    oval(169, 221, 140, 22, const Color(0xffe7bb95));
    // The adult leans over the shoulder, one sleeve around the child.
    shape(
      Path()
        ..moveTo(98, 194)
        ..cubicTo(114, 106, 187, 102, 233, 107)
        ..cubicTo(292, 112, 315, 168, 298, 208)
        ..quadraticBezierTo(216, 222, 98, 194),
      navy,
    );
    line(
      Path()
        ..moveTo(188, 130)
        ..quadraticBezierTo(61, 115, 59, 188),
      blue,
      36,
    );
    shape(
      Path()
        ..moveTo(192, 90)
        ..lineTo(219, 127)
        ..quadraticBezierTo(247, 133, 257, 108)
        ..lineTo(232, 67),
      skin,
    );
    line(
      Path()
        ..moveTo(216, 131)
        ..quadraticBezierTo(246, 142, 262, 110),
      blue,
      5,
    );
    c.save();
    c.translate(finale ? 13 : 0, finale ? -6 : 0);
    c.translate(215, 74);
    c.rotate(finale ? 0.04 : -.13);
    c.translate(-215, -74);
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
    if (finale) {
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
    c.restore();

    shape(
      Path()
        ..moveTo(48, 202)
        ..quadraticBezierTo(54, 132, 101, 132)
        ..quadraticBezierTo(151, 128, 172, 200),
      coral,
    );
    line(
      Path()
        ..moveTo(90, 139)
        ..quadraticBezierTo(116, 165, 133, 139),
      ivory,
      4,
    );
    c.save();
    if (finale) oval(100, 133, 19, 12, light);
    c.translate(finale ? -14 : 0, finale ? -12 : 0);
    childFace(finale);
    c.restore();
    line(
      Path()
        ..moveTo(270, 147)
        ..quadraticBezierTo(303, 213, 246, 204),
      blue,
      44,
    );
    line(
      Path()
        ..moveTo(284, 151)
        ..quadraticBezierTo(300, 184, 280, 195),
      skyBlue,
      1.6,
    );
    for (int i = 0; i < 6; i++) {
      mark(268 + i * 3, 191 + i * 2, 264 + i * 2, 197 + i * 2, skyBlue, 1);
    }

    c.save();
    c.translate(34, 151 + 5 * (1 - phase(0, .48)));
    c.scale(.8, .71);
    book();
    c.restore();
    // Thumb on the cover, fingertips underneath.
    shape(
      Path()
        ..moveTo(281, 203)
        ..quadraticBezierTo(272, 197, 260, 196)
        ..cubicTo(246, 193, 246, 201, 256, 204)
        ..lineTo(265, 208)
        ..lineTo(244, 216)
        ..quadraticBezierTo(235, 223, 250, 222)
        ..quadraticBezierTo(242, 229, 256, 228)
        ..quadraticBezierTo(256, 235, 272, 227)
        ..quadraticBezierTo(289, 221, 281, 203),
      skin,
    );
    mark(249, 222, 263, 217, umber, 1);
    mark(255, 228, 269, 222, umber, 1);
    if (finale) {
      line(
        Path()
          ..moveTo(74, 162)
          ..quadraticBezierTo(97, 187, 127, 153),
        red,
        28,
      );
      mark(113, 147, 132, 165, ivory, 4);
      shape(
        Path()
          ..moveTo(119, 151)
          ..lineTo(141, 122)
          ..quadraticBezierTo(149, 116, 147, 127)
          ..lineTo(142, 139)
          ..quadraticBezierTo(158, 134, 152, 148)
          ..quadraticBezierTo(147, 159, 130, 161),
        light,
      );
      mark(143, 140, 139, 146, coral);
      // A folded boat lifts from the spread.
      c.save();
      c.translate(167, 128 + 32 * (1 - phase(.18, .7)));
      c.rotate(-.16);
      c.scale(.36 + .44 * phase(.18, .7));
      shape(
        Path()
          ..moveTo(-23, 1)
          ..lineTo(0, -25)
          ..lineTo(21, 1),
        ivory,
      );
      shape(
        Path()
          ..moveTo(-5, 0)
          ..lineTo(0, -25)
          ..lineTo(21, 1),
        gold,
      );
      shape(
        Path()
          ..moveTo(-34, -8)
          ..lineTo(17, 6)
          ..lineTo(22, 15)
          ..lineTo(-18, 15),
        red,
      );
      shape(
        Path()
          ..moveTo(-18, 15)
          ..lineTo(34, -8)
          ..lineTo(19, 15),
        coral,
      );
      c.restore();
    } else {
      line(
        Path()
          ..moveTo(71, 163)
          ..quadraticBezierTo(49, 198, 90, 197),
        red,
        30,
      );
      mark(83, 182, 79, 210, ivory, 4);
      shape(
        Path()
          ..moveTo(85, 186)
          ..quadraticBezierTo(95, 177, 104, 181)
          ..lineTo(125, 189)
          ..quadraticBezierTo(135, 197, 121, 196)
          ..lineTo(109, 193)
          ..quadraticBezierTo(117, 208, 92, 207)
          ..lineTo(82, 205),
        light,
      );
      mark(109, 193, 101, 191, coral);
      mark(105, 202, 101, 200, coral);
    }
    final glow = phase(.57, 1);
    star(36, 126, 15 * glow, gold);
    star(57, 47, 10 * glow, red);
    star(303, 85, 13 * glow, coral);
    if (finale) {
      star(142, 66, 14 * glow, gold);
      star(155, 40, 8 * glow, red);
      star(316, 115, 7 * glow, blue);
    }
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

  void bubble(
    double x,
    double y,
    double progress,
    Color color, {
    bool reply = false,
  }) {
    if (progress == 0) return;
    c.save();
    c.translate(x, y);
    c.scale(reply ? -progress : progress, progress);
    oval(0, 0, 46, 31, color);
    shape(
      Path()
        ..moveTo(-12, 23)
        ..quadraticBezierTo(-21, 38, -37, 38)
        ..lineTo(-29, 15),
      color,
    );
    for (int i = -2; i <= 2; i++) {
      final h = 12 - i.abs() * 4.0;
      mark(i * 8, -h, i * 8, h, ivory, 4);
    }
    c.restore();
  }

  void greeting() {
    oval(147, 81, 82, 59, solar);
    oval(149, 135, 92, 7, peach);
    c.save();
    c.translate(37, -40);
    c.clipRect(const Rect.fromLTWH(30, 40, 140, 175));
    shape(
      Path()
        ..moveTo(47, 175)
        ..quadraticBezierTo(95, 93, 164, 175),
      red,
    );
    line(
      Path()
        ..moveTo(82, 151)
        ..quadraticBezierTo(107, 169, 129, 148),
      ivory,
      4,
    );
    childFace(true);
    c.restore();
    bubble(242, 43, phase(.1, .65), blue);
    star(84, 42, 12, red);
    star(254, 103, 10, gold);
  }

  void mobile() {
    oval(170, 78, 104, 63, lilac);
    mark(170, 4, 170, 27, navy, 2);
    c.save();
    c.translate(170, 26);
    c.rotate(.16 * math.cos(3 * math.pi * t) * (1 - t));
    line(
      Path()
        ..moveTo(-82, 22)
        ..quadraticBezierTo(0, -19, 82, 22),
      umber,
      6,
    );
    oval(0, 0, 8, 8, coral);
    for (final side in [-1.0, 1.0]) {
      final x = side * 70, y = side < 0 ? 47.0 : 57.0;
      mark(x, 17, x, y, navy);
      oval(x, 27, 5, 5, blue);
      star(x, y + 11, 23, side < 0 ? red : plum);
      star(x, y + 11, 10, ivory);
    }
    mark(0, 5, 0, 60, navy);
    oval(0, 22, 6, 6, coral);
    oval(0, 75, 32, 32, gold);
    oval(14, 65, 29, 29, lilac);
    star(14, 65, 16, ivory);
    star(-109, 40, 8, gold);
    star(108, 51, 9, blue);
    c.restore();
  }

  void clock() {
    oval(166, 78, 107, 59, peach);
    oval(172, 130, 121, 10, solar);
    for (final side in [-1.0, 1.0]) {
      mark(145 + side * 27, 106, 145 + side * 36, 129, navy, 8);
      oval(145 + side * 40, 30, 20, 16, red);
    }
    oval(145, 70, 56, 56, blue);
    oval(145, 70, 47, 47, ivory);
    c.save();
    c.translate(145, 70);
    for (int i = 0; i < 12; i++) {
      mark(0, 39, 0, 42, navy, 2.5);
      c.rotate(math.pi / 6);
    }
    mark(0, 0, -20, -13, navy, 5);
    c.rotate(-.7 + 1.5 * phase(.1, .8));
    mark(0, 0, 0, -32, red, 4);
    oval(0, 0, 5, 5, navy);
    c.restore();
    cube(199, 89, gold, umber);
    star(220, 109, 15, ivory);
    cube(220, 45, red, umber);
    oval(241, 65, 12, 12, solar);
    star(72, 58, 12, blue);
  }

  void conversation() {
    oval(168, 87, 107, 53, skyBlue);
    c.save();
    c.translate(67, 61);
    c.scale(.6, .59);
    book();
    c.restore();
    bubble(117, 42, phase(.04, .46), blue);
    bubble(223, 51, phase(.45, .9), plum, reply: true);
  }
}

import 'dart:math' show pi;

import 'package:material_ui/material_ui.dart';

import 'journey_presentation.dart';
import 'routine_drawing.dart';
import 'routine_scene.dart';

class JourneyCover extends StatelessWidget {
  const JourneyCover(this.section, {super.key});
  final JourneySection section;

  @override
  Widget build(BuildContext context) {
    final items = section.chapters.expand((chapter) => chapter.rows);
    final scenes = section.chapters
        .where((chapter) => chapter.rows.isNotEmpty)
        .map((chapter) => RoutineScene.forRoutine(chapter.rows.first.routine));
    // A stable variation per equivalent pair, including when one is removed.
    final first = items.firstOrNull;
    final variant =
        first != null &&
        (first.group.codeUnits.fold<int>(0, (n, u) => n + u)).isOdd;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: AspectRatio(
          aspectRatio: 340 / 148,
          child: CustomPaint(
            painter: _Cover(
              scenes.firstOrNull,
              scenes.skip(1).firstOrNull,
              variant,
            ),
          ),
        ),
      ),
    );
  }
}

class _Cover extends CustomPainter {
  const _Cover(this.first, this.second, this.variant);
  final RoutineScene? first, second;
  final bool variant;

  @override
  bool shouldRepaint(_Cover old) =>
      first != old.first || second != old.second || variant != old.variant;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 340, size.height / 148);
    canvas.clipRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 340, 148),
        const Radius.circular(16),
      ),
    );
    final art = _Spread(canvas);
    final scenes = {first, second};
    if (scenes.contains(RoutineScene.arrival)) {
      art.arrival();
    } else if (scenes.contains(RoutineScene.window)) {
      art.window();
    } else if (scenes.contains(RoutineScene.dress)) {
      art.gettingReady(scenes.contains(RoutineScene.walk));
    } else if (scenes.contains(RoutineScene.morning)) {
      if (scenes.contains(RoutineScene.play)) {
        art.motion();
      } else {
        art.sunrise();
      }
    } else if (scenes.contains(RoutineScene.play)) {
      art.playroom(!variant);
    } else if (scenes.contains(RoutineScene.farewell)) {
      art.box(0, 0, 340, 148, 0, lilac);
      art.farewell();
    } else {
      art.box(0, 0, 340, 148, 0, first?.sky ?? skyBlue);
      art.book();
    }
    art.binding();
    RoutineDrawing.texture(canvas);
    canvas.restore();
  }
}

class _Spread extends RoutineDrawing {
  _Spread(Canvas canvas) : super(canvas, 1);
  static const ivory = RoutineDrawing.ivory,
      gold = RoutineDrawing.gold,
      red = RoutineDrawing.red,
      coral = RoutineDrawing.coral,
      blue = RoutineDrawing.blue,
      navy = RoutineDrawing.navy,
      plum = RoutineDrawing.plum,
      light = RoutineDrawing.light,
      umber = RoutineDrawing.umber;

  void binding() {
    box(0, 0, 11, 148, 0, const Color(0x260d2630));
    mark(14, 0, 14, 148, const Color(0x81fff7df));
    shape(
      Path()
        ..moveTo(289, 0)
        ..lineTo(311, 0)
        ..lineTo(311, 44)
        ..lineTo(300, 36)
        ..lineTo(289, 44),
      red,
    );
    star(300, 18, 8, ivory);
  }

  void sun(double x, double y) {
    oval(x, y, 27, 27, gold);
    for (int i = 0; i < 16; i++) {
      c.save();
      c.translate(x, y);
      c.rotate(i * pi / 8);
      mark(0, -32, 0, -38, gold, 2);
      c.restore();
    }
  }

  void sunrise() {
    box(0, 0, 340, 148, 0, const Color(0xffffeabc));
    sun(48, 61);
    shape(
      Path()
        ..moveTo(0, 98)
        ..quadraticBezierTo(73, 51, 143, 110)
        ..lineTo(340, 85)
        ..lineTo(340, 148)
        ..lineTo(0, 148),
      solar,
    );
    shape(
      Path()
        ..moveTo(0, 128)
        ..quadraticBezierTo(82, 83, 175, 133)
        ..lineTo(340, 114)
        ..lineTo(340, 148)
        ..lineTo(0, 148),
      peach,
    );
    // The voice crosses the space between the adult and a reclining child.
    shape(
      Path()
        ..moveTo(180, 148)
        ..quadraticBezierTo(249, 48, 309, 102)
        ..lineTo(340, 148),
      navy,
    );
    shape(
      Path()
        ..moveTo(220, 81)
        ..lineTo(248, 113)
        ..quadraticBezierTo(270, 111, 273, 94)
        ..lineTo(247, 60),
      RoutineDrawing.skin,
    );
    c.save();
    c.translate(57, 0);
    c.scale(.78);
    adultFace(smilingEyes: false);
    c.restore();
    c.save();
    c.translate(110, 104);
    c.rotate(-.69);
    c.scale(.74);
    c.translate(-108, -108);
    childFace(true);
    c.restore();
    shape(
      Path()
        ..moveTo(51, 148)
        ..quadraticBezierTo(153, 76, 218, 136)
        ..lineTo(222, 148),
      coral,
    );
    line(
      Path()
        ..moveTo(99, 123)
        ..quadraticBezierTo(139, 118, 169, 148),
      ivory,
      4,
    );
    line(
      Path()
        ..moveTo(285, 109)
        ..quadraticBezierTo(275, 160, 165, 143),
      blue,
      33,
    );
    line(
      Path()
        ..moveTo(293, 110)
        ..quadraticBezierTo(286, 135, 259, 137),
      skyBlue,
      2,
    );
    mark(180, 129, 178, 148, ivory, 4);
    shape(
      Path()
        ..moveTo(175, 133)
        ..lineTo(143, 121)
        ..quadraticBezierTo(130, 119, 142, 129)
        ..lineTo(115, 124)
        ..quadraticBezierTo(102, 126, 117, 132)
        ..quadraticBezierTo(99, 133, 117, 140)
        ..lineTo(138, 149)
        ..lineTo(174, 149),
      RoutineDrawing.skin,
    );
    mark(117, 132, 132, 135, umber, 1);
    oval(141, 37, 27, 17, blue);
    shape(
      Path()
        ..moveTo(151, 48)
        ..lineTo(168, 59)
        ..lineTo(161, 44),
      blue,
    );
    for (int i = -2; i <= 2; i++) {
      final h = 8 - i.abs() * 3.0;
      mark(141 + 6.0 * i, 37 - h, 141 + 6.0 * i, 37 + h, ivory, 2.5);
    }
  }

  void child(double x, double y, {bool excited = true}) {
    c.save();
    c.translate(x, y);
    shape(
      Path()
        ..moveTo(43, 212)
        ..quadraticBezierTo(45, 132, 99, 132)
        ..quadraticBezierTo(157, 132, 169, 212),
      coral,
    );
    line(
      Path()
        ..moveTo(83, 141)
        ..quadraticBezierTo(105, 174, 135, 139),
      ivory,
      4,
    );
    childFace(excited);
    c.restore();
  }

  void window() {
    box(0, 0, 340, 148, 0, skyBlue);
    oval(259, 30, 19, 19, ivory);
    oval(158, 42, 30, 5, ivory);
    oval(155, 38, 14, 9, ivory);
    shape(
      Path()
        ..moveTo(0, 83)
        ..quadraticBezierTo(194, 111, 340, 72)
        ..lineTo(340, 148)
        ..lineTo(0, 148),
      blue,
    );
    box(0, 0, 41, 148, 0, solar);
    box(133, 0, 8, 148, 0, ivory);
    box(0, 111, 340, 37, 0, ivory);
    box(0, 119, 340, 29, 0, peach);
    child(-17, -37);
    for (final x in [212.0, 226.0]) {
      mark(x, 98, x, 111, navy, 2);
      mark(x, 111, x - 6, 111, navy, 2);
    }
    shape(
      Path()
        ..moveTo(193, 69)
        ..quadraticBezierTo(230, 91, 278, 66)
        ..cubicTo(251, 118, 193, 110, 193, 69),
      red,
    );
    oval(207, 69, 19, 19, red);
    shape(
      Path()
        ..moveTo(190, 66)
        ..lineTo(176, 72)
        ..lineTo(190, 75),
      gold,
    );
    oval(201, 66, 2.5, 2.5, navy);
    shape(
      Path()
        ..moveTo(214, 80)
        ..quadraticBezierTo(232, 81, 254, 76)
        ..quadraticBezierTo(225, 104, 214, 80),
      solar,
    );
    for (int i = 0; i < 3; i++) {
      mark(167 + i * 2, 62 + i * 9, 157 + i * 2, 57 + i * 13, navy, 2);
    }
    line(
      Path()
        ..moveTo(65, 145)
        ..quadraticBezierTo(97, 154, 126, 130),
      red,
      24,
    );
    oval(139, 126, 17, 8, light);
    mark(144, 125, 154, 125, coral, 1);
    mark(143, 129, 153, 129, coral, 1);
    mark(122, 121, 130, 139, ivory, 3);
  }

  void ball(double x, double y) {
    oval(x, y, 23, 23, plum);
    line(
      Path()
        ..moveTo(x - 12, y - 19)
        ..quadraticBezierTo(x + 14, y - 3, x - 6, y + 22),
      solar,
      6,
    );
    line(
      Path()
        ..moveTo(x + 8, y - 21)
        ..quadraticBezierTo(x + 26, y, x + 10, y + 20),
      coral,
      3,
    );
  }

  void motion() {
    box(0, 0, 340, 148, 0, solar);
    sun(52, 30);
    oval(202, 168, 242, 81, ivory);
    oval(190, 131, 114, 10, peach);
    final arc = Path()
      ..moveTo(99, 107)
      ..cubicTo(135, -8, 190, 0, 219, 48);
    final track = arc.computeMetrics().first;
    for (double i = 0; i < track.length; i += 9) {
      line(track.extractPath(i, i + 4), umber, 1.5);
    }
    ball(223, 56);
    hand(77, 127, .68, -.34, light, red);
    hand(274, 128, -.76, .30, RoutineDrawing.skin, navy);
    cube(132, 91, blue, navy);
    star(153, 111, 14, ivory);
  }

  void playroom(bool dream) {
    box(0, 0, 340, 148, 0, dream ? lilac : peach);
    if (dream) {
      oval(76, 45, 31, 31, ivory);
      oval(88, 34, 28, 28, lilac);
      for (final (x, y) in [
        (38.0, 72.0),
        (117.0, 20.0),
        (275.0, 49.0),
        (310.0, 83.0),
      ]) {
        star(x, y, 9, gold);
      }
      c.save();
      c.translate(333, 0);
      c.scale(-1, 1);
      child(-14, -37);
      c.restore();
      shape(
        Path()
          ..moveTo(0, 100)
          ..cubicTo(83, 71, 147, 157, 340, 102)
          ..lineTo(340, 148)
          ..lineTo(0, 148),
        blue,
      );
      shape(
        Path()
          ..moveTo(0, 134)
          ..quadraticBezierTo(77, 94, 156, 127)
          ..quadraticBezierTo(220, 158, 340, 127)
          ..lineTo(340, 148)
          ..lineTo(0, 148),
        navy,
      );
      mark(131, 38, 131, 100, navy, 2);
      shape(
        Path()
          ..moveTo(126, 40)
          ..lineTo(74, 91)
          ..lineTo(126, 91),
        ivory,
      );
      shape(
        Path()
          ..moveTo(136, 48)
          ..lineTo(172, 91)
          ..lineTo(136, 91),
        gold,
      );
      shape(
        Path()
          ..moveTo(62, 96)
          ..lineTo(181, 96)
          ..lineTo(165, 118)
          ..lineTo(86, 118),
        red,
      );
      for (final x in [103.0, 126.0, 149.0]) {
        oval(x, 106, 4, 4, solar);
      }
    } else {
      oval(109, 68, 75, 75, solar);
      child(-23, -46, excited: false);
      box(0, 113, 340, 35, 0, ivory);
      oval(178, 129, 143, 10, peach);
      cube(240, 84, blue, navy);
      cube(240, 43, red, umber);
      star(261, 104, 14, ivory);
      oval(261, 63, 12, 12, solar);
      ball(218, 103);
      c.save();
      c.translate(119, 34);
      c.scale(.7);
      duck();
      c.restore();
      line(
        Path()
          ..moveTo(61, 112)
          ..quadraticBezierTo(60, 126, 113, 120),
        red,
        25,
      );
      mark(110, 109, 114, 132, ivory, 4);
      oval(125, 117, 15, 9, light);
      mark(131, 116, 138, 115, coral, 1);
      mark(129, 120, 137, 119, coral, 1);
    }
  }

  void gettingReady(bool outside) {
    box(0, 0, 340, 148, 0, outside ? solar : skyBlue);
    box(0, 113, 340, 35, 0, peach);
    if (outside) {
      box(23, 0, 99, 115, 0, ivory);
      box(28, 0, 88, 111, 0, skyBlue);
      shape(
        Path()
          ..moveTo(26, 110)
          ..lineTo(26, 0)
          ..lineTo(76, 9)
          ..lineTo(76, 138),
        blue,
      );
      oval(61, 70, 6, 6, gold);
      oval(204, 135, 118, 9, ivory);
      // A small rucksack and a pair of lace-ups by the open door.
      line(
        Path()
          ..moveTo(168, 40)
          ..quadraticBezierTo(184, 0, 202, 40),
        umber,
        8,
      );
      box(124, 58, 128, 65, 19, red);
      box(135, 31, 106, 103, 28, coral);
      box(147, 82, 82, 43, 12, red);
      mark(153, 94, 221, 94, solar, 2);
      mark(212, 94, 212, 101, solar, 4);
      star(188, 56, 17, ivory);
      for (int i = 0; i < 2; i++) {
        c.save();
        c.translate(200 + i * 29, 84 + i * 12);
        shape(
          Path()
            ..moveTo(0, 35)
            ..lineTo(4, 3)
            ..quadraticBezierTo(12, 11, 24, 3)
            ..lineTo(33, 16)
            ..quadraticBezierTo(67, 17, 65, 35),
          i == 0 ? navy : blue,
        );
        for (int j = 0; j < 3; j++) {
          mark(22 + j * 6, 11 + j * 2, 19 + j * 6, 16 + j * 2, ivory, 2);
        }
        box(-1, 33, 68, 7, 3, ivory);
        c.restore();
      }
    } else {
      box(157, 18, 127, 106, 5, umber);
      box(164, 24, 113, 90, 0, ivory);
      mark(171, 40, 270, 40, navy, 3);
      child(-22, -38);
      ball(229, 94);
      box(158, 92, 126, 39, 4, coral);
      mark(167, 102, 275, 102, peach, 2);
      box(207, 108, 27, 7, 3, umber);
      // The sleeve partly hides the ball inside the open drawer.
      shape(
        Path()
          ..moveTo(156, 55)
          ..lineTo(181, 44)
          ..quadraticBezierTo(194, 57, 207, 44)
          ..lineTo(232, 55)
          ..lineTo(220, 77)
          ..lineTo(213, 73)
          ..lineTo(213, 110)
          ..lineTo(173, 110)
          ..lineTo(173, 72)
          ..lineTo(163, 78),
        blue,
      );
      star(193, 78, 13, ivory);
      line(
        Path()
          ..moveTo(89, 126)
          ..quadraticBezierTo(123, 147, 150, 81),
        red,
        23,
      );
      oval(155, 72, 9, 15, light);
      mark(157, 62, 158, 70, coral, 1);
      mark(153, 60, 154, 69, coral, 1);
      mark(140, 83, 158, 92, ivory, 4);
    }
  }
}

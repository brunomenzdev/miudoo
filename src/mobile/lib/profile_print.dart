import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'profile_draft.dart';
import 'routine_drawing.dart';
import 'routine_scene.dart';

class ProfileIllustration extends StatefulWidget {
  const ProfileIllustration({super.key});
  @override
  State<ProfileIllustration> createState() => _ProfileIllustrationState();
}

class _ProfileIllustrationState extends State<ProfileIllustration> {
  bool finished = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) finished = true;
  }

  @override
  Widget build(BuildContext context) {
    Widget frame(double t) => CustomPaint(painter: _DrawingTogether(t));
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: AspectRatio(
          aspectRatio: 220 / 184,
          child: finished
              ? frame(1)
              : TweenAnimationBuilder<double>(
                  duration: const Duration(milliseconds: 960),
                  curve: Curves.easeInOut,
                  tween: Tween(begin: 0, end: 1),
                  builder: (_, t, _) => frame(t),
                  onEnd: () {
                    finished = true;
                  },
                ),
        ),
      ),
    );
  }
}

const _gold = RoutineDrawing.gold,
    _red = RoutineDrawing.red,
    _navy = RoutineDrawing.navy,
    _blue = RoutineDrawing.blue,
    _light = RoutineDrawing.light,
    _skin = RoutineDrawing.skin,
    _ivory = RoutineDrawing.ivory,
    _plum = RoutineDrawing.plum;

class _DrawingTogether extends CustomPainter {
  const _DrawingTogether(this.t);
  final double t;
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 220);
    final d = RoutineDrawing(c, t);
    d.oval(110, 160, 104, 14, const Color(0xffe2d6b9));
    d.oval(100, 91, 86, 73, solar);
    d.star(37, 40, 9, _gold);
    d.star(57, 23, 5, _red);
    // The adult leans in from behind the child's shoulder.
    d.shape(
      Path()
        ..moveTo(66, 140)
        ..quadraticBezierTo(75, 74, 148, 69)
        ..quadraticBezierTo(212, 73, 211, 142)
        ..close(),
      _blue,
    );
    d.oval(149, 86, 19, 18, _skin);
    c.save();
    c.translate(150, 57);
    c.rotate(-.38);
    c.scale(.69);
    c.translate(-214, -72);
    d.adultFace(smilingEyes: false);
    c.restore();
    d.shape(
      Path()
        ..moveTo(9, 145)
        ..quadraticBezierTo(10, 98, 61, 101)
        ..quadraticBezierTo(88, 99, 94, 143)
        ..close(),
      _red,
    );
    for (final x in [31.0, 43.0, 55.0]) {
      d.mark(x, 118, x - 5, 131, peach, 2.5);
    }
    c.save();
    c.translate(60, 85);
    c.rotate(.32);
    c.scale(.78);
    c.translate(-108, -108);
    d.childFace(false);
    c.restore();

    // The lower edge and shadow anchor the paper to the table.
    d.shape(
      Path()
        ..moveTo(52, 133)
        ..lineTo(154, 123)
        ..lineTo(183, 167)
        ..lineTo(66, 180)
        ..close(),
      const Color(0xffcfa679),
    );
    d.shape(
      Path()
        ..moveTo(51, 130)
        ..lineTo(154, 120)
        ..lineTo(182, 164)
        ..lineTo(66, 177)
        ..close(),
      _ivory,
    );
    d.line(
      Path()
        ..moveTo(75, 171)
        ..lineTo(172, 161),
      peach,
      1,
    );
    // One grown-up hand holds the sheet in place.
    d.line(
      Path()
        ..moveTo(192, 112)
        ..quadraticBezierTo(207, 148, 172, 144),
      _navy,
      27,
    );
    d.oval(165, 144, 17, 11, _skin);
    for (int i = 0; i < 3; i++) {
      d.mark(157, 141 + i * 5, 144 + i * 3, 141 + i * 6, _skin, 5);
    }
    d.mark(165, 138, 153, 132, _skin, 6);
    d.mark(147, 144, 155, 144, RoutineDrawing.umber, 1);
    d.mark(150, 149, 157, 149, RoutineDrawing.umber, 1);
    // The short last ray follows the pencil tip.
    d.oval(119, 147, 10, 9, solar);
    d.line(
      Path()..addOval(
        Rect.fromCenter(center: const Offset(119, 147), width: 19, height: 17),
      ),
      _gold,
      3,
    );
    for (int i = 0; i < 9; i++) {
      final a = (i - 4) * math.pi * 2 / 9;
      final r = i == 4 ? 13 + 7 * t : 18.0;
      d.mark(
        119 - 13 * math.cos(a),
        147 - 12 * math.sin(a),
        119 - r * math.cos(a),
        147 - r * .87 * math.sin(a),
        _gold,
        3,
      );
    }
    final x = 106 - 7 * t;
    d.line(
      Path()
        ..moveTo(25, 130)
        ..quadraticBezierTo(29, 150, x - 35, 141),
      _red,
      23,
    );
    d.mark(48, 141, x - 26, 137, _light, 15);
    d.mark(38, 133, 39, 147, peach, 3);
    d.oval(x - 23, 137, 13, 11, _light);
    void pencil(double x, double y, double a, Color color, double length) {
      c.save();
      c.translate(x, y);
      c.rotate(a);
      d.box(-length, -3.6, length - 7, 7.2, 1, color);
      d.mark(-length + 3, -1.5, -9, -1.5, _ivory, 1);
      d.shape(
        Path()
          ..moveTo(-8, -3.6)
          ..lineTo(0, 0)
          ..lineTo(-8, 3.6)
          ..close(),
        const Color(0xffd59a67),
      );
      d.mark(-2, 0, 0, 0, color, 2);
      c.restore();
    }

    pencil(x, 147, .73, _gold, 47);
    d.mark(x - 23, 132, x - 16, 135, _light, 9);
    d.mark(x - 21, 139, x - 14, 140, _light, 7);
    d.mark(x - 22, 136, x - 17, 137, RoutineDrawing.coral, 1.4);
    d.mark(x - 23, 141, x - 18, 143, RoutineDrawing.coral, 1.1);
    pencil(65, 154, -.09, _plum, 49);
    pencil(60, 163, .12, _blue, 41);
    c.save();
    c.clipRect(const Rect.fromLTWH(0, 0, 220, 184));
    c.scale(1.25);
    RoutineDrawing.texture(c);
    c.restore();
  }

  @override
  bool shouldRepaint(_DrawingTogether old) => t != old.t;
}

class PreferencePrint extends CustomPainter {
  const PreferencePrint(this.topic);
  final ProfileTopic topic;
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 48);
    final d = RoutineDrawing(c, 0);
    d.oval(24, 42, 18, 2.2, const Color(0xffe5d9bd));
    switch (topic) {
      case ProfileTopic.time:
        d.mark(16, 35, 12, 41, _navy, 3);
        d.mark(31, 35, 35, 41, _navy, 3);
        d.mark(14, 14, 34, 14, _navy, 3);
        d.oval(11, 10, 8, 6, _gold);
        d.mark(22, 4, 26, 4, _navy, 3);
        d.oval(37, 10, 8, 6, _gold);
        d.oval(24, 24, 17, 17, _gold);
        d.line(
          Path()..addOval(const Rect.fromLTWH(7, 7, 34, 34)),
          RoutineDrawing.umber,
          1.2,
        );
        d.oval(24, 24, 13, 13, _ivory);
        for (int i = 0; i < 12; i++) {
          final angle = i * math.pi / 6;
          d.oval(
            24 + 10.7 * math.cos(angle),
            24 + 10.7 * math.sin(angle),
            .85,
            .85,
            _gold,
          );
        }
        d.line(
          Path()
            ..moveTo(24, 16)
            ..lineTo(24, 24)
            ..lineTo(30, 27),
          _navy,
          2.6,
        );
        d.oval(24, 24, 2, 2, _red);
      case ProfileTopic.english:
        d.box(13, 16, 32, 22, 10, _plum);
        d.shape(
          Path()
            ..moveTo(30, 36)
            ..lineTo(40, 43)
            ..lineTo(39, 32)
            ..close(),
          _plum,
        );
        d.box(2, 5, 34, 25, 11, lilac);
        d.shape(
          Path()
            ..moveTo(9, 26)
            ..lineTo(7, 36)
            ..lineTo(18, 28)
            ..close(),
          lilac,
        );
        for (final (i, h) in [2.0, 5.0, 7.0, 4.0, 2.0].indexed) {
          d.mark(10 + i * 4.5, 17 - h, 10 + i * 4.5, 17 + h, _plum, 2.3);
        }
        for (int i = 0; i < 3; i++) {
          d.oval(23 + i * 6, 33, 1.4, 1.4, _ivory);
        }
      case ProfileTopic.routines:
        d.oval(13, 17, 10, 10, solar);
        d.line(
          Path()
            ..moveTo(9, 9)
            ..quadraticBezierTo(17, 15, 6, 22),
          _red,
          2,
        );
        d.box(26, 10, 14, 15, 2, _blue);
        d.star(33, 17, 5, _ivory);
        d.shape(
          Path()
            ..moveTo(13, 22)
            ..lineTo(21, 6)
            ..lineTo(31, 22)
            ..close(),
          _plum,
        );
        d.box(6, 21, 36, 20, 4, const Color(0xffd97950));
        d.box(3, 20, 42, 6, 2, peach);
        d.box(18, 29, 12, 4, 2, RoutineDrawing.umber);
      case ProfileTopic.personalization:
        d.box(4, 6, 40, 35, 10, skyBlue);
        for (final (i, x) in [17.0, 31.0, 21.0].indexed) {
          final y = 14.0 + i * 9;
          d.mark(11, y, 37, y, _navy, 2.2);
          d.oval(x, y, 4, 4, _blue);
          d.oval(x, y, 2.4, 2.4, _ivory);
        }
      default:
        break;
    }
    c.clipRect(const Rect.fromLTWH(0, 0, 48, 48));
    c.scale(.45);
    RoutineDrawing.texture(c);
  }

  @override
  bool shouldRepaint(PreferencePrint old) => topic != old.topic;
}

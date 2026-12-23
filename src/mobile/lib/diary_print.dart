import 'package:material_ui/material_ui.dart';

import 'field.dart';
import 'routine_drawing.dart';

class DiaryPrint extends CustomPainter {
  const DiaryPrint(this.blank);
  final bool blank;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 200);
    final d = RoutineDrawing(canvas, 0);
    const gold = RoutineDrawing.gold,
        red = RoutineDrawing.red,
        navy = RoutineDrawing.navy,
        blue = RoutineDrawing.blue;
    d.oval(100, 116, 92, 11, const Color(0xffded8bd));
    canvas.save();
    canvas.translate(94, 15);
    canvas.rotate(-.09);
    for (final side in [-1.0, 1.0]) {
      canvas.save();
      canvas.scale(side, 1);
      for (int layer = 3; layer >= 0; layer--) {
        final edge = 73.0 + layer * 4;
        final y = layer * 4.0;
        final page = Path()
          ..moveTo(-1, 19 + y)
          ..quadraticBezierTo(30, -2 + y, edge, 9 + y)
          ..lineTo(edge + 7, 81 + y)
          ..quadraticBezierTo(35, 70 + y, -1, 90 + y)
          ..close();
        d.shape(
          page,
          [
            const Color(0xfffffdf3),
            RoutineDrawing.ivory,
            const Color(0xffe2bd89),
            green,
          ][layer],
        );
        d.line(
          page,
          layer == 3 ? green : const Color(0xffb68051),
          layer == 3 ? 4 : 1,
        );
      }
      canvas.restore();
    }
    d.shape(
      Path()
        ..moveTo(-58, 6)
        ..lineTo(-46, 6)
        ..lineTo(-45, 39)
        ..lineTo(-52, 32)
        ..lineTo(-58, 38),
      red,
    );
    if (!blank) {
      d.oval(-31, 46, 19, 19, const Color(0xffffdf98));
      d.star(-31, 46, 16, red);
      for (int i = 0; i < 3; i++) {
        d.line(
          Path()
            ..moveTo(14, 32 + i * 11)
            ..quadraticBezierTo(34, 23 + i * 11, i == 2 ? 49 : 65, 27 + i * 11),
          blue,
          3,
        );
      }
      d.star(58, 65, 9, gold);
      d.star(46, 69, 4, red);
    }
    canvas.restore();
    canvas.save();
    canvas.translate(143, 98);
    canvas.rotate(-.98);
    d.box(10, -6, 74, 12, 3, gold);
    d.box(74, -6, 10, 12, 3, red);
    d.box(68, -6, 6, 12, 0, navy);
    d.mark(14, 3, 66, 3, rust, 2);
    d.shape(
      Path()
        ..moveTo(-4, 0)
        ..lineTo(11, -6)
        ..lineTo(11, 6),
      const Color(0xffe6b080),
    );
    d.mark(-4, 0, 0, 0, navy, 3);
    canvas.restore();
    d.star(85, 12, 11, gold);
    d.star(112, 9, 6, blue);
    d.star(13, 18, 7, red);
    RoutineDrawing.texture(canvas);
  }

  @override
  bool shouldRepaint(DiaryPrint old) => blank != old.blank;
}

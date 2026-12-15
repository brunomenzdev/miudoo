import 'dart:math';
import 'dart:ui' show PointMode;

import 'package:flutter/widgets.dart';

// Original field notebook engraving, drawn in the 390 × 150 study coordinates.
class Landscape extends CustomPainter {
  const Landscape();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / 390, size.height / 150);
    final pen = Paint();
    const pine = Color(0xff214635);
    const orange = Color(0xffed8549);
    void line(Offset a, Offset b, [Color color = pine]) {
      canvas.drawLine(
        a,
        b,
        pen
          ..color = color
          ..strokeWidth = 1.4,
      );
    }

    const sun = Offset(286, 87);
    final terrain = Path()..addOval(Rect.fromCircle(center: sun, radius: 50));
    canvas.drawCircle(sun, 50, pen..color = orange);
    for (int i = 0; i <= 12; i++) {
      final ray = Offset.fromDirection(pi + i * pi / 12);
      line(
        sun + ray * 54,
        sun + ray * (i % 3 == 0 ? 70 : 60),
        const Color(0xffc75a2b),
      );
    }
    for (final p in const [
      Offset(116, 67),
      Offset(154, 53),
      Offset(185, 49),
      Offset(218, 59),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(p.dx - 9, p.dy - 4)
          ..relativeQuadraticBezierTo(6, 0, 9, 4)
          ..relativeQuadraticBezierTo(3, -5, 10, -5),
        pen
          ..color = pine
          ..style = PaintingStyle.stroke,
      );
    }
    pen.style = PaintingStyle.fill;
    void hill(
      Color color,
      double x,
      double y,
      double cx,
      double cy,
      double end,
    ) {
      final ridge = Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(cx, cy, 400, end)
        ..lineTo(400, 160)
        ..lineTo(x, 160)
        ..close();
      terrain.addPath(ridge, Offset.zero);
      canvas.drawPath(ridge, pen..color = color);
    }

    hill(const Color(0xff818f53), 0, 89, 90, 96, 320);
    hill(const Color(0xffdbb965), 40, 145, 210, 17, 171);
    hill(const Color(0xff94a266), 140, 162, 248, 156, 85);
    hill(const Color(0xff376449), 0, 166, 128, 55, 291);
    for (int i = 0; i < 6; i++) {
      final base = Offset(84 + i * 20, 123 - 10 * sin(i * .6) - i * 5);
      final height = i == 2 ? 26.0 : 17.0;
      canvas.drawOval(
        Rect.fromCenter(
          center: base - Offset(0, height / 2),
          width: 8,
          height: height,
        ),
        pen..color = pine,
      );
      line(base, base + const Offset(0, 4));
    }
    void sprig(double x, double y, double rotation, double scale) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotation);
      canvas.scale(scale);
      line(Offset.zero, const Offset(0, -78));
      for (int i = 0; i < 6; i++) {
        final side = i.isEven ? 1.0 : -1.0;
        final base = -14.0 - i * 11;
        canvas.drawPath(
          Path()
            ..moveTo(0, base)
            ..relativeQuadraticBezierTo(side * 20, -5, side * 19, -29)
            ..relativeQuadraticBezierTo(-side * 18, 9, -side * 19, 29),
          pen..color = pine,
        );
      }
      canvas.restore();
    }

    sprig(12, 155, .19, .87);
    sprig(375, 160, -.16, 1.28);
    sprig(392, 158, -.12, .84);
    canvas.clipPath(terrain);
    final grain = Random(12);
    for (final tint in const [Color(0x300e2414), Color(0x44fffbea)]) {
      final dots = <Offset>[];
      for (int i = 0; i < 7500; i++) {
        final x = grain.nextDouble() * 390;
        final y = grain.nextDouble() * 150;
        dots.add(Offset(x, y));
      }
      canvas.drawPoints(
        PointMode.points,
        dots,
        pen
          ..strokeWidth = .85
          ..color = tint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(Landscape oldDelegate) => false;
}

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'field.dart';
import 'pt.dart';

class Landscape extends StatelessWidget {
  const Landscape({super.key, this.today = false, this.evening = false});
  final bool today, evening;
  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height < 700 ? 96.0 : 150.0;
    final stacked =
        MediaQuery.textScalerOf(context).scale(32) > 40 ||
        h < 110 ||
        MediaQuery.sizeOf(context).width < 350;
    final title = Padding(
      padding: const EdgeInsetsDirectional.only(start: 24, top: 12),
      child: Semantics(
        header: true,
        child: Text(
          days.first,
          style: serif(32).copyWith(fontStyle: FontStyle.italic),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (today && stacked) title,
        Stack(
          children: [
            RepaintBoundary(
              child: CustomPaint(
                size: Size(double.infinity, h),
                painter: _Print(evening),
              ),
            ),
            if (today && !stacked) title,
          ],
        ),
      ],
    );
  }
}

class _Print extends CustomPainter {
  const _Print(this.evening);
  final bool evening;
  @override
  bool shouldRepaint(_Print oldDelegate) => evening != oldDelegate.evening;
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 390, size.height / 150);
    c.clipRect(const Rect.fromLTWH(0, 0, 390, 150));
    final brush = Paint()..color = const Color(0xffee8847);
    final grain = Path();
    if (evening) {
      c.drawCircle(
        const Offset(278, 76),
        44,
        brush..color = const Color(0xffdaa351),
      );
      c.drawCircle(const Offset(260, 60), 38, brush..color = paper);
      for (final p in [
        const Offset(325, 35),
        const Offset(235, 42),
        const Offset(194, 23),
      ]) {
        c.drawPath(
          Path()
            ..moveTo(p.dx - 4, p.dy)
            ..relativeLineTo(3, -1)
            ..relativeLineTo(1, -6)
            ..relativeLineTo(1, 6)
            ..relativeLineTo(4, 1)
            ..relativeLineTo(-4, 1)
            ..relativeLineTo(-1, 5)
            ..relativeLineTo(-1, -5)
            ..close(),
          brush..color = rust,
        );
      }
    } else {
      grain.addOval(Rect.fromCircle(center: const Offset(286, 88), radius: 49));
      c.drawCircle(const Offset(286, 88), 49, brush);
      for (int i = 0; i < 12; i++) {
        final angle = pi + i * pi / 11;
        final d = Offset(cos(angle), sin(angle));
        c.drawLine(
          const Offset(286, 88) + d * 54,
          const Offset(286, 88) + d * (i % 3 == 0 ? 68 : 60),
          brush..strokeWidth = 1.5,
        );
      }
    }
    void hill(Color color, double y, double x, double peak, double end) {
      final hillPath = Path()
        ..moveTo(0, y)
        ..quadraticBezierTo(x, peak, 390, end)
        ..lineTo(390, 150)
        ..lineTo(0, 150)
        ..close();
      grain.addPath(hillPath, Offset.zero);
      c.drawPath(hillPath, brush..color = color);
    }

    hill(
      evening ? const Color(0xffbb9473) : const Color(0xffdaba6b),
      149,
      207,
      10,
      126,
    );
    hill(
      evening ? const Color(0xff809b91) : const Color(0xff94a269),
      85,
      204,
      193,
      86,
    );
    hill(const Color(0xff386147), 170, 135, 48, 209);
    hill(const Color(0xff345440), 256, 300, 166, 123);
    brush.color = green;
    for (int i = 0; i < 7; i++) {
      final x = 66 + i * 19.0;
      c.drawOval(
        Rect.fromCenter(
          center: Offset(x, 111 - i * 5.7),
          width: 8,
          height: 18 + i % 3 * 4,
        ),
        brush,
      );
    }
    if (!evening) {
      for (final (x, y) in [
        (116.0, 63.0),
        (149.0, 48.0),
        (180.0, 43.0),
        (213.0, 56.0),
      ]) {
        c.drawPath(
          Path()
            ..moveTo(x - 10, y)
            ..quadraticBezierTo(x - 4, y, x, y + 6)
            ..quadraticBezierTo(x + 3, y, x + 10, y),
          brush
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
    }
    brush.style = PaintingStyle.fill;
    for (final side in [false, true]) {
      c.save();
      if (side) {
        c.translate(390, 0);
        c.scale(-1, 1);
      }
      for (int i = 0; i < 2; i++) {
        c.save();
        c.translate(8 + i * 15, 155);
        c.rotate(side ? (i == 0 ? .12 : -.09) : (i == 0 ? .12 : .31));
        final h = side ? 101.0 - i * 21 : 63.0 - i * 10;
        c.drawLine(Offset.zero, Offset(0, -h), brush..strokeWidth = 2);
        for (int k = 0; k < 6; k++) {
          c.save();
          c.translate(0, -h + k * 8);
          c.rotate(k.isEven ? -.54 - k * .04 : .64 + k * .06);
          c.drawPath(
            Path()
              ..moveTo(0, 0)
              ..quadraticBezierTo(-10, -13, 0, -28)
              ..quadraticBezierTo(7, -12, 0, 0),
            brush,
          );
          c.restore();
        }
        c.restore();
      }
      c.restore();
    }
    c.clipPath(grain);
    final random = Random(19);
    for (int i = 0; i < 6800; i++) {
      final point = Offset(
        random.nextDouble() * 390,
        36 + random.nextDouble() * 114,
      );
      c.drawCircle(
        point,
        random.nextDouble() * .78,
        brush
          ..color = i.isEven
              ? const Color(0x3924301b)
              : const Color(0x40fff7dc),
      );
    }
  }
}

class Sprig extends StatelessWidget {
  const Sprig(this.count, {super.key, this.bloom = false});
  final int count;
  final bool bloom;
  @override
  Widget build(BuildContext context) {
    final animate = bloom && !MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      duration: animate ? const Duration(milliseconds: 360) : Duration.zero,
      curve: Curves.easeOut,
      tween: Tween(begin: animate ? 0.0 : 1.0, end: 1.0),
      builder: (_, value, _) =>
          CustomPaint(size: const Size(100, 66), painter: _Sprig(count, value)),
    );
  }
}

class _Sprig extends CustomPainter {
  const _Sprig(this.count, this.value);
  final int count;
  final double value;
  @override
  bool shouldRepaint(_Sprig old) => old.count != count || old.value != value;
  @override
  void paint(Canvas c, Size size) {
    final b = Paint()
      ..color = green
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    c.drawPath(
      Path()
        ..moveTo(4, 60)
        ..quadraticBezierTo(34, 55, 74, 19),
      b,
    );
    final leaves = min(5, count + 1);
    for (var i = 0; i < leaves; i++) {
      c.save();
      c.translate(16 + i * 12, 57 - i * 5 - i * i * .5);
      c.rotate(i.isEven ? -.39 + i * .12 : 1.64);
      if (i == leaves - 1) c.scale(value);
      b
        ..style = PaintingStyle.fill
        ..color = i.isEven ? green : const Color(0xff748957);
      c.drawPath(
        Path()
          ..moveTo(0, 0)
          ..cubicTo(-10, -9, -5, -20, 2, -28)
          ..quadraticBezierTo(12, -12, 0, 0),
        b,
      );
      c.drawLine(
        Offset.zero,
        const Offset(1, -18),
        b
          ..strokeWidth = .7
          ..color = paper,
      );
      c.restore();
    }
    c.drawCircle(const Offset(79, 15), 5 * value, b..color = rust);
    c.drawCircle(const Offset(83, 26), 3 * value, b);
  }
}

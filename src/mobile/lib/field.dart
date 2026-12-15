import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'journal.dart';
import 'pt.dart';

const paper = Color(0xfffaf5e8),
    ink = Color(0xff26392d),
    green = Color(0xff214635),
    rust = Color(0xff8b4026),
    rule = Color(0xffc9cbb5);
const gap = SizedBox(height: 16), space = SizedBox(height: 24);
TextStyle serif(double size) => TextStyle(
  fontFamily: 'serif',
  fontSize: size,
  height: size >= 32 ? 1.1 : 1.28,
  color: green,
);
Widget heading(String title, [double size = 32]) =>
    Semantics(header: true, child: Text(title, style: serif(size)));
Widget label(String text) => Text(
  text,
  style: const TextStyle(color: rust, fontWeight: FontWeight.w600),
);
Widget live(String text) => Semantics(liveRegion: true, child: label(text));
Widget line([bool strong = false]) =>
    Divider(height: 1, thickness: 1, color: strong ? green : rule);

Widget control(
  String title,
  VoidCallback? act, {
  bool primary = false,
  bool? selected,
  String? semantics,
  Widget? content,
}) {
  final height = primary
      ? 54.0
      : content != null
      ? 73.0
      : 48.0;
  return Semantics(
    selected: selected,
    child: TextButton(
      onPressed: act,
      style: ButtonStyle(
        alignment: Alignment.centerLeft,
        minimumSize: WidgetStatePropertyAll(
          Size(primary || content != null ? double.infinity : 48, height),
        ),
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(
            horizontal: primary
                ? 20
                : selected != null
                ? 12
                : 0,
            vertical: content == null ? 8 : 12,
          ),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        side: WidgetStateProperty.resolveWith(
          (s) =>
              s.contains(WidgetState.focused) || s.contains(WidgetState.pressed)
              ? BorderSide(width: 3, color: primary ? rust : ink)
              : selected != null
              ? BorderSide(color: green, width: selected ? 2 : 1)
              : BorderSide.none,
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => primary && s.contains(WidgetState.disabled)
              ? rule
              : primary
              ? (s.contains(WidgetState.pressed) ? ink : green)
              : selected == true
              ? rule
              : Colors.transparent,
        ),
        foregroundColor: WidgetStatePropertyAll(
          primary && act != null ? paper : green,
        ),
        textStyle: WidgetStatePropertyAll(
          TextStyle(
            fontWeight: selected == false ? FontWeight.w400 : FontWeight.w600,
            fontSize: primary ? 18 : 16,
            height: 1.35,
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (selected == true)
            const Padding(
              padding: EdgeInsetsDirectional.only(end: 6),
              child: Icon(Icons.check, size: 18),
            ),
          Flexible(
            fit: primary || content != null ? FlexFit.tight : FlexFit.loose,
            child:
                content ??
                Text(
                  title,
                  semanticsLabel: semantics,
                  style: TextStyle(
                    decoration: primary || selected != null
                        ? null
                        : TextDecoration.underline,
                    decorationColor: green,
                  ),
                ),
          ),
          if (primary || content != null)
            const Padding(
              padding: EdgeInsetsDirectional.only(start: 8),
              child: Icon(Icons.arrow_forward, size: 22),
            ),
        ],
      ),
    ),
  );
}

Widget mainAction(String text, VoidCallback act, {String? semantics}) =>
    control(text, act, primary: true, semantics: semantics);
Widget choices(List<String> titles, int? current, ValueChanged<int> select) =>
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (i, t) in titles.indexed)
          control(t, () => select(i), selected: i == current),
      ],
    );
Widget option(Entry a, Journal j, VoidCallback act, {bool explain = true}) =>
    Column(
      children: [
        line(),
        control(
          a.name,
          act,
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                a.name,
                semanticsLabel: !explain && a.phase != j.phase
                    ? '${a.name}. ${a.reason(j)}'
                    : null,
                style: serif(20).copyWith(fontWeight: FontWeight.normal),
              ),
              const SizedBox(height: 4),
              Text.rich(
                TextSpan(
                  text: '${a.minutes} min',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  children: [
                    TextSpan(
                      text: '  ·  ${a.routine}  ·  ${practices(j.count(a.id))}',
                      style: const TextStyle(fontWeight: FontWeight.normal),
                    ),
                  ],
                ),
                style: const TextStyle(fontSize: 15),
              ),
              if (explain && !j.fits(a)) label(a.reason(j)),
            ],
          ),
        ),
      ],
    );

class Landscape extends StatelessWidget {
  const Landscape({super.key, this.today = false});
  final bool today;
  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height < 700 ? 96.0 : 150.0;
    final stacked = MediaQuery.textScalerOf(context).scale(32) > 40 || h < 110;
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
                painter: const _Print(),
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
  const _Print();
  @override
  bool shouldRepaint(_Print oldDelegate) => false;
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 390, size.height / 150);
    c.clipRect(const Rect.fromLTWH(0, 0, 390, 150));
    final brush = Paint()..color = const Color(0xffee8847);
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
    void hill(Color color, double y, double x, double peak, double end) {
      c.drawPath(
        Path()
          ..moveTo(0, y)
          ..quadraticBezierTo(x, peak, 390, end)
          ..lineTo(390, 150)
          ..lineTo(0, 150)
          ..close(),
        brush..color = color,
      );
    }

    hill(const Color(0xffdaba6b), 149, 207, 10, 126);
    hill(const Color(0xff94a269), 85, 204, 193, 86);
    hill(const Color(0xff386147), 160, 125, 56, 176);
    brush.color = green;
    for (int i = 0; i < 7; i++) {
      final x = 62 + i * 19.0;
      c.drawOval(
        Rect.fromCenter(
          center: Offset(x, 113 - i * 6.1),
          width: 8,
          height: 18 + i % 3 * 4,
        ),
        brush,
      );
    }
    for (final (x, y) in [
      (116.0, 63.0),
      (149.0, 48.0),
      (180.0, 43.0),
      (213.0, 56.0),
    ]) {
      c.drawPath(
        Path()
          ..moveTo(x - 10, y)
          ..quadraticBezierTo(x - 4, y, x, y + 5)
          ..quadraticBezierTo(x + 3, y, x + 10, y)
          ..lineTo(x, y + 3)
          ..close(),
        brush,
      );
    }
    for (final side in [false, true]) {
      c.save();
      if (side) {
        c.translate(390, 0);
        c.scale(-1, 1);
      }
      for (int i = 0; i < 2; i++) {
        c.save();
        c.translate(8 + i * 15, 155);
        c.rotate(i == 0 ? .16 : .31);
        final h = side ? 101.0 : 63.0;
        c.drawLine(Offset.zero, Offset(0, -h), brush..strokeWidth = 2);
        for (int k = 0; k < 6; k++) {
          c.save();
          c.translate(0, -h + k * 7);
          c.rotate(k.isEven ? -.54 : .77);
          c.drawPath(
            Path()
              ..moveTo(0, 0)
              ..quadraticBezierTo(-10, -13, 0, -28)
              ..quadraticBezierTo(10, -12, 0, 0),
            brush,
          );
          c.restore();
        }
        c.restore();
      }
      c.restore();
    }
    final random = Random(19);
    for (int i = 0; i < 8500; i++) {
      final point = Offset(
        random.nextDouble() * 390,
        random.nextDouble() * 150,
      );
      c.drawCircle(
        point,
        random.nextDouble() * .78,
        brush
          ..color = i.isEven
              ? const Color(0x24955830)
              : const Color(0x40fff7dc),
      );
    }
  }
}

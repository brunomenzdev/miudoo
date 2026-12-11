import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../content/strings.dart';
import '../theme/app_theme.dart';

class BrandTitle extends StatelessWidget {
  const BrandTitle({super.key});
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Miudoo English',
    child: ExcludeSemantics(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(S.brand, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(width: 10),
            const Eyebrow(S.english),
          ],
        ),
      ),
    ),
  );
}

class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(T.inset, 12, T.inset, 36),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );
}

class EditorialTitle extends StatelessWidget {
  const EditorialTitle(this.title, {super.key, this.body, this.large = true});
  final String title;
  final String? body;
  final bool large;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: T.inset),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: large
              ? Theme.of(context).textTheme.displaySmall
              : Theme.of(context).textTheme.headlineMedium,
        ),
        if (body != null) ...[
          const SizedBox(height: T.gap),
          Text(body!, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ],
    ),
  );
}

class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 12),
    child: Text(text, style: Theme.of(context).textTheme.labelSmall),
  );
}

class DraftNotice extends StatelessWidget {
  const DraftNotice({super.key, this.expanded = false});
  final bool expanded;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: T.gap),
    child: Text(
      expanded ? S.disclaimer : S.prototype,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
    ),
  );
}

class PrimaryAction extends StatelessWidget {
  const PrimaryAction(
    this.label, {
    super.key,
    required this.onPressed,
    this.icon,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: T.gap),
    child: FilledButton(
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(child: Text(label, textAlign: TextAlign.center)),
          if (icon != null) ...[
            const SizedBox(width: 12),
            Icon(icon, size: 20),
          ],
        ],
      ),
    ),
  );
}

class SelectionRow extends StatelessWidget {
  const SelectionRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onTap,
  });
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? T.sage : Colors.transparent,
        borderRadius: BorderRadius.circular(T.radius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(T.radius),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 5),
                        Text(subtitle!),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: T.forest,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class QuietPanel extends StatelessWidget {
  const QuietPanel({super.key, required this.child, this.color = T.sage});
  final Widget child;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(T.inset),
    color: color,
    child: child,
  );
}

/// Original vector artwork: two organic leaves, a shared seed and a quiet orbit.
/// Decorative; equivalent meaning is provided by adjacent text.
class LivingIllustration extends StatelessWidget {
  const LivingIllustration({super.key, this.growth = 0, this.height = 200});
  final int growth;
  final double height;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _LivingPainter(growth)),
    ),
  );
}

class _LivingPainter extends CustomPainter {
  _LivingPainter(this.growth);
  final int growth;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 340, size.height / 220);
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);
    final p = Paint()..color = const Color(0xFFE5DCC9);
    canvas.drawOval(const Rect.fromLTWH(-130, -88, 260, 178), p);
    p.color = T.clay;
    canvas.drawCircle(const Offset(86, -52), 18, p);
    p.color = T.forest;
    p.style = PaintingStyle.stroke;
    p.strokeWidth = 3;
    p.strokeCap = StrokeCap.round;
    final stem = Path()
      ..moveTo(0, 76)
      ..cubicTo(-8, 25, 9, -2, 0, growth == 0 ? -30 : -68);
    canvas.drawPath(stem, p);
    p.style = PaintingStyle.fill;
    final leftLeaf = Path()
      ..moveTo(-2, 16)
      ..cubicTo(-66, 24, -95, -16, -83, -47)
      ..cubicTo(-34, -51, -9, -18, -2, 16);
    canvas.drawPath(leftLeaf, p);
    p.color = const Color(0xFF829A73);
    final rightLeaf = Path()
      ..moveTo(1, -8)
      ..cubicTo(13, -59, 49, -78, 78, -66)
      ..cubicTo(76, -24, 46, -1, 1, -8);
    canvas.drawPath(rightLeaf, p);
    p.color = const Color(0xFFBC8955);
    canvas.drawOval(const Rect.fromLTWH(-38, 65, 76, 17), p);
    if (growth > 0) {
      p.color = T.clay;
      for (var i = 0; i < 5; i++) {
        final angle = i * 2 * math.pi / 5;
        canvas.drawCircle(
          Offset(math.cos(angle) * 14, -70 + math.sin(angle) * 14),
          12,
          p,
        );
      }
      p.color = T.paper;
      canvas.drawCircle(const Offset(0, -70), 7, p);
    }
    if (growth > 2) {
      p.color = T.forest;
      canvas.drawOval(const Rect.fromLTWH(60, 48, 15, 28), p);
      p.color = const Color(0xFF829A73);
      canvas.drawOval(const Rect.fromLTWH(-79, 53, 21, 19), p);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LivingPainter oldDelegate) =>
      growth != oldDelegate.growth;
}

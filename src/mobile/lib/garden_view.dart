import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'field.dart';
import 'practice.dart';
import 'local_pt.dart';
import 'weekly.dart';

class GardenView extends StatefulWidget {
  const GardenView({
    super.key,
    required this.events,
    required this.plan,
    required this.now,
    required this.saved,
    required this.offer,
    required this.changeGoal,
    required this.dismiss,
    required this.earned,
    this.confirmation,
    this.growing,
  });
  final List<Practice> events;
  final WeeklyPlan plan;
  final DateTime now;
  final bool saved, offer;
  final String? confirmation, growing;
  final ValueChanged<int>? changeGoal;
  final VoidCallback dismiss;
  final Set<Milestone> earned;
  @override
  State<GardenView> createState() => _GardenViewState();
}

class _GardenViewState extends State<GardenView> {
  bool editing = false;
  @override
  Widget build(BuildContext context) {
    final summary = ProgressSummary(widget.events, widget.plan);
    final garden = summary.garden;
    final earlier = widget.saved
        ? summary.awards.difference(widget.earned)
        : summary.awards;
    final journeys = widget.events.map((e) => e.journey).toSet();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading(LocalPt.garden),
        gap,
        if (widget.saved) ...[
          live(widget.confirmation ?? LocalPt.done),
          if (widget.earned.isNotEmpty)
            label(
              '${LocalPt.newAwards} · ${widget.earned.map(LocalPt.award).join(" · ")}',
            ),
          control(LocalPt.dismiss, widget.dismiss),
          gap,
        ],
        Text(LocalPt.total(garden)),
        gap,
        if (journeys.isEmpty) const Text(LocalPt.emptyHistory),
        for (final journey in journeys) ...[
          TweenAnimationBuilder<double>(
            duration: widget.saved && !MediaQuery.disableAnimationsOf(context)
                ? const Duration(milliseconds: 360)
                : Duration.zero,
            tween: Tween(
              begin:
                  widget.saved &&
                      (widget.growing ?? widget.events.last.journey) == journey
                  ? 0.0
                  : 1.0,
              end: 1.0,
            ),
            curve: Curves.easeOut,
            builder: (_, value, _) => CustomPaint(
              size: const Size(double.infinity, 130),
              painter: GardenPlant(
                garden.growth(journey),
                garden.flowered(journey),
                value,
              ),
            ),
          ),
          Text(LocalPt.growth(journey, garden)),
          gap,
          line(),
          gap,
        ],
        Text(LocalPt.weekly(summary, widget.now)),
        if (widget.offer || editing) ...[
          gap,
          heading(LocalPt.goalTitle, 24),
          gap,
          const Text(LocalPt.goalHint),
          gap,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var n = 1; n <= 7; n++)
                control(
                  LocalPt.days(n),
                  () => widget.changeGoal!(n),
                  selected: widget.plan.goal(widget.now) == n,
                ),
            ],
          ),
          if (widget.offer)
            control(LocalPt.skipGoal, () => widget.changeGoal!(2)),
          if (widget.plan.goal(widget.now) != 0)
            control(LocalPt.pauseGoal, () => widget.changeGoal!(0)),
          if (!widget.offer)
            control(
              LocalPt.cancel,
              () => setState(() {
                editing = false;
              }),
            ),
        ] else if (widget.changeGoal != null)
          control(
            LocalPt.editGoal,
            () => setState(() {
              editing = true;
            }),
          ),
        gap,
        Text(LocalPt.totals(summary)),
        if (earlier.isNotEmpty) ...[
          space,
          heading(LocalPt.awards, 24),
          gap,
          for (final award in earlier) Text(LocalPt.award(award)),
        ],
      ],
    );
  }
}

/// Successive leaves and seed heads follow the practice count, including
/// after flowering. Each plant is drawn from its persisted history.
class GardenPlant extends CustomPainter {
  const GardenPlant(this.count, this.flowered, this.value);
  final int count;
  final bool flowered;
  final double value;
  @override
  bool shouldRepaint(GardenPlant old) =>
      old.count != count || old.flowered != flowered || old.value != value;
  @override
  void paint(Canvas c, Size size) {
    final brush = Paint()
      ..color = green
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    c.translate(size.width / 2, 122);
    c.drawPath(
      Path()
        ..moveTo(-55, 0)
        ..quadraticBezierTo(0, -4, 55, 0),
      brush,
    );
    final height = 65.0 + min(20, count * 3);
    c.drawPath(
      Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(-14, -height * .6, 0, -height),
      brush,
    );
    final leaves = 2 + (count - 1) % 10;
    for (var i = 0; i < leaves; i++) {
      final t = (i + 1) / (leaves + 2);
      c.save();
      c.translate(-28 * t * (1 - t), -t * height);
      c.rotate((i.isEven ? -1 : 1) * (1.3 - t * .6));
      if (i == leaves - 1) c.scale(value);
      final length = 37 - 13 * t;
      brush
        ..color = i.isEven ? green : const Color(0xff748957)
        ..style = PaintingStyle.fill;
      c.drawPath(
        Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(-15, -length * .48, 2, -length)
          ..quadraticBezierTo(13, -length * .5, 0, 0),
        brush,
      );
      c.drawLine(
        Offset.zero,
        Offset(1, -length * .75),
        brush
          ..color = paper
          ..strokeWidth = .7,
      );
      c.restore();
    }
    c.translate(0, -height);
    c.scale(value);
    if (flowered) {
      for (int i = 0; i < 7; i++) {
        c.rotate(2 * pi / 7);
        c.drawOval(const Rect.fromLTWH(-5, -20, 10, 17), brush..color = rust);
      }
    }
    c.drawCircle(
      Offset.zero,
      5,
      brush..color = flowered ? const Color(0xffdb9e50) : rust,
    );
    for (var i = 0; i < min(12, count ~/ 10); i++) {
      c.drawCircle(
        Offset((i.isEven ? -1 : 1) * (42.0 + 4 * (i % 3)), -12.0 - i * 6),
        2.5,
        brush..color = rust,
      );
    }
  }
}

import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'field.dart';
import 'garden_scene.dart';
import 'practice.dart';
import 'local_pt.dart';
import 'weekly.dart';

class GardenSkeleton extends StatelessWidget {
  const GardenSkeleton({super.key});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final height in [40.0, 170.0, 64.0]) ...[
        Container(
          height: height,
          decoration: BoxDecoration(
            color: gardenTrack,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        gap,
      ],
    ],
  );
}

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
    this.receipt,
    this.confirmation,
    this.growing,
    this.confirmedIntent,
    this.profile,
    this.back,
  });
  final Widget? receipt;
  final List<Practice> events;
  final WeeklyPlan plan;
  final DateTime now;
  final bool saved, offer;
  final String? confirmation, growing, profile, confirmedIntent;
  final VoidCallback? back;
  final ValueChanged<int>? changeGoal;
  final VoidCallback dismiss;
  final Set<Milestone> earned;
  @override
  State<GardenView> createState() => _GardenViewState();
}

class _GardenViewState extends State<GardenView> {
  bool editing = false;
  bool celebrating = false;
  Timer? notice;

  @override
  void initState() {
    super.initState();
    if (widget.saved) celebrate();
  }

  void celebrate() {
    celebrating = true;
    notice?.cancel();
    notice = Timer(
      const Duration(seconds: 4),
      () => setState(() => celebrating = false),
    );
  }

  @override
  void didUpdateWidget(GardenView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.saved && !oldWidget.saved) celebrate();
    if (widget.plan != oldWidget.plan || widget.changeGoal == null) {
      editing = false;
    }
  }

  @override
  void dispose() {
    notice?.cancel();
    super.dispose();
  }

  void details(ProgressSummary summary, List<String> journeys) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: paper,
      useSafeArea: true,
      isScrollControlled: true,
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              heading(LocalPt.garden),
              gap,
              Text(LocalPt.totals(summary)),
              for (final journey in journeys) ...[
                gap,
                line(),
                gap,
                Text(LocalPt.growth(journey, summary.garden)),
              ],
              if (summary.awards.isNotEmpty) ...[
                space,
                heading(LocalPt.awards, 24),
                gap,
                for (final award in summary.awards) Text(LocalPt.award(award)),
              ],
              gap,
              control(
                MaterialLocalizations.of(context).closeButtonLabel,
                () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final summary = ProgressSummary(widget.events, widget.plan);
    final garden = summary.garden;
    final journeys = widget.events
        .where((e) => e.child == 'local')
        .map((e) => e.journey)
        .toSet()
        .toList();
    final still =
        MediaQuery.disableAnimationsOf(context) || widget.receipt != null;
    final growing = widget.saved && journeys.isNotEmpty
        ? widget.growing ?? widget.events.last.journey
        : null;
    final intent = widget.confirmedIntent ?? widget.events.lastOrNull?.intent;
    final before = growing == null
        ? null
        : Garden(widget.events.where((e) => e.intent != intent), 'local');
    final changed = growing != null && before != null && (celebrating || still);
    final inset = EdgeInsets.symmetric(
      horizontal: widget.profile == null ? 0 : 24,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.profile != null) ...[
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 54),
            child: Padding(
              padding: inset,
              child: Row(
                children: [
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      padding: EdgeInsets.zero,
                      foregroundColor: green,
                    ),
                    onPressed: widget.back,
                    icon: const Icon(Icons.arrow_back, size: 22),
                    label: const Text(LocalPt.back),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.profile!,
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        color: rust,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          line(),
          const SizedBox(height: 10),
        ],
        if (widget.receipt != null)
          widget.receipt!
        else ...[
          Padding(
            padding: inset,
            child: Semantics(
              header: true,
              child: Text(
                LocalPt.garden,
                style: serif(38).copyWith(height: 44 / 38),
              ),
            ),
          ),
          GardenScene(
            garden: garden,
            journeys: journeys,
            growing: growing,
            still: still,
          ),
        ],
        Padding(
          padding: inset,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: still ? 1.0 : 0.0, end: 1.0),
            duration: still ? Duration.zero : const Duration(milliseconds: 700),
            curve: Curves.easeOut,
            builder: (_, value, child) => Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 14 * (1 - value)),
                child: child,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                if (garden.practices == 0) ...[
                  const Text(LocalPt.waitingSeed),
                  gap,
                ],
                if (changed && widget.receipt == null) ...[
                  live(
                    garden.flowered(growing) && !before.flowered(growing)
                        ? LocalPt.newFlower
                        : garden.growth(growing) > 6
                        ? LocalPt.gardenGrew
                        : LocalPt.newLeaf,
                  ),
                  gap,
                ],
                _Counts(garden, still ? null : before),
                gap,
                line(),
                gap,
                _Week(summary, widget.now, still),
                gap,
                line(),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 12,
                  children: [
                    if (widget.changeGoal != null && !widget.offer && !editing)
                      control(
                        LocalPt.editGoal,
                        () => setState(() => editing = true),
                      ),
                    control(
                      LocalPt.gardenDetails,
                      () => details(summary, journeys),
                    ),
                  ],
                ),
                if (widget.changeGoal != null && (widget.offer || editing)) ...[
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
                ],
                if (garden.practices > 0) ...[gap, Text(LocalPt.total(garden))],
                if (widget.saved) ...[
                  gap,
                  if (widget.receipt == null)
                    live(widget.confirmation ?? LocalPt.done)
                  else if (widget.confirmation != null)
                    Text(widget.confirmation!),
                  if (garden.repetitions > 0)
                    Text(LocalPt.repetitions(garden.repetitions)),
                  if (widget.earned.isNotEmpty)
                    label(
                      '${LocalPt.newAwards} · ${widget.earned.map(LocalPt.award).join(" · ")}',
                    ),
                  control(LocalPt.dismiss, widget.dismiss),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Counts extends StatelessWidget {
  const _Counts(this.garden, this.before);
  final Garden garden;
  final Garden? before;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final (icon, count, name, animate) in [
        (
          Icons.water_drop_outlined,
          garden.seeds,
          LocalPt.seedsLabel,
          garden.seeds > (before?.seeds ?? garden.seeds),
        ),
        (
          Icons.local_florist_outlined,
          garden.practices,
          LocalPt.experiencesLabel,
          before != null,
        ),
        (
          Icons.spa_outlined,
          garden.chapters,
          LocalPt.chaptersLabel,
          garden.chapters > (before?.chapters ?? garden.chapters),
        ),
      ])
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: icon == Icons.water_drop_outlined ? rust : green,
                ),
                TweenAnimationBuilder<double>(
                  duration: animate
                      ? const Duration(milliseconds: 700)
                      : Duration.zero,
                  tween: Tween(begin: animate ? 0.0 : 1.0, end: 1.0),
                  builder: (_, v, _) => Transform.translate(
                    offset: Offset(0, 10 * (1 - v)),
                    child: Text(
                      '$count',
                      style: serif(34).copyWith(
                        height: 38 / 34,
                        color: Color.lerp(gardenSun, green, v),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Text(
              name,
              style: const TextStyle(fontSize: 15, height: 20 / 15, color: ink),
            ),
          ],
        ),
    ],
  );
}

class _Week extends StatelessWidget {
  const _Week(this.summary, this.now, this.still);
  final ProgressSummary summary;
  final DateTime now;
  final bool still;
  @override
  Widget build(BuildContext context) {
    final goal = summary.plan.goal(now);
    final days = summary.days(now);
    final start = monday(now);
    final dates = summary.weeks[start] ?? {};
    final done = goal > 0 && days >= goal;
    return TweenAnimationBuilder<double>(
      duration: still ? Duration.zero : const Duration(milliseconds: 2100),
      tween: Tween(begin: still ? 2.1 : 0.0, end: 2.1),
      builder: (_, t, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              const Text(
                LocalPt.thisWeek,
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                children: [
                  Text(
                    LocalPt.weekCount(days, goal),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: green,
                    ),
                  ),
                  if (done)
                    const Icon(
                      Icons.check,
                      size: 20,
                      color: green,
                      semanticLabel: LocalPt.achieved,
                    ),
                ],
              ),
            ],
          ),
          if (goal > 0) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: ColoredBox(
                color: gardenTrack,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor:
                        min(1.0, days / goal) *
                        Curves.easeOut.transform(((t - .4) / 1.2).clamp(0, 1)),
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: green,
                        gradient: still || t >= 2.1
                            ? null
                            : LinearGradient(
                                colors: [green, leafLight, green],
                                stops: [
                                  for (final d in [-.18, 0, .18])
                                    (t - 1 + d).clamp(0.0, 1.0),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              for (int i = 0; i < 7; i++)
                Expanded(
                  child: day(
                    i,
                    dates.contains(start.add(Duration(days: i))),
                    t,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget day(int index, bool active, double t) => Semantics(
    label: LocalPt.practiceDay(index, active),
    excludeSemantics: true,
    child: Column(
      children: [
        SizedBox(
          height: 36,
          child: Center(
            child: active
                ? Transform.scale(
                    scale: Curves.easeOutBack.transform(
                      ((t - .5 - index * .15) / .6).clamp(0, 1),
                    ),
                    child: const Icon(
                      Icons.spa_outlined,
                      size: 30,
                      color: green,
                    ),
                  )
                : Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: leafDark, width: 1.5),
                    ),
                  ),
          ),
        ),
        Text(
          LocalPt.weekNames[index][0],
          style: const TextStyle(fontSize: 13, color: ink),
        ),
      ],
    ),
  );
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

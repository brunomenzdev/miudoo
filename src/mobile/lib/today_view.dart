import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'activity_motion.dart' show brief, settle;
import 'catalog.dart';
import 'field.dart';
import 'garden_view.dart';
import 'local_pt.dart';
import 'practice.dart';
import 'routine_art.dart';

void feedbackForTap(BuildContext context, VoidCallback action) {
  if (!MediaQuery.disableAnimationsOf(context)) HapticFeedback.selectionClick();
  action();
}

class NotebookNavigation extends StatelessWidget {
  const NotebookNavigation({
    super.key,
    required this.current,
    required this.select,
    this.journeyIcon,
  });
  final GlobalKey? journeyIcon;
  final int current;
  final ValueChanged<int> select;
  static const destinations = [
    (Icons.wb_sunny_outlined, LocalPt.today),
    (Icons.explore_outlined, LocalPt.explore),
    (Icons.route_outlined, LocalPt.journey),
    (Icons.person_outline, LocalPt.profile),
  ];
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final large = MediaQuery.textScalerOf(context).scale(13) * 5.3 > width / 4;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: paper,
        border: Border(top: BorderSide(color: rule)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: LayoutBuilder(
            builder: (_, box) => Wrap(
              children: [
                for (final (i, d) in destinations.indexed)
                  SizedBox(
                    width: box.maxWidth / (large ? 2 : 4),
                    child: Semantics(
                      selected: i == current,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          foregroundColor: green,
                          minimumSize: const Size(48, 52),
                        ),
                        onPressed: () =>
                            feedbackForTap(context, () => select(i)),
                        child: Flex(
                          direction: large ? Axis.horizontal : Axis.vertical,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedContainer(
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : const Duration(milliseconds: 180),
                              padding: EdgeInsets.symmetric(
                                horizontal: large ? 6 : 14,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: current == i
                                    ? const Color(0xffdce7c9)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Icon(
                                d.$1,
                                key: i == 2 ? journeyIcon : null,
                                size: 22,
                              ),
                            ),
                            Flexible(
                              child: Text(
                                d.$2,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: i == current
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TodayHeader extends StatelessWidget {
  const TodayHeader({
    super.key,
    required this.name,
    required this.now,
    required this.done,
    required this.profile,
  });
  final String name;
  final DateTime now;
  final bool done;
  final VoidCallback profile;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          const Icon(Icons.auto_stories_outlined, color: green, size: 26),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              LocalPt.brand,
              style: serif(24).copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          IconButton(
            tooltip: LocalPt.settings,
            icon: const Icon(Icons.person_outline, color: green),
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xffe6ead6),
            ),
            onPressed: profile,
          ),
        ],
      ),
      const SizedBox(height: 6),
      heading(LocalPt.greeting(name, done, now.hour), 23),
      const SizedBox(height: 14),
    ],
  );
}

class SoftEntry extends StatelessWidget {
  const SoftEntry({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      builder: (_, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 10 * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

class ActivityCard extends StatefulWidget {
  const ActivityCard({
    super.key,
    required this.entry,
    required this.start,
    required this.swap,
    required this.options,
  });
  final Entry entry;
  final VoidCallback start, swap, options;
  @override
  State<ActivityCard> createState() => _ActivityCardState();
}

class _ActivityCardState extends State<ActivityCard>
    with SingleTickerProviderStateMixin {
  late final turn = AnimationController(vsync: this, duration: settle)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) setState(() => previous = null);
    });
  Entry? previous;
  bool requested = false;
  bool still = false;

  @override
  void dispose() {
    turn.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    still = MediaQuery.disableAnimationsOf(context);
    if (still) {
      turn.stop();
      previous = null;
    }
  }

  @override
  void didUpdateWidget(ActivityCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget.entry;
    if (old.id == widget.entry.id && old.version == widget.entry.version) {
      return;
    }
    // Only a user-requested replacement may leave a visual trace of the old page.
    turn.stop();
    previous = requested && !still && old.id != widget.entry.id ? old : null;
    requested = false;
    if (previous != null) turn.forward(from: 0);
  }

  void swap() {
    if (requested || turn.isAnimating) return;
    setState(() => requested = true);
    feedbackForTap(context, widget.swap);
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final old = previous;
    final duration = still ? Duration.zero : brief;
    return SoftEntry(
      child: Material(
        color: const Color(0xfffffdf5),
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PageTurn(
              entry: entry,
              previous: old,
              turn: turn,
              still: still,
              options: widget.options,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  MomentButton(LocalPt.read, widget.start),
                  TextButton.icon(
                    onPressed: swap,
                    style: TextButton.styleFrom(
                      enableFeedback: false,
                      foregroundColor: green,
                      minimumSize: const Size(48, 50),
                      animationDuration: duration,
                    ),
                    icon: AnimatedBuilder(
                      animation: turn,
                      builder: (_, child) => Transform.rotate(
                        angle: still
                            ? 0
                            : requested
                            ? 0.2
                            : turn.isAnimating
                            ? 1.1 * turn.value * (1 - turn.value)
                            : 0,
                        child: child,
                      ),
                      child: const Icon(Icons.shuffle_rounded, size: 20),
                    ),
                    label: const Text(
                      LocalPt.swap,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Keep the menu and actions mounted. Only the print travels across the page.
class _PageTurn extends StatelessWidget {
  const _PageTurn({
    required this.entry,
    required this.previous,
    required this.turn,
    required this.still,
    required this.options,
  });
  final Entry entry;
  final Entry? previous;
  final Animation<double> turn;
  final bool still;
  final VoidCallback options;

  Widget printFor(Entry item) => RoutineArt(
    RoutineScene.forRoutine(item.routine),
    key: ValueKey((item.id, item.version)),
    alternate: item.id.isOdd,
  );

  @override
  Widget build(BuildContext context) {
    final old = previous;
    final outgoing = old == null
        ? null
        : MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: printFor(old),
          );
    final oldText = old == null ? null : ExcludeSemantics(child: _Details(old));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRect(
          child: AnimatedBuilder(
            animation: turn,
            child: printFor(entry),
            builder: (_, child) {
              final x = old == null
                  ? 1.0
                  : Curves.easeInOutCubic.transform(turn.value);
              return Stack(
                children: [
                  FractionalTranslation(
                    translation: Offset(1 - x, 0),
                    child: child,
                  ),
                  if (outgoing != null)
                    Positioned.fill(
                      child: FractionalTranslation(
                        translation: Offset(-x, 0),
                        child: Opacity(opacity: 1 - .28 * x, child: outgoing),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      LocalPt.featured,
                      style: TextStyle(
                        color: rust,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: LocalPt.actions,
                    onPressed: options,
                    icon: const Icon(Icons.more_horiz, color: green),
                  ),
                ],
              ),
              if (still)
                _Details(entry)
              else
                AnimatedSize(
                  duration: settle,
                  curve: Curves.easeInOutCubic,
                  alignment: Alignment.topCenter,
                  child: AnimatedBuilder(
                    animation: turn,
                    child: _Details(entry),
                    builder: (_, child) {
                      final x = old == null ? 1.0 : turn.value;
                      return Stack(
                        // AnimatedSize clips both descriptions at the interpolated height.
                        clipBehavior: Clip.none,
                        children: [
                          Opacity(
                            alwaysIncludeSemantics: true,
                            opacity: const Interval(
                              .33,
                              .92,
                              curve: Curves.easeOut,
                            ).transform(x),
                            child: Transform.translate(
                              offset: Offset(9 * (1 - x), 0),
                              child: child,
                            ),
                          ),
                          if (oldText != null && x < .33)
                            PositionedDirectional(
                              top: 0,
                              start: 0,
                              end: 0,
                              child: IgnorePointer(
                                child: Opacity(
                                  opacity: 1 - Curves.easeIn.transform(x / .33),
                                  child: oldText,
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Details extends StatelessWidget {
  const _Details(this.entry);
  final Entry entry;
  @override
  Widget build(BuildContext context) {
    final scene = RoutineScene.forRoutine(entry.routine);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(liveRegion: true, child: heading(entry.name, 31)),
        // Today opens the base entry. Variations are selected inside the guide.
        if (entry.available && entry.discipline == 'english') ...[
          const SizedBox(height: 3),
          Text(
            LocalPt.preview(entry.en),
            locale: const Locale('en'),
            style: serif(20).copyWith(fontStyle: FontStyle.italic, color: rust),
          ),
        ],
        const SizedBox(height: 6),
        Text(
          LocalPt.description(entry),
          style: const TextStyle(fontSize: 16, height: 1.32, color: ink),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            _Fact(Icons.schedule, LocalPt.durationShort(entry.minutes)),
            _Fact(scene.icon, entry.routine),
            _Fact(Icons.shopping_bag_outlined, entry.materials),
          ],
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.text);
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 17, color: green),
      const SizedBox(width: 4),
      Flexible(
        child: Text(
          text,
          style: const TextStyle(color: ink, fontSize: 13, height: 1.35),
        ),
      ),
    ],
  );
}

class ProgressPreview extends StatelessWidget {
  const ProgressPreview({
    super.key,
    required this.events,
    required this.today,
    required this.open,
  });
  final List<Practice> events;
  final DateTime today;
  final VoidCallback open;
  @override
  Widget build(BuildContext context) {
    final days = events.map((e) => e.day).toSet();
    final recent = [
      for (int i = 6; i >= 0; i--) today.subtract(Duration(days: i)),
    ];
    final count = events.length;
    final garden = Garden(events, 'local');
    final compact =
        MediaQuery.textScalerOf(context).scale(19) > 28 &&
        MediaQuery.sizeOf(context).width < 390;
    final dates = Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 4,
      runSpacing: 8,
      children: [
        for (final day in recent)
          Semantics(
            container: true,
            label: LocalPt.dayLabel(day, days.contains(day)),
            excludeSemantics: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  LocalPt.week[day.weekday - 1],
                  style: const TextStyle(fontSize: 13, color: ink),
                ),
                if (days.contains(day))
                  const Icon(Icons.eco, color: green, size: 21)
                else
                  Text(
                    '${day.day}',
                    style: const TextStyle(fontSize: 14, color: ink),
                  ),
              ],
            ),
          ),
      ],
    );
    return TextButton(
      onPressed: open,
      style: TextButton.styleFrom(
        foregroundColor: green,
        minimumSize: const Size(48, 56),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (!compact || count > 0) ...[
                SizedBox.square(
                  dimension: 48,
                  child: count == 0
                      ? const DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xffe6ead6),
                          ),
                          child: Icon(Icons.yard_outlined, size: 25),
                        )
                      : FittedBox(
                          child: CustomPaint(
                            size: const Size(120, 136),
                            painter: GardenPlant(
                              garden.growth(events.last.journey),
                              garden.flowered(events.last.journey),
                              1,
                            ),
                          ),
                        ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      count == 0
                          ? LocalPt.discoveries
                          : days.contains(today)
                          ? LocalPt.savedToday
                          : LocalPt.recent,
                      style: serif(19),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      count == 0 ? LocalPt.firstSeed : LocalPt.openGarden,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        height: 1.35,
                        color: green,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right),
            ],
          ),
          if (count > 0) ...[const SizedBox(height: 10), dates],
        ],
      ),
    );
  }
}

class MomentButton extends StatefulWidget {
  const MomentButton(this.title, this.start, {super.key});
  final String title;
  final VoidCallback start;
  @override
  State<MomentButton> createState() => _MomentButtonState();
}

class _MomentButtonState extends State<MomentButton> {
  final press = WidgetStatesController();
  @override
  void dispose() {
    press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final duration = still ? Duration.zero : brief;
    return ListenableBuilder(
      listenable: press,
      builder: (context, _) {
        final down = !still && press.value.contains(WidgetState.pressed);
        return AnimatedScale(
          scale: down ? 0.985 : 1,
          duration: duration,
          child: TextButton(
            statesController: press,
            onPressed: () => feedbackForTap(context, widget.start),
            style:
                TextButton.styleFrom(
                  enableFeedback: false,
                  animationDuration: duration,
                  minimumSize: const Size(48, 54),
                  foregroundColor: paper,
                  backgroundColor: green,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  textStyle: const TextStyle(
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                    height: 1.3,
                  ),
                ).copyWith(
                  side: WidgetStateProperty.resolveWith(
                    (s) => s.contains(WidgetState.focused)
                        ? const BorderSide(color: paper, width: 2)
                        : BorderSide.none,
                  ),
                ),
            child: Row(
              children: [
                Expanded(child: Text(widget.title)),
                const SizedBox(width: 8),
                AnimatedSlide(
                  offset: Offset(down ? 0.15 : 0, 0),
                  duration: duration,
                  child: const Icon(Icons.arrow_forward_rounded, size: 22),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

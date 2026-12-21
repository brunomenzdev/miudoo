import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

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
      const SizedBox(height: 12),
      heading(LocalPt.greeting(name, done, now.hour), 31),
      const SizedBox(height: 18),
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

class ActivityCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final scene = RoutineScene.forRoutine(entry.routine);
    return SoftEntry(
      key: ValueKey((entry.id, entry.version)),
      child: Material(
        color: const Color(0xfffffdf5),
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RoutineArt(scene, alternate: entry.id.isOdd),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 5, 18, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: label(LocalPt.featured)),
                      IconButton(
                        tooltip: LocalPt.actions,
                        onPressed: options,
                        icon: const Icon(Icons.more_horiz, color: green),
                      ),
                    ],
                  ),
                  Semantics(liveRegion: true, child: heading(entry.name, 30)),
                  const SizedBox(height: 6),
                  Text(
                    LocalPt.description(entry),
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.32,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      _Fact(
                        Icons.schedule,
                        LocalPt.durationShort(entry.minutes),
                      ),
                      _Fact(scene.icon, entry.routine),
                      _Fact(Icons.shopping_bag_outlined, entry.materials),
                    ],
                  ),
                  gap,
                  control(
                    LocalPt.read,
                    () => feedbackForTap(context, start),
                    primary: true,
                  ),
                  TextButton.icon(
                    onPressed: () => feedbackForTap(context, swap),
                    style: TextButton.styleFrom(
                      foregroundColor: green,
                      minimumSize: const Size(48, 50),
                    ),
                    icon: const Icon(Icons.shuffle, size: 20),
                    label: const Text(
                      LocalPt.swap,
                      style: TextStyle(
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
    final large =
        MediaQuery.textScalerOf(context).scale(14) > 17 ||
        MediaQuery.sizeOf(context).width < 360;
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextButton(
          onPressed: open,
          style: TextButton.styleFrom(
            foregroundColor: green,
            padding: EdgeInsets.zero,
          ),
          child: Row(
            children: [
              SizedBox(
                width: 50,
                height: 62,
                child: count == 0
                    ? const Icon(Icons.yard_outlined, size: 32)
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
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      count == 0
                          ? LocalPt.firstSeed
                          : days.contains(today)
                          ? LocalPt.savedToday
                          : LocalPt.recent,
                      style: serif(count == 0 ? 21 : 18),
                    ),
                    if (!large && count > 0) ...[
                      const SizedBox(height: 4),
                      dates,
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
        if (large && count > 0) dates,
      ],
    );
  }
}

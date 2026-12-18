import 'package:material_ui/material_ui.dart';

import 'catalog.dart';
import 'field.dart';
import 'local_pt.dart';
import 'practice.dart';

class JourneyView extends StatelessWidget {
  const JourneyView({
    super.key,
    required this.rows,
    required this.events,
    required this.open,
    this.title,
  });
  final List<Entry> rows;
  final List<Practice> events;
  final ValueChanged<Entry> open;
  final String Function(Entry)? title;
  @override
  Widget build(BuildContext context) {
    final garden = Garden(events, 'local');
    final journeys = {
      ...rows.map((e) => e.journey),
      ...events.map((e) => e.journey),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading(LocalPt.journey),
        space,
        if (journeys.isEmpty) const Text(LocalPt.gap),
        for (final name in journeys) ...[
          heading(name, 28),
          gap,
          label(
            LocalPt.advance(
              [0, 1].where((i) => garden.completed(name, i)).length,
            ),
          ),
          if (garden.flowered(name)) const Text(LocalPt.finished),
          for (final index in [0, 1]) ...[
            gap,
            line(true),
            gap,
            heading(LocalPt.chapter(index, garden.completed(name, index)), 22),
            if (!rows.any((e) => e.journey == name && e.chapter == index))
              const Text(LocalPt.chapterGap),
            for (final entry in rows.where(
              (e) => e.journey == name && e.chapter == index,
            )) ...[
              control(title?.call(entry) ?? entry.name, () => open(entry)),
              Text(LocalPt.facts(entry)),
              Text(
                LocalPt.times(
                  events.where((event) => event.activity == entry.id).length,
                ),
              ),
            ],
          ],
          space,
        ],
      ],
    );
  }
}

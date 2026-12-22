import 'catalog.dart';
import 'practice.dart';

class JourneyChapter {
  JourneyChapter(this.index, this.completed, Iterable<Entry> items)
    : rows = List.unmodifiable(items);
  final int index;
  final bool completed;
  final List<Entry> rows;

  String? get routine {
    final names = rows.map((item) => item.routine).toSet();
    return names.length == 1 ? names.single : null;
  }
}

class JourneySection {
  JourneySection._(
    this.name,
    this.band,
    this.complete,
    List<JourneyChapter> chapters,
  ) : chapters = List.unmodifiable(chapters);
  final String name;
  // A historical confirmation has no age band of its own.
  final String? band;
  final bool complete;
  final List<JourneyChapter> chapters;
  int get completed => chapters.where((chapter) => chapter.completed).length;
  JourneyChapter? get next =>
      chapters.where((c) => !c.completed && c.rows.isNotEmpty).firstOrNull;
}

/// Receives only the caller's authorized catalog and selected child's history.
class JourneyPresentation {
  JourneyPresentation._(List<JourneySection> sections, Map<int, int> counts)
    : sections = List.unmodifiable(sections),
      counts = Map.unmodifiable(counts);

  final List<JourneySection> sections;
  final Map<int, int> counts;

  factory JourneyPresentation(
    Iterable<Entry> authorized,
    List<Practice> history,
    String phase,
  ) {
    // Garden validates conflicting intents before the per-activity tally.
    final garden = Garden(history, 'local');
    final seen = <String>{};
    final recorded = <String>{};
    final counts = <int, int>{};
    for (final event in history) {
      if (event.child != 'local' || !seen.add(event.intent)) continue;
      recorded.add(event.journey);
      counts.update(event.activity, (n) => n + 1, ifAbsent: () => 1);
    }
    final current = <String>{};
    final bands = <String, String>{};
    final groups = <(String, int), List<Entry>>{};
    for (final item in authorized) {
      if (!item.available) continue;
      if (item.phaseKey == phase) {
        current.add(item.journey);
      } else if (!recorded.contains(item.journey)) {
        continue;
      }
      bands[item.journey] = item.phaseKey;
      (groups[(item.journey, item.chapter)] ??= []).add(item);
    }
    return JourneyPresentation._([
      for (final name in {...current, ...bands.keys, ...recorded})
        JourneySection._(name, bands[name], garden.flowered(name), [
          for (final i in Garden.chapterIndices)
            JourneyChapter(
              i,
              garden.completed(name, i),
              groups[(name, i)] ?? const [],
            ),
        ]),
    ], counts);
  }
}

import 'practice.dart';
import 'weekly.dart';

enum HistorySpan { all, week, month }

enum ExperienceKind { all, first, repeat }

int byExperience(Practice a, Practice b) {
  final day = a.day.compareTo(b.day);
  if (day != 0) return day;
  final recorded = a.recorded.compareTo(b.recorded);
  return recorded == 0 ? a.intent.compareTo(b.intent) : recorded;
}

class HistoryWindow {
  HistoryWindow(
    List<Practice> history,
    WeeklyPlan plan,
    DateTime now,
    HistorySpan span,
  ) {
    final ordered = [...history]..sort(byExperience);
    final today = civilDay(now);
    final start = switch (span) {
      HistorySpan.all => null,
      HistorySpan.week => monday(today),
      HistorySpan.month => DateTime.utc(today.year, today.month),
    };
    final before = <Practice>[];
    final through = <Practice>[];
    final identities = <int>{};
    for (final e in ordered) {
      if (identities.add(e.activity)) first.add(e.intent);
      if (span != HistorySpan.all && e.day.isAfter(today)) continue;
      through.add(e);
      if (start != null && e.day.isBefore(start)) {
        before.add(e);
      } else {
        rows.add(e);
      }
    }
    final prior = ProgressSummary(before, plan);
    final end = ProgressSummary(through, plan);
    seeds = end.garden.seeds - prior.garden.seeds;
    chapters = end.garden.chapters - prior.garden.chapters;
    journeys = end.garden.journeys - prior.garden.journeys;
    awards = end.awards.difference(prior.awards);
  }
  final rows = <Practice>[];
  final first = <String>{};
  late final int seeds, chapters, journeys;
  late final Set<Milestone> awards;
  int get repeats => rows.where((p) => !first.contains(p.intent)).length;
  int get days => rows.map((p) => p.day).toSet().length;
  int get weeks => rows.map((p) => monday(p.day)).toSet().length;
  int get distinct => rows.map((p) => p.activity).toSet().length;
  Iterable<Practice> filter(ExperienceKind kind, String? journey) =>
      rows.reversed.where(
        (e) =>
            (journey == null || e.journey == journey) &&
            (kind == ExperienceKind.all ||
                first.contains(e.intent) == (kind == ExperienceKind.first)),
      );
}

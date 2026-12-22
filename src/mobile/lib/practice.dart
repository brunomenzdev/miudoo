import 'dart:convert';

import 'catalog.dart';

/// Civil dates are represented at UTC midnight, never converted across zones.
DateTime civilDay(DateTime local) =>
    DateTime.utc(local.year, local.month, local.day);

class Practice {
  Practice._(
    this.intent,
    this.child,
    this.author,
    this.activity,
    this.version,
    this.journey,
    this.chapter,
    this.group,
    this.day,
    this.recorded,
    this.title,
    this.variation,
  );

  final String intent, child, author, journey, group;
  final String? title;
  final bool variation;
  final int activity, version, chapter;
  final DateTime day, recorded;

  factory Practice.confirm({
    required String intent,
    required String child,
    required String author,
    required Entry entry,
    required DateTime day,
    required DateTime now,
    bool variation = false,
  }) {
    if (!entry.available ||
        civilDay(day).isAfter(civilDay(now)) ||
        [intent, child, author].any((s) => s.trim().isEmpty)) {
      throw ArgumentError('Invalid confirmation');
    }
    return Practice._(
      intent,
      child,
      author,
      entry.id,
      entry.version,
      entry.journey,
      entry.chapter,
      entry.group,
      civilDay(day),
      now.toUtc(),
      entry.name,
      variation,
    );
  }

  Map<String, Object> toJson() => {
    'intent': intent,
    'child': child,
    'author': author,
    'activity': activity,
    'version': version,
    'journey': journey,
    'chapter': chapter,
    'group': group,
    'day': day.toIso8601String().split('T').first,
    'recorded': recorded.toIso8601String(),
    'title': ?title,
    if (variation) 'variation': 'cue',
  };

  Practice onDay(DateTime value, DateTime now) {
    if (civilDay(value).isAfter(civilDay(now))) {
      throw ArgumentError('Future practice');
    }
    return Practice._(
      intent,
      child,
      author,
      activity,
      version,
      journey,
      chapter,
      group,
      civilDay(value),
      recorded,
      title,
      variation,
    );
  }

  factory Practice.decode(Map<String, dynamic> data) {
    final result = Practice._(
      data['intent'],
      data['child'],
      data['author'],
      data['activity'],
      data['version'],
      data['journey'],
      data['chapter'],
      data['group'],
      DateTime.parse("${data['day']}T00:00:00Z"),
      DateTime.parse(data['recorded']),
      data['title'],
      data['variation'] == 'cue',
    );
    if (!result.recorded.isUtc ||
        result.version < 1 ||
        result.chapter < 0 ||
        result.activity < 0 ||
        [
          result.intent,
          result.child,
          result.author,
          result.journey,
          result.group,
        ].any((s) => s.trim().isEmpty) ||
        jsonEncode(result) != jsonEncode(data)) {
      throw const FormatException('Invalid practice');
    }
    return result;
  }
}

/// The internal edition has one essential group per chapter and two chapters
/// per journey. Historical credit depends only on the confirmed bindings.
class Garden {
  static const chapterIndices = [0, 1];
  Garden(Iterable<Practice> history, String child) {
    final seen = <String, String>{};
    for (final event in history.where((e) => e.child == child)) {
      final encoded = jsonEncode(event);
      if (seen.containsKey(event.intent)) {
        if (seen[event.intent] != encoded) {
          throw StateError('Conflicting intent');
        }
        continue;
      }
      seen[event.intent] = encoded;
      _activities.add(event.activity);
      _credits.add((event.activity, event.day));
      _days.add(event.day);
      _chapters.add((event.journey, event.chapter));
      _plants.update(event.journey, (v) => v + 1, ifAbsent: () => 1);
    }
  }
  final _activities = <int>{};
  final _credits = <(int, DateTime)>{};
  final _days = <DateTime>{};
  final _chapters = <(String, int)>{};
  final _plants = <String, int>{};

  int get practices => _plants.values.fold(0, (a, b) => a + b);
  int get distinct => _activities.length;
  int get repetitions => practices - distinct;
  int get days => _days.length;
  int get chapters => _chapters.length;
  int get journeys => _plants.keys.where(flowered).length;
  int get seeds => 3 * _credits.length + 5 * chapters + 10 * journeys;
  int growth(String journey) => _plants[journey] ?? 0;
  bool completed(String journey, int chapter) =>
      _chapters.contains((journey, chapter));
  bool flowered(String journey) =>
      chapterIndices.every((index) => completed(journey, index));
}

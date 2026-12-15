import 'dart:convert';

enum Phase {
  breeze,
  story;

  Phase get other => this == breeze ? story : breeze;
  List<int> get chapters => [index * 2, index * 2 + 1];
}

class Entry {
  final int id;
  const Entry(this.id);
  int get chapter => id ~/ 2;
  Phase get phase => Phase.values[id ~/ 4];
  int get minutes => const [5, 4, 1, 3][id % 4];
  int get alternative => id % 4 < 2 ? id - id % 4 + 2 : id ^ 1;
}

const catalog = [
  Entry(0),
  Entry(1),
  Entry(2),
  Entry(3),
  Entry(4),
  Entry(5),
  Entry(6),
  Entry(7),
];

class Journal {
  final Phase phase;
  final bool seeded;
  final int minutes;
  final Set<int> routines;
  final int? selection, previous;
  final List<(int, int)> events;
  final int revision;
  Journal._(
    this.phase,
    this.seeded,
    this.minutes,
    this.routines,
    this.selection,
    this.previous,
    this.events,
    this.revision,
  );
  factory Journal.start(Phase phase, bool seeded) =>
      Journal._(phase, seeded, 5, phase.chapters.toSet(), null, null, [], 1);
  int? get rated => seeded ? phase.index * 4 + 2 : null;
  int count(int id) =>
      events.where((e) => e.$1 == id).length + (rated == id ? 1 : 0);
  bool completed(int chapter) =>
      count(chapter * 2) + count(chapter * 2 + 1) > 0;
  bool fits(Entry item) =>
      phase == item.phase &&
      minutes >= item.minutes &&
      routines.contains(item.chapter);
  Entry? suggest(List<Entry> items) {
    final options = items.where(fits);
    return options.where((a) => !completed(a.chapter)).firstOrNull ??
        options.where((a) => a.id == rated).firstOrNull ??
        options.firstOrNull;
  }

  Journal adjust(int time, Set<int> moments) => Journal._(
    phase,
    seeded,
    time,
    Set.unmodifiable(moments),
    selection,
    previous,
    events,
    revision + 1,
  );
  Journal choose(int? id) => Journal._(
    phase,
    seeded,
    minutes,
    routines,
    id,
    id == null
        ? null
        : id == selection
        ? previous
        : selection,
    events,
    revision + 1,
  );
  Journal record(int id, int day) {
    if (catalog[id].phase != phase || day < 0 || day > 1) {
      throw ArgumentError();
    }
    return Journal._(phase, seeded, minutes, routines, null, null, [
      ...events,
      (id, day),
    ], revision + 1);
  }

  String encode() => jsonEncode({
    'v': 1,
    'rev': revision,
    'phase': phase.index,
    'seed': seeded,
    'time': minutes,
    'moments': routines.toList(),
    'open': selection,
    'previous': previous,
    'events': [
      for (final e in events) [e.$1, e.$2],
    ],
  });
  factory Journal.decode(String raw) {
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final phase = Phase.values[data['phase'] as int];
    final moments = (data['moments'] as List).cast<int>().toSet();
    final events = [
      for (final e in data['events'] as List) (e[0] as int, e[1] as int),
    ];
    final result = Journal._(
      phase,
      data['seed'],
      data['time'],
      moments,
      data['open'],
      data['previous'],
      events,
      data['rev'],
    );
    if (result.encode() != raw ||
        result.revision <= events.length ||
        ![1, 5].contains(result.minutes) ||
        moments.any((i) => i < 0 || i > 3) ||
        [
          result.selection,
          result.previous,
        ].nonNulls.any((i) => catalog[i].phase != phase) ||
        (result.selection == null && result.previous != null) ||
        events.any(
          (e) => catalog[e.$1].phase != phase || e.$2 < 0 || e.$2 > 1,
        )) {
      throw const FormatException();
    }
    return result;
  }
}

abstract interface class Storage {
  Future<String?> read();
  Future<void> replace(String? expected, String value);
}

enum Outcome { saved, retry, conflict }

class Ledger {
  Ledger(this.storage);
  final Storage storage;
  Journal? current;
  Journal? pending;
  bool busy = false;
  Future<void> load() async {
    final raw = await storage.read();
    current = raw == null ? null : Journal.decode(raw);
    pending = null;
  }

  Future<Outcome> save(Journal next) async {
    if (busy ||
        pending != null && pending != next ||
        next.revision != (current?.revision ?? 0) + 1) {
      throw StateError('Invalid transaction');
    }
    busy = true;
    final expected = current?.encode();
    final value = next.encode();
    try {
      // Resolve ambiguous completion before replaying the identical intent.
      if (pending == null || await storage.read() == expected) {
        pending = next;
        try {
          await storage.replace(expected, value);
        } catch (_) {
          /* Read back below. */
        }
      }
      final actual = await storage.read();
      if (actual == value) {
        current = next;
        pending = null;
        return Outcome.saved;
      }
      return actual == expected ? Outcome.retry : Outcome.conflict;
    } catch (_) {
      return Outcome.retry;
    } finally {
      busy = false;
    }
  }
}

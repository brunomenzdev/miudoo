import 'dart:convert';

import 'catalog.dart';
import 'platform.dart';

typedef Practice = ({int id, String activity, DateTime day});
Activity activity(String id) => catalog.singleWhere((a) => a.id == id);
DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

class Journey {
  Journey({
    required this.phase,
    this.minutes = 5,
    required Set<String> routines,
    this.choice,
    this.origin,
    List<Practice> practices = const [],
  }) : practices = List.unmodifiable(practices),
       routines = Set.unmodifiable(routines) {
    if (!['Brisa', 'Trama'].contains(phase) ||
        minutes < 1 ||
        minutes > 5 ||
        routines.any((r) => !catalog.any((a) => a.routine == r)) ||
        (origin != null && activity(origin!).phase != phase)) {
      throw const FormatException();
    }
    if (choice != null) activity(choice!);
    for (final (i, p) in practices.indexed) {
      if (p.id != i + 1 || p.day != dateOnly(p.day))
        throw const FormatException();
      activity(p.activity);
    }
  }
  factory Journey.start(String phase, {DateTime? historyDay}) => Journey(
    phase: phase,
    routines: catalog
        .where((a) => a.phase == phase)
        .map((a) => a.routine)
        .toSet(),
    practices: [
      if (historyDay != null)
        (
          id: 1,
          activity: phase == 'Brisa' ? 'B3' : 'T3',
          day: dateOnly(historyDay),
        ),
    ],
  );
  final String phase;
  final int minutes;
  final Set<String> routines;
  final String? choice, origin;
  final List<Practice> practices;

  Journey plan({
    required int minutes,
    required Set<String> routines,
    String? choice,
    String? origin,
  }) => Journey(
    phase: phase,
    minutes: minutes,
    routines: routines,
    choice: choice,
    origin: origin,
    practices: practices,
  );

  int count(String id) => practices.where((p) => p.activity == id).length;
  Iterable<Activity> get experienced =>
      practices.map((p) => activity(p.activity)).where((a) => a.phase == phase);
  int get repeats => experienced.length - experienced.toSet().length;
  Set<String> get chapters => experienced.map((a) => a.routine).toSet();
  Activity? suggest(Iterable<Activity> options) {
    final eligible = options.where(
      (a) =>
          a.phase == phase &&
          a.complete &&
          a.minutes <= minutes &&
          routines.contains(a.routine),
    );
    final done = chapters;
    return eligible.where((a) => !done.contains(a.routine)).firstOrNull ??
        eligible.firstOrNull;
  }

  Journey confirm(Practice intent) {
    if (intent.id > 0 &&
        intent.id <= practices.length &&
        practices[intent.id - 1] == intent)
      return this;
    if (intent.id != practices.length + 1 ||
        !activity(intent.activity).complete)
      throw StateError('Invalid confirmation');
    return Journey(
      phase: phase,
      minutes: minutes,
      routines: routines,
      practices: [...practices, intent],
    );
  }

  String encode() => jsonEncode({
    'version': 1,
    'phase': phase,
    'minutes': minutes,
    'routines': routines.toList(),
    'choice': choice,
    'origin': origin,
    'practices': [
      for (final p in practices) [p.id, p.activity, p.day.toIso8601String()],
    ],
  });
  factory Journey.decode(String raw) {
    final json = jsonDecode(raw) as Map<String, dynamic>;
    if (json['version'] != 1) throw const FormatException();
    return Journey(
      phase: json['phase'],
      minutes: json['minutes'],
      routines: (json['routines'] as List).cast<String>().toSet(),
      choice: json['choice'],
      origin: json['origin'],
      practices: [
        for (final p in json['practices'] as List)
          (id: p[0] as int, activity: p[1] as String, day: _day(p[2])),
      ],
    );
  }
}

DateTime _day(String date) {
  final parsed = DateTime.parse(date);
  if (parsed.toIso8601String() != date || parsed.isUtc)
    throw const FormatException();
  return parsed;
}

// One controller per application. An unresolved write owns the next retry.
class Journal {
  Journal(this.store);
  final DeviceStore store;
  Journey? _value, _pending;
  Journey? get value => _value;
  String? _raw;
  bool _ready = false, _busy = false;
  bool get busy => _busy;
  bool get uncertain => _pending != null;
  bool conflict = false;
  Future<void> load() async {
    if (_busy || uncertain) throw StateError('Write pending');
    _busy = true;
    _ready = false;
    try {
      final raw = await store.read();
      _value = raw == null ? null : Journey.decode(raw);
      _raw = raw;
      conflict = false;
      _ready = true;
    } finally {
      _busy = false;
    }
  }

  Future<void> save(Journey next) {
    if (!_ready || _busy || uncertain) throw StateError('Storage unavailable');
    final previous = _value;
    if (previous != null) {
      final events = previous.practices;
      if (previous.phase != next.phase ||
          next.practices.length < events.length ||
          next.practices.length > events.length + 1 ||
          events.indexed.any((entry) => next.practices[entry.$1] != entry.$2)) {
        throw StateError('Conflicting confirmation history');
      }
    }
    _pending = next;
    return retry();
  }

  Future<void> retry() async {
    if (_busy || !uncertain) throw StateError('No retry available');
    _busy = true;
    try {
      final expected = _pending!.encode();
      final current = await store.read();
      if (current != expected) {
        if (current != _raw) {
          // Another instance advanced. Never replay over its newer history.
          conflict = true;
          _pending = null;
          _ready = false;
          throw StateError('Unexpected snapshot');
        }
        try {
          await store.write(expected, expected: _raw);
        } catch (_) {
          // The platform can lose its acknowledgment after atomic replacement.
        }
        if (await store.read() != expected)
          throw StateError('Unverified snapshot');
      }
      _value = _pending;
      _raw = expected;
      _pending = null;
    } finally {
      _busy = false;
    }
  }
}

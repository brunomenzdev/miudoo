import 'dart:convert';

import 'journal.dart';
import 'practice.dart';
import 'weekly.dart';
import 'preferences.dart';

class LocalBook {
  LocalBook(this.storage);
  final Storage storage;
  String? _raw;
  String? _pending;
  bool _loaded = false;
  bool busy = false;
  bool get uncertain => _pending != null;
  String _name = '';
  String _phase = '';
  String get name => _name;
  String get phase => _phase;
  int _revision = 0;
  int? _open;
  int? get open => _open;
  List<Practice> _events = const [];
  List<Practice> get events => _events;
  WeeklyPlan _plan = WeeklyPlan.initial;
  WeeklyPlan get plan => _plan;
  ProgressSummary get summary => ProgressSummary(events, plan);
  bool _offered = false;
  bool get offered => _offered;

  static const phases = ageBands;
  Preferences _preferences = const Preferences();
  Preferences get preferences => _preferences;
  bool _draft = false;
  bool get ready => !_draft && name.isNotEmpty;
  String phaseAt(DateTime time) => preferences.phase(phase, time);

  String _encode(
    int revision,
    String name,
    String phase,
    List<Practice> events, {
    int? open,
    WeeklyPlan? weekly,
    bool? offered,
    Preferences? options,
    bool draft = false,
  }) => jsonEncode({
    'schema': 2,
    'revision': revision,
    'name': name,
    'phase': phase,
    'events': events,
    'open': ?open,
    if ((weekly ?? plan).changes.isNotEmpty) 'goals': (weekly ?? plan).toJson(),
    if (offered ?? _offered) 'offered': true,
    if ((options ?? preferences) != const Preferences())
      'preferences': (options ?? preferences).toJson(),
    if (draft) 'draft': true,
  });

  void _accept(String? raw) {
    final data = raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
    final int revision = data == null ? 0 : data['revision'];
    final String name = data == null ? '' : data['name'];
    final String phase = data == null ? '' : data['phase'];
    final int? open = data?['open'];
    final weekly = WeeklyPlan.decode(data?['goals'] ?? []);
    final bool offered = data?['offered'] ?? false;
    final bool draft = data?['draft'] ?? false;
    final options = data?['preferences'] == null
        ? const Preferences()
        : Preferences.decode(data!['preferences']);
    final events = data == null
        ? <Practice>[]
        : [for (final e in data['events']) Practice.decode(e)];
    if (data != null &&
        (revision < 1 ||
            !draft && name.trim().isEmpty ||
            draft &&
                (events.isNotEmpty ||
                    open != null ||
                    offered ||
                    weekly.changes.isNotEmpty) ||
            !(phases.contains(phase) ||
                phase == outside ||
                draft && phase.isEmpty) ||
            events.any((e) => e.child != 'local' || e.author != 'adult') ||
            events.map((e) => e.intent).toSet().length != events.length ||
            open != null && (open < 100 || open > 131) ||
            raw !=
                _encode(
                  revision,
                  name,
                  phase,
                  events,
                  open: open,
                  weekly: weekly,
                  offered: offered,
                  options: options,
                  draft: draft,
                ))) {
      throw const FormatException('Unsupported local book');
    }
    _name = name;
    _preferences = options;
    _draft = draft;
    _phase = phase;
    _open = open;
    _plan = weekly;
    _offered = offered;
    _events = List.unmodifiable(events);
    _revision = revision;
    _raw = raw;
    _loaded = true;
    _pending = null;
  }

  Future<void> load() async {
    if (busy || uncertain) throw StateError('Resolve write first');
    busy = true;
    _loaded = false;
    try {
      _accept(await storage.read());
    } finally {
      busy = false;
    }
  }

  Future<Outcome> profile(String name, String phase, {Preferences? options}) {
    if (name.trim().isEmpty || !phases.contains(phase) && phase != outside) {
      throw ArgumentError('Invalid profile');
    }
    return _write(
      _encode(_revision + 1, name.trim(), phase, events, options: options),
    );
  }

  Future<Outcome> saveDraft(String name, String phase, Preferences options) {
    if (ready ||
        phase.isNotEmpty && !phases.contains(phase) && phase != outside) {
      throw StateError('Invalid draft');
    }
    return _write(
      _encode(_revision + 1, name, phase, [], options: options, draft: true),
    );
  }

  Future<Outcome> clear() => _write(
    _encode(
      _revision + 1,
      '',
      '',
      [],
      options: const Preferences(),
      weekly: WeeklyPlan.initial,
      offered: false,
      draft: true,
    ),
  );

  Future<Outcome> bookmark(int? id) {
    if (!ready || id != null && (id < 100 || id > 131)) {
      throw ArgumentError('Invalid activity');
    }
    return _write(_encode(_revision + 1, name, phase, events, open: id));
  }

  Future<Outcome> confirm(Practice event) {
    if (!_loaded ||
        busy ||
        uncertain ||
        !ready ||
        event.child != 'local' ||
        event.author != 'adult') {
      throw StateError('Invalid confirmation');
    }
    for (final previous in events) {
      if (previous.intent == event.intent) {
        if (jsonEncode(previous) != jsonEncode(event)) {
          throw StateError('Intent reused');
        }
        return Future.value(Outcome.saved);
      }
    }
    return _write(
      _encode(_revision + 1, name, phase, [...events, event], offered: true),
    );
  }

  Future<Outcome> setGoal(DateTime now, int days) {
    if (!ready) throw StateError('No profile');
    final weekly = plan.update(now, days, summary.days(now));
    return _write(
      _encode(
        _revision + 1,
        name,
        phase,
        events,
        weekly: weekly,
        offered: true,
      ),
    );
  }

  List<Practice> preview(Practice event, DateTime? day, DateTime now) {
    if (!events.contains(event)) throw StateError('Stale history');
    return [
      for (final e in events)
        if (e != event) e else if (day != null) e.onDay(day, now),
    ];
  }

  Future<Outcome> correct(Practice event, DateTime? day, DateTime now) =>
      _write(_encode(_revision + 1, name, phase, preview(event, day, now)));

  Future<Outcome> _write(String value) {
    if (!_loaded || busy || uncertain) throw StateError('Cannot save');
    _pending = value;
    return retry();
  }

  Future<Outcome> retry() async {
    if (busy || !uncertain) throw StateError('No pending write');
    busy = true;
    final next = _pending!;
    try {
      var actual = await storage.read();
      if (actual == _raw) {
        try {
          await storage.replace(_raw, next);
        } catch (_) {
          // A lost response does not distinguish success from failure.
        }
        actual = await storage.read();
      }
      if (actual == next) {
        _accept(next);
        return Outcome.saved;
      }
      if (actual == _raw) return Outcome.retry;
      _pending = null;
      _loaded = false;
      return Outcome.conflict;
    } catch (_) {
      return Outcome.retry;
    } finally {
      busy = false;
    }
  }
}

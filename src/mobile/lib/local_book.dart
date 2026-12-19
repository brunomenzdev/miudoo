import 'dart:convert';

import 'journal.dart';
import 'practice.dart';
import 'weekly.dart';
import 'preferences.dart';
import 'assessment.dart';
import 'daily.dart';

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
  int? _variationVersion;
  int? get variationVersion => _variationVersion;
  List<Practice> _events = const [];
  List<Practice> get events => _events;
  WeeklyPlan _plan = WeeklyPlan.initial;
  WeeklyPlan get plan => _plan;
  ProgressSummary get summary => ProgressSummary(events, plan);
  bool _accountDismissed = false;
  bool get offerAccount => ready && events.isNotEmpty && !_accountDismissed;
  bool _offered = false;
  bool get offered => _offered;
  Map<String, Assessment> _ratings = const {};
  Map<String, Assessment> get ratings => _ratings;
  Daily? _visit;
  Daily? get visit => _visit;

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
    bool? accountDismissed,
    Preferences? options,
    bool draft = false,
    Map<String, Assessment>? ratings,
    Daily? visit,
    bool resetVisit = false,
    int? variationVersion,
  }) => jsonEncode({
    'schema': 2,
    'revision': revision,
    'name': name,
    'phase': phase,
    'events': events,
    'open': ?open,
    'variationVersion': ?variationVersion,
    if ((weekly ?? plan).changes.isNotEmpty) 'goals': (weekly ?? plan).toJson(),
    if (offered ?? _offered) 'offered': true,
    if (accountDismissed ?? _accountDismissed) 'accountDismissed': true,
    if ((options ?? preferences) != const Preferences())
      'preferences': (options ?? preferences).toJson(),
    if (draft) 'draft': true,
    if ((ratings ?? _ratings).isNotEmpty) 'ratings': ratings ?? _ratings,
    if (!draft) 'visit': ?(resetVisit ? null : visit ?? _visit)?.toJson(),
  });

  void _accept(String? raw) {
    final data = raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
    final int revision = data == null ? 0 : data['revision'];
    final String name = data == null ? '' : data['name'];
    final String phase = data == null ? '' : data['phase'];
    final int? open = data?['open'];
    final int? variationVersion = data?['variationVersion'];
    final weekly = WeeklyPlan.decode(data?['goals'] ?? []);
    final bool offered = data?['offered'] ?? false;
    final bool accountDismissed = data?['accountDismissed'] ?? false;
    final bool draft = data?['draft'] ?? false;
    final visit = data?['visit'] == null ? null : Daily.decode(data!['visit']);
    final ratings =
        (data?['ratings'] as Map<String, dynamic>? ?? <String, dynamic>{}).map(
          (key, row) => MapEntry(key, Assessment.decode(row)),
        );
    final options = data?['preferences'] == null
        ? const Preferences()
        : Preferences.decode(data!['preferences']);
    final events = data == null
        ? <Practice>[]
        : [for (final e in data['events']) Practice.decode(e)];
    if (data != null &&
        (revision < 1 ||
            !draft && name.trim().isEmpty ||
            variationVersion != null &&
                (open == null || variationVersion < 1) ||
            ratings.keys.any(
              (key) => !events.any((event) => event.intent == key),
            ) ||
            draft &&
                (events.isNotEmpty ||
                    open != null ||
                    offered ||
                    accountDismissed ||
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
                  variationVersion: variationVersion,
                  weekly: weekly,
                  offered: offered,
                  accountDismissed: accountDismissed,
                  options: options,
                  draft: draft,
                  ratings: ratings,
                  visit: visit,
                  resetVisit: visit == null,
                ))) {
      throw const FormatException('Unsupported local book');
    }
    _name = name;
    _preferences = options;
    _draft = draft;
    _ratings = Map.unmodifiable(ratings);
    _visit = visit;
    _phase = phase;
    _open = open;
    _variationVersion = variationVersion;
    _plan = weekly;
    _offered = offered;
    _accountDismissed = accountDismissed;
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
      _encode(
        _revision + 1,
        name.trim(),
        phase,
        events,
        options: options,
        resetVisit: true,
      ),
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
      accountDismissed: false,
      ratings: const {},
      draft: true,
    ),
  );

  Future<Outcome> bookmark(int? id, {int? variationVersion}) {
    if (!ready || id != null && (id < 100 || id > 131)) {
      throw ArgumentError('Invalid activity');
    }
    return _write(
      _encode(
        _revision + 1,
        name,
        phase,
        events,
        open: id,
        variationVersion: variationVersion,
      ),
    );
  }

  Future<Outcome> recordVisit(Daily value) {
    if (!ready) throw StateError('No profile');
    final next = _encode(
      _revision,
      name,
      phase,
      events,
      open: open,
      variationVersion: variationVersion,
      visit: value,
    );
    if (next == _raw) return Future.value(Outcome.saved);
    return _write(
      _encode(
        _revision + 1,
        name,
        phase,
        events,
        open: open,
        visit: value,
        variationVersion: variationVersion,
      ),
    );
  }

  Future<Outcome> confirm(Practice event, {Daily? access}) {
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
      _encode(
        _revision + 1,
        name,
        phase,
        [...events, event],
        offered: true,
        visit: access,
      ),
    );
  }

  Future<Outcome> dismissAccountOffer() {
    if (!offerAccount) throw StateError('Account offer unavailable');
    return _write(
      _encode(
        _revision + 1,
        name,
        phase,
        events,
        accountDismissed: true,
        open: open,
        variationVersion: variationVersion,
      ),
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
      _write(
        _encode(
          _revision + 1,
          name,
          phase,
          preview(event, day, now),
          ratings: day == null ? ({...ratings}..remove(event.intent)) : ratings,
        ),
      );

  Future<Outcome> assess(Practice event, Assessment assessment) {
    if (!events.contains(event) || event.author != 'adult') {
      throw StateError('Invalid author');
    }
    final changes = {...ratings};
    if (assessment.empty) {
      changes.remove(event.intent);
    } else {
      changes[event.intent] = Assessment.decode(assessment.toJson());
    }
    return _write(
      _encode(_revision + 1, name, phase, events, ratings: changes),
    );
  }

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

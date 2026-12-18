import 'dart:convert';

import 'journal.dart';
import 'practice.dart';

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

  static const phases = ['6-11', '12-23', '24-35', '36-47'];

  String _encode(
    int revision,
    String name,
    String phase,
    List<Practice> events, {
    int? open,
  }) => jsonEncode({
    'schema': 2,
    'revision': revision,
    'name': name,
    'phase': phase,
    'events': events,
    'open': ?open,
  });

  void _accept(String? raw) {
    final data = raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
    final int revision = data == null ? 0 : data['revision'];
    final String name = data == null ? '' : data['name'];
    final String phase = data == null ? '' : data['phase'];
    final int? open = data?['open'];
    final events = data == null
        ? <Practice>[]
        : [for (final e in data['events']) Practice.decode(e)];
    if (data != null &&
        (revision < 1 ||
            name.trim().isEmpty ||
            !phases.contains(phase) ||
            events.any((e) => e.child != 'local' || e.author != 'adult') ||
            events.map((e) => e.intent).toSet().length != events.length ||
            open != null && (open < 100 || open > 131) ||
            raw != _encode(revision, name, phase, events, open: open))) {
      throw const FormatException('Unsupported local book');
    }
    _name = name;
    _phase = phase;
    _open = open;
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

  Future<Outcome> profile(String name, String phase) {
    if (name.trim().isEmpty || !phases.contains(phase)) {
      throw ArgumentError('Invalid profile');
    }
    return _write(_encode(_revision + 1, name.trim(), phase, events));
  }

  Future<Outcome> bookmark(int? id) {
    if (name.isEmpty || id != null && (id < 100 || id > 131)) {
      throw ArgumentError('Invalid activity');
    }
    return _write(_encode(_revision + 1, name, phase, events, open: id));
  }

  Future<Outcome> confirm(Practice event) {
    if (!_loaded ||
        busy ||
        uncertain ||
        name.isEmpty ||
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
    return _write(_encode(_revision + 1, name, phase, [...events, event]));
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

import 'dart:convert';
import 'dart:math';

import 'catalog.dart';
import 'journal.dart';
import 'local_book.dart';
import 'practice.dart';
import 'weekly.dart';
import 'test_service.dart';

extension FamilyRows on Json {
  List<Json> list(String key) => (this[key] as List).cast<Json>();
}

String operationId() {
  final random = Random.secure();
  return List.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

String calendarDay(DateTime day) => day.toIso8601String().split('T').first;
Json preview(LocalBook book, DateTime now) => {
  'name': book.name,
  'phase': book.phaseAt(now),
  'birth': ?book.preferences.birth?.toString(),
  'events': [
    for (final e in book.events)
      {
        'intent': e.intent,
        'activity': e.activity,
        'version': e.version,
        'day': calendarDay(e.day),
        'recorded': e.recorded.toUtc().toIso8601String(),
        'variation': e.variation,
        'assessment': ?book.ratings[e.intent]?.toJson(),
      },
  ],
  'goals': [
    for (final row in book.plan.changes.entries)
      {
        'week': calendarDay(row.key),
        'days': row.value.days,
        'protectedDays': row.value.protectedDays,
      },
  ],
};

class SharedHistory {
  SharedHistory(Json child)
    : events = [
        for (final e in child.list('events'))
          Practice.decode({
            'intent': e['intent'],
            'child': 'local',
            'author': e['mine'] ? 'adult' : 'other',
            'activity': e['activity'],
            'version': e['version'],
            'journey': e['journey'],
            'chapter': e['chapter'],
            'group': e['group'],
            'day': e['day'],
            'recorded': DateTime.parse(e['recorded']).toUtc().toIso8601String(),
            'title': e['title'],
            if (e['variation']) 'variation': 'cue',
          }),
      ],
      plan = WeeklyPlan.decode([
        for (final g in child.list('goals'))
          [
            DateTime.parse("${g['week']}T00:00:00Z").toIso8601String(),
            g['days'],
            g['protectedDays'],
          ],
      ]);
  final List<Practice> events;
  final WeeklyPlan plan;
  ProgressSummary get progress => ProgressSummary(events, plan);
}

class FamilyClient {
  FamilyClient(this.storage, this.service);
  final Storage storage;
  final TestService service;
  Json _state = {};
  String? _raw;
  bool loaded = false;
  bool get signedIn => _state['account'] != null;
  String? get selected => _state['selected'];
  bool get transferring => _state['transfer'] != null;
  List<Json> get pending => List<Json>.from(_state['pending'] ?? []);
  Json? get snapshot {
    final Json? data = _state['snapshot'];
    if (data == null || !signedIn) return null;
    final now = service.now().toUtc();
    final start = DateTime.fromMillisecondsSinceEpoch(
      data['validated'],
      isUtc: true,
    );
    if (now.isBefore(start) ||
        now.difference(start) >= const Duration(hours: 24) ||
        !now.isBefore(DateTime.parse(_state['account']['expires']))) {
      return null;
    }
    return data;
  }

  Future<void> load() async {
    _raw = await storage.read();
    _state = _raw == null ? {} : jsonDecode(_raw!);
    loaded = true;
  }

  Future<void> _save(Json next) async {
    if (!loaded) throw StateError('Load first');
    final raw = jsonEncode(next);
    try {
      await storage.replace(_raw, raw);
    } finally {
      await load();
    }
    if (_raw != raw) throw StateError('Concurrent family write');
  }

  Future<Json> call(String route, Json body) async {
    try {
      return await service.post(
        '/v1/$route',
        body,
        token: _state['account']?['token'],
      );
    } on ServiceFailure catch (e) {
      if (e.status == 401 && signedIn) {
        _state = {};
        await _save({});
      }
      if (e.status == 403 && route == 'family') {
        final cleared = {..._state}
          ..remove('snapshot')
          ..remove('selected');
        cleared['pending'] = pending
            .where((p) => p['family'] != body['family'])
            .toList();
        _state = cleared;
        await _save(cleared);
      }
      rethrow;
    }
  }

  Future<void> login(Json input) async {
    final account = await call('login', input);
    await _save({'account': account});
  }

  Future<String> govern(Json request) async {
    final result = await call('govern', request);
    final String state = result['state'];
    if (state == 'account') {
      _state = {};
      await _save({});
    } else if (state == 'left' ||
        state == 'removed' &&
            (request['action'] == 'family' ||
                request['member'] == _state['account']['id'])) {
      final next = {..._state}
        ..remove('snapshot')
        ..remove('selected');
      next['pending'] = pending
          .where((p) => p['family'] != request['family'])
          .toList();
      _state = next;
      await _save(next);
    } else {
      await refresh(request['family']);
    }
    return state;
  }

  Future<Json> reminders([Json? changes]) => call(
    changes == null ? 'reminders' : 'schedule',
    {...?changes, 'offset': service.now().timeZoneOffset.inMinutes},
  );

  Future<void> closeAll() async {
    await call('logout', {'id': 'all'});
    await _save({});
  }

  Future<void> logout() async {
    await call('logout', {'id': _state['account']['session']});
    await _save({});
  }

  Future<void> transfer(String name, Json profile, {String? family}) async {
    if (transferring) throw StateError('Unresolved transfer');
    await _save({
      ..._state,
      'transfer': {
        'intent': operationId(),
        'confirmed': true,
        if (family == null) 'name': name else 'family': family,
        'child': profile,
      },
    });
    await resumeTransfer();
  }

  Future<void> resumeTransfer() async {
    final Json request = _state['transfer'];
    final receipt = await call(
      request.containsKey('family') ? 'add' : 'create',
      request,
    );
    final data = await refresh(receipt['family']);
    final Json child = data
        .list('children')
        .singleWhere((c) => c['id'] == receipt['child']);
    final ids = child.list('events').map((e) => e['intent']).toSet();
    if (!(request['child']['events'] as List).every(
      (e) => ids.contains(e['intent']),
    )) {
      throw StateError('Incomplete transfer');
    }
    await _save(
      {..._state, 'receipt': receipt, 'selected': child['id']}
        ..remove('transfer'),
    );
  }

  Future<Json> refresh(String id) async {
    final data = await call('family', {'family': id});
    final now = service.now().millisecondsSinceEpoch;
    if (data['id'] != id || (now - (data['validated'] as int)).abs() > 120000) {
      throw const FormatException('Invalid family receipt');
    }
    data['validated'] = min<int>(now, data['validated']);
    final next = {..._state, 'snapshot': data};
    if (!data.list('children').any((c) => c['id'] == selected)) {
      next.remove('selected');
    }
    next['pending'] = pending
        .where((p) => p['family'] != id || p['epoch'] == data['epoch'])
        .toList();
    await _save(next);
    return data;
  }

  Future<void> select(String id) async {
    if (snapshot?.list('children').any((c) => c['id'] == id) != true) {
      throw StateError('Invalid profile');
    }
    await _save({..._state, 'selected': id});
  }

  Future<void> record(
    Entry entry,
    List<String> children, {
    bool variation = false,
  }) async {
    final data = snapshot;
    if (data == null ||
        !children.contains(selected) ||
        children.any(
          (id) => !data.list('children').any((c) => c['id'] == id),
        )) {
      throw StateError('Invalid access');
    }
    final now = service.now();
    await _save({
      ..._state,
      'pending': [
        ...pending,
        {
          'family': data['id'],
          'epoch': data['epoch'],
          'children': children,
          'separate': false,
          'event': {
            'intent': operationId(),
            'activity': entry.id,
            'version': entry.version,
            'day': calendarDay(now),
            'recorded': now.toUtc().toIso8601String(),
            'variation': variation,
          },
        },
      ],
    });
  }

  String? get currentId => _state['snapshot']?['id'];
  List<Json> get queue =>
      pending.where((p) => p['family'] == snapshot?['id']).toList();
  Future<void> resolve({required bool separate}) async {
    final rows = pending;
    final first = queue.first;
    if (separate) {
      first['separate'] = true;
    } else {
      rows.remove(first);
    }
    await _save({..._state, 'pending': rows});
  }

  Future<void> enqueue(String route, Json fields) async {
    final f = snapshot;
    if (f == null ||
        selected == null ||
        !{'target', 'profile', 'change'}.contains(route)) {
      throw StateError('Invalid family operation');
    }
    await _save({
      ..._state,
      'pending': [
        ...pending,
        {
          ...fields,
          'route': route,
          'operation': operationId(),
          'family': f['id'],
          'epoch': f['epoch'],
          'child': selected,
        },
      ],
    });
  }

  Future<void> sync() async {
    final id = currentId;
    if (id == null) return;
    await refresh(id);
    if (queue.isEmpty) return;
    while (queue.isNotEmpty) {
      final row = queue.first;
      final payload = {...row};
      final String route = payload.remove('route') ?? 'practice';
      await call(route, payload);
      await _save({..._state, 'pending': pending..remove(row)});
    }
    await refresh(id);
  }
}

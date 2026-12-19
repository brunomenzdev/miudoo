import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'catalog.dart';
import 'daily.dart';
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
  'options': book.preferences.personal,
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
  ({Practice event, int seeds, Set<Milestone> earned})? receipt(
    String? intent,
  ) {
    final event = events
        .where((e) => e.intent == intent && e.author == 'adult')
        .firstOrNull;
    if (event == null) return null;
    final before = ProgressSummary(
      events.where((e) => e.intent != intent).toList(),
      plan,
    );
    final after = progress;
    return (
      event: event,
      seeds: after.garden.seeds - before.garden.seeds,
      earned: after.awards.difference(before.awards),
    );
  }
}

/// Ticket receipts are private to the signed-in adult on this installation.
class AccountHelpStorage implements Storage {
  AccountHelpStorage(this.client)
    : session = client._state['account']?['session'];
  final FamilyClient client;
  final String? session;

  @override
  Future<String?> read() async {
    if (session == null ||
        session != client._state['account']?['session'] ||
        !client.service.now().toUtc().isBefore(
          DateTime.parse(client._state['account']['expires']),
        )) {
      throw StateError('Expired account inbox');
    }
    return client._state['help'];
  }

  @override
  Future<void> replace(String? expected, String value) async {
    if (await read() != expected) throw StateError('Concurrent inbox update');
    await client._save({...client._state, 'help': value});
  }
}

class PendingFailure extends ServiceFailure {
  PendingFailure(ServiceFailure error, this.row)
    : super(error.status, error.reason);
  final Json row;
  bool matches(Json? candidate) => jsonEncode(candidate) == jsonEncode(row);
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

  bool get entitled {
    final f = snapshot;
    final Json? plan = f?['plan'];
    if (f == null ||
        plan == null ||
        plan['family'] != f['id'] ||
        plan['simulation'] != true ||
        plan['active'] != true) {
      return false;
    }
    final until = DateTime.tryParse(plan['until'] ?? '');
    return until != null && service.now().toUtc().isBefore(until);
  }

  Future<bool> allow(Entry item) async {
    if (!item.available || snapshot == null) return false;
    if (item.access == Access.free) return true;
    if (!entitled) return false;
    try {
      final grant = await call('instruction', {
        'family': currentId,
        'activity': item.id,
        'version': item.version,
      });
      return grant['allowed'] == true && entitled;
    } on ServiceFailure catch (e) {
      if (e.status == 0) return entitled;
      if (e.status == 403 || e.status == 409) {
        final data = snapshot;
        if (data != null) {
          data.remove('plan');
          await _save(_state);
          await refresh(data['id']);
        }
        return false;
      }
      rethrow;
    } on SocketException {
      return entitled;
    } on TimeoutException {
      return entitled;
    }
  }

  bool get checkingPurchase => _state['orders']?[currentId] != null;
  Future<Json> plan({bool restore = false}) async {
    final id = currentId;
    if (id == null) throw StateError('No family');
    final status = await call(restore ? 'restore' : 'plan', {'family': id});
    if (status['family'] != id || status['simulation'] != true) {
      throw StateError('Invalid channel');
    }
    await refresh(id);
    if (checkingPurchase) {
      final Json orders = {..._state['orders']}..remove(id);
      await _save({..._state, 'orders': orders});
    }
    return status;
  }

  Future<Json> purchase(Json offer, String scenario) async {
    if (snapshot == null ||
        offer['family'] != currentId ||
        offer['canBuy'] != true ||
        checkingPurchase) {
      throw StateError('Verify plan');
    }
    final id = operationId();
    await _save({
      ..._state,
      'orders': {...?_state['orders'] as Json?, currentId!: id},
    });
    await call('buy', {
      'family': currentId,
      'intent': id,
      'confirmed': true,
      'cents': offer['cents'],
      'scenario': scenario,
    });
    return plan();
  }

  Future<void> simulate(Json order, String action) async {
    await call('simulate', {
      'order': order['order'],
      'action': action,
      'sequence': order['sequence'],
    });
    if (currentId != null) {
      await refresh(currentId!);
    }
  }

  Future<void> load() async {
    _raw = await storage.read();
    _state = _raw == null ? {} : jsonDecode(_raw!);
    final Json? cached = _state['snapshot'];
    if (cached != null) {
      cached.putIfAbsent('requests', () => []);
      cached.putIfAbsent('personalized', () => false);
      cached.putIfAbsent('held', () => false);
      for (final c in cached.list('children')) {
        c.putIfAbsent('optionsRevision', () => 0);
      }
    }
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
      if (e.status == 403 && (route == 'family' || route == 'open')) {
        final cleared = {..._state};
        if (currentId == body['family']) {
          cleared.remove('snapshot');
          cleared.remove('selected');
        }
        cleared['visits'] = _visits
          ..removeWhere((k, v) => v['family'] == body['family']);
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
      next['visits'] = _visits
        ..removeWhere((k, v) => v['family'] == request['family']);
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
    next['visits'] = _visits
      ..removeWhere(
        (k, v) =>
            v['family'] == id &&
            (v['epoch'] != data['epoch'] ||
                !data.list('children').any((c) => c['id'] == k)),
      );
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

  Future<String> record(
    Entry entry,
    List<String> children, {
    bool variation = false,
    DateTime? day,
  }) async {
    final data = snapshot;
    if (data == null ||
        entry.access == Access.subscription && !entitled ||
        !children.contains(selected) ||
        children.any(
          (id) => !data.list('children').any((c) => c['id'] == id),
        )) {
      throw StateError('Invalid access');
    }
    final now = service.now();
    final intent = operationId();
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
            'intent': intent,
            'activity': entry.id,
            'version': entry.version,
            'day': calendarDay(day ?? now),
            'recorded': now.toUtc().toIso8601String(),
            'variation': variation,
          },
        },
      ],
    });
    return intent;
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
        !{
          'target',
          'profile',
          'change',
          'options',
          'materials',
          'propose',
          'decide',
        }.contains(route)) {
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

  Json get _visits => {...?_state['visits'] as Json?};

  Daily arrival(Json child, DateTime now) {
    final value = _visits[child['id']]?['value'] ?? child['visit'];
    return Daily.arrive(
      value == null ? null : Daily.decode(value),
      now,
      SharedHistory(child).events,
    );
  }

  Future<void> remember(Json child, Daily daily) async {
    final f = snapshot;
    if (f == null || child['id'] != selected) throw StateError('Invalid visit');
    final value = daily.toJson();
    final previous = _visits[selected]?['value'] ?? child['visit'];
    if (previous != null &&
        jsonEncode(Daily.decode(previous).toJson()) == jsonEncode(value)) {
      return;
    }
    await _save({
      ..._state,
      'visits': {
        ..._visits,
        selected!: {
          'child': selected,
          'family': f['id'],
          'epoch': f['epoch'],
          'operation': operationId(),
          'revision': child['visitRevision'],
          'value': value,
        },
      },
    });
  }

  Future<void> flushVisits() async {
    final f = snapshot;
    if (f == null) return;
    for (final child in f.list('children')) {
      final Json? update = _visits[child['id']];
      if (update == null) continue;
      final day = Daily.decode(update['value']).day;
      if (service.now().toUtc().difference(day).inDays < 90) {
        try {
          await call('visit', update);
          child['visit'] = update['value'];
          child['visitRevision'] = update['revision'] + 1;
        } on ServiceFailure catch (e) {
          if (e.status != 409 || e.reason != 'visit') rethrow;
          await refresh(f['id']);
        }
      }
      await _save({..._state, 'visits': _visits..remove(child['id'])});
    }
  }

  Future<void> sync() async {
    final id = currentId;
    if (id == null) return;
    await refresh(id);
    final changed = queue.isNotEmpty;
    PendingFailure? blocked;
    for (final row in queue) {
      // A rejected write must not prevent independent practice confirmations.
      if (blocked != null && row.containsKey('route')) continue;
      final payload = {...row};
      final String route = payload.remove('route') ?? 'practice';
      try {
        await call(route, payload);
      } on ServiceFailure catch (e) {
        if (!{400, 403, 409}.contains(e.status)) rethrow;
        blocked ??= PendingFailure(e, row);
        if (e.status == 403) {
          await refresh(id);
          if (!queue.any((p) => jsonEncode(p) == jsonEncode(row))) break;
        }
        continue;
      }
      await _save({
        ..._state,
        'pending': pending
          ..removeWhere((p) => jsonEncode(p) == jsonEncode(row)),
      });
    }
    if (changed) await refresh(id);
    if (blocked != null && blocked.matches(queue.firstOrNull)) throw blocked;
    await flushVisits();
  }
}

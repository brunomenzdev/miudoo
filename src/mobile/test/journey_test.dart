import 'package:flutter_test/flutter_test.dart';
import 'package:miudoo_internal/journey.dart';
import 'package:miudoo_internal/platform.dart';
import 'package:miudoo_internal/catalog.dart';

class Memory extends DeviceStore {
  String? raw;
  bool failBefore = false, failAfter = false, failRead = false;
  int writes = 0;
  @override
  Future<String?> read() async {
    if (failRead) throw StateError('Read failed');
    return raw;
  }

  @override
  Future<void> write(String snapshot, {required String? expected}) async {
    if (raw != expected) throw StateError('Concurrent write');
    writes++;
    if (failBefore) throw StateError('No space');
    raw = snapshot;
    if (failAfter) {
      failRead = true;
      throw StateError('Lost acknowledgment');
    }
  }
}

void main() {
  final day = DateTime(2026, 12, 15);
  final h = Journey.start('Brisa', historyDay: DateTime(2026, 12, 13));
  final repeat = (id: 2, activity: 'B3', day: day);
  test(
    'Conflicting writer requires refresh and preserves its record',
    () async {
      final store = Memory()..raw = h.encode();
      final stale = Journal(store);
      await stale.load();
      store.raw = h.confirm(repeat).encode();
      await expectLater(
        stale.save(h.plan(minutes: 1, routines: {})),
        throwsStateError,
      );
      expect(stale.conflict, isTrue);
      await stale.load();
      expect(stale.conflict, isFalse);
      expect(stale.value!.count('B3'), 2);
      expect(store.writes, 0);
    },
  );
  test('Eight complete examples, equivalent groups and independent phase histories', () {
    expect(catalog.map((a) => a.id).toSet(), hasLength(8));
    for (final a in catalog) {
      expect(a.complete, isTrue);
      expect(activity(a.alternative).phase, a.phase);
    }
    for (final phase in ['Brisa', 'Trama']) {
      final empty = Journey.start(phase);
      expect(empty.practices, isEmpty);
      final initial = Journey.start(phase, historyDay: day);
      final original = initial.suggest(catalog)!;
      expect(original.minutes, 5);
      final shorter = initial.plan(
        minutes: 1,
        routines: initial.routines,
        choice: original.id,
      );
      expect(shorter.suggest(catalog)!.minutes, 1);
      expect(shorter.suggest([]), isNull);
      expect(shorter.plan(minutes: 1, routines: {}).suggest(catalog), isNull);
      final resumed = Journey.decode(shorter.encode());
      expect(resumed.choice, original.id);
      expect(resumed.minutes, 1);
      expect(resumed.practices, initial.practices);
      expect(
        resumed.confirm((id: 2, activity: original.id, day: day)).chapters,
        hasLength(2),
      );
    }
  });
  test('Replay, conflict and explicit same-day repeat', () {
    final two = h.confirm(repeat);
    expect(two.confirm(repeat), same(two));
    expect(two.experienced, hasLength(2));
    expect(two.repeats, 1);
    expect(two.chapters, {'Despedida'});
    expect(
      () => two.confirm((id: 2, activity: 'B1', day: day)),
      throwsStateError,
    );
    expect(two.confirm((id: 3, activity: 'B3', day: day)).repeats, 2);
  });
  test('Only one write, stale plan cannot destroy confirmation', () async {
    final store = Memory();
    final journal = Journal(store);
    await journal.load();
    await journal.save(h);
    final write = journal.save(h.confirm(repeat));
    expect(() => journal.save(h), throwsStateError);
    await write;
    expect(
      () => journal.save(h.plan(minutes: 1, routines: {})),
      throwsStateError,
    );
    expect(
      () => journal.save(h.confirm((id: 2, activity: 'B1', day: day))),
      throwsStateError,
    );
    final restored = Journal(store);
    await restored.load();
    expect(restored.value!.count('B3'), 2);
  });
  for (final after in [false, true]) {
    test('Retry after failure, committed = $after', () async {
      final store = Memory();
      final journal = Journal(store);
      await journal.load();
      await journal.save(h);
      store.failBefore = !after;
      store.failAfter = after;
      await expectLater(journal.save(h.confirm(repeat)), throwsStateError);
      expect(journal.value, h);
      expect(() => journal.save(h), throwsStateError);
      store.failBefore = store.failAfter = store.failRead = false;
      await journal.retry();
      expect(journal.value!.count('B3'), 2);
      expect(store.writes, after ? 2 : 3);
    });
  }
  test('Unknown schema and corruption block overwrite', () async {
    for (final raw in [
      '{',
      '{"version":2}',
      h.encode().replaceFirst('B3', 'XX'),
    ]) {
      final store = Memory()..raw = raw;
      final journal = Journal(store);
      await expectLater(journal.load(), throwsA(anything));
      expect(() => journal.save(h), throwsStateError);
      expect(store.raw, raw);
    }
  });
}

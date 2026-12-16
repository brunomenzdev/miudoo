import 'package:caderno/recommend.dart';

import 'fixture.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:caderno/journal.dart';

class Memory implements Storage {
  String? raw;
  bool offline = false, fail = false, unknown = false;
  @override
  Future<String?> read() async {
    if (offline) throw StateError('offline');
    return raw;
  }

  @override
  Future<void> replace(String? expected, String value) async {
    if (raw != expected || fail) throw StateError('failed');
    raw = value;
    if (unknown) {
      offline = true;
      throw StateError('lost ack');
    }
  }
}

void main() {
  for (final phase in Phase.values) {
    test('switch, restore, defer and repeat $phase', () {
      final start = Journal.start(phase, true);
      final first = start.suggest(catalog)!;
      expect(first.id, phase.index * 4);
      final short = start.choose(first.id).adjust(1, {phase.chapters.last});
      final alt = short.suggest(catalog)!;
      expect(alt.id, start.rated);
      final selected = Journal.decode(short.choose(alt.id).encode());
      expect(selected.previous, first.id);
      expect(selected.fits(first), false);
      expect(selected.adjust(1, {}).suggest(catalog), null);
      expect(selected.choose(null).count(alt.id), 1);
      expect(selected.record(alt.id, 1).count(alt.id), 2);
      expect(selected.record(first.id, 0).completed(first.chapter), true);
      expect(
        () => selected.record(phase.other.index * 4, 0),
        throwsArgumentError,
      );
    });
  }
  test('unreadable snapshot is preserved', () async {
    final store = Memory()..raw = '{}';
    await expectLater(Ledger(store).load(), throwsA(anything));
    expect(store.raw, '{}');
  });
  test('conflict and unknown completion cannot append twice', () async {
    final store = Memory();
    final ledger = Ledger(store);
    final h = Journal.start(Phase.breeze, false);
    store.fail = true;
    expect(await ledger.save(h), Outcome.retry);
    store.fail = false;
    expect(await ledger.save(h), Outcome.saved);
    final other = Ledger(store);
    await other.load();
    final intent = h.record(2, 0);
    store.unknown = true;
    final first = ledger.save(intent);
    await expectLater(ledger.save(intent), throwsStateError);
    expect(await first, Outcome.retry);
    store.offline = false;
    expect(await ledger.save(intent), Outcome.saved);
    expect(await other.save(h.record(1, 1)), Outcome.conflict);
    await other.load();
    expect(other.current!.count(2), 1);
    await expectLater(ledger.save(intent), throwsStateError);
  });
}

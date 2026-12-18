import 'dart:io';

import 'package:caderno/catalog.dart';
import 'package:caderno/local_book.dart';
import 'package:caderno/journal.dart';
import 'package:caderno/practice.dart';
import 'package:flutter_test/flutter_test.dart';

import 'rehearsal.dart';

class LostResponse extends FakeDevice {
  bool fail = false;
  bool unreadable = false;
  @override
  Future<void> replace(String? expected, String value) async {
    await super.replace(expected, value);
    if (fail) {
      unreadable = true;
      throw StateError('lost response');
    }
  }

  @override
  Future<String?> read() async {
    if (unreadable) throw StateError('unavailable');
    return raw;
  }
}

void main() {
  final entry = Catalog.parse(
    File('android/app/src/debug/assets/internal.json').readAsStringSync(),
  ).find(100)!;
  final date = DateTime.utc(2026, 12, 15);
  Practice event(String id) => Practice.confirm(
    intent: id,
    child: 'local',
    author: 'adult',
    entry: entry,
    day: date,
    now: date,
  );
  test(
    'uncertain write blocks changes until reconciled and survives restart',
    () async {
      final storage = LostResponse();
      final book = LocalBook(storage);
      await book.load();
      expect(await book.profile('Lua', '6-11'), Outcome.saved);
      storage.fail = true;
      final pending = book.confirm(event('a'));
      expect(() => book.confirm(event('a')), throwsStateError);
      expect(await pending, Outcome.retry);
      expect(book.events, isEmpty);
      expect(() => book.profile('Sol', '12-23'), throwsStateError);
      storage.unreadable = false;
      storage.fail = false;
      expect(await book.retry(), Outcome.saved);
      final reopened = LocalBook(storage);
      await reopened.load();
      expect(reopened.name, 'Lua');
      expect(await reopened.confirm(event('a')), Outcome.saved);
      expect(reopened.events, hasLength(1));
      expect(await reopened.confirm(event('b')), Outcome.saved);
      expect(reopened.events, hasLength(2));
      expect(await book.profile('Sol', '12-23'), Outcome.conflict);
      await book.load();
      expect(book.events, hasLength(2));
      expect(book.name, 'Lua');
    },
  );
  test('corruption and unknown revisions block replacement', () async {
    final storage = FakeDevice();
    final book = LocalBook(storage);
    await book.load();
    await book.profile('Lua', '6-11');
    final original = storage.raw!;
    for (final raw in [
      '{',
      original.replaceFirst('"schema":2', '"schema":3'),
    ]) {
      storage.raw = raw;
      await expectLater(book.load(), throwsFormatException);
      expect(() => book.profile('Sol', '6-11'), throwsStateError);
      expect(storage.raw, raw);
    }
    storage.raw = original;
    await book.load();
    expect(book.name, 'Lua');
  });
}

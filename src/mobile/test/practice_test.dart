import 'dart:convert';
import 'dart:io';

import 'package:caderno/catalog.dart';
import 'package:caderno/practice.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final catalog = Catalog.parse(
    File('android/app/src/debug/assets/internal.json').readAsStringSync(),
  );
  Practice confirm(String intent, int id, int day, {String child = 'local'}) =>
      Practice.confirm(
        intent: intent,
        child: child,
        author: 'adult',
        entry: catalog.find(id)!,
        day: DateTime.utc(2026, 12, day),
        now: DateTime.utc(2026, 12, 18, 23),
      );
  test('either alternative completes the same chapter across all journeys', () {
    for (var id = 100; id < 132; id += 4) {
      final journey = catalog.find(id)!.journey;
      final first = confirm('a', id, 15);
      final alternate = confirm('b', id + 1, 15);
      expect(Garden([first, alternate], 'local').chapters, 1);
      for (final a in [first, alternate]) {
        for (final b in [id + 2, id + 3]) {
          expect(
            Garden([a, confirm('c', b, 16)], 'local').flowered(journey),
            isTrue,
          );
        }
      }
    }
  });
  test('same day, repeat, flowering, replay, restart and correction', () {
    final events = <Practice>[];
    Garden garden() => Garden(events, 'local');
    events.add(confirm('a', 100, 15));
    expect(garden().seeds, 8);
    events.add(confirm('b', 100, 15));
    expect(garden().seeds, 8);
    expect(garden().growth(events.first.journey), 2);
    events.add(confirm('c', 100, 17));
    expect(garden().seeds, 11);
    events.add(confirm('d', 102, 18));
    final g = garden();
    expect(
      (
        g.seeds,
        g.practices,
        g.repetitions,
        g.distinct,
        g.days,
        g.chapters,
        g.journeys,
      ),
      (29, 4, 2, 2, 3, 2, 1),
    );
    events.add(confirm('e', 102, 18));
    events.add(events.last);
    events.add(confirm('f', 103, 18, child: 'other'));
    final restored = (jsonDecode(jsonEncode(events)) as List)
        .map((row) => Practice.decode(row))
        .toList();
    final result = Garden(restored, 'local');
    expect(result.growth(events.first.journey), 5);
    expect(result.seeds, 29);
    restored[2] = confirm('c', 100, 15);
    expect(Garden(restored, 'local').seeds, 26);
    restored.removeWhere((e) => e.activity == 102);
    expect(Garden(restored, 'local').seeds, 8);
    expect(
      () => Garden([...events, confirm('a', 101, 15)], 'local'),
      throwsStateError,
    );
    expect(() => confirm('g', 100, 19), throwsArgumentError);
  });
}

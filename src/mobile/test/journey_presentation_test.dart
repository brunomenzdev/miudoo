import 'dart:convert';
import 'dart:io';

import 'package:caderno/catalog.dart';
import 'package:caderno/journey_presentation.dart';
import 'package:caderno/practice.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final raw = File('android/app/src/debug/assets/internal.json')
      .readAsStringSync();
  final rows = Catalog.parse(raw).entries;
  final now = DateTime.utc(2026, 12, 17);
  Practice record(int id, String intent, {String child = 'local'}) =>
      Practice.confirm(
        intent: intent,
        child: child,
        author: 'adult',
        entry: rows.singleWhere((e) => e.id == id),
        day: now,
        now: now,
      );
  final first = record(108, 'a'), second = record(110, 'b');
  test(
    'the first available incomplete chapter follows independent credits',
    () {
      for (final events in <List<Practice>>[
        [],
        [first],
        [second],
        [first, second],
        [first, record(109, 'c')],
      ]) {
        final view = JourneyPresentation(rows, events, '12-23');
        final journey = view.sections.first;
        expect(journey.name, 'Gestos do dia');
        expect(
          journey.completed,
          [first, second].where(events.contains).length,
        );
        expect(
          journey.complete,
          events.contains(first) && events.contains(second),
        );
        expect(
          journey.next?.index,
          events.contains(first)
              ? events.contains(second)
                    ? null
                    : 1
              : 0,
        );
      }
    },
  );
  test('only confirmed, distinct intents in this profile count', () {
    final view = JourneyPresentation(rows, [
      first,
      first,
      record(108, 'r'),
      record(100, 'x', child: 'other'),
    ], '12-23');
    expect(view.counts, {108: 2});
    expect(view.sections.length, 2);
    expect(view.sections.first.completed, 1);
    expect(
      () => JourneyPresentation(rows, [first, record(109, 'a')], '12-23'),
      throwsStateError,
    );
  });
  test(
    'phase changes and loss of access preserve historical bindings only',
    () {
      final free = rows.where((e) => e.access == Access.free);
      final paid = record(112, 'p');
      final view = JourneyPresentation(free, [paid, first], '24-35');
      expect(view.sections.map((s) => s.name), [
        'Pequenas escolhas',
        'Gestos do dia',
        'Onde está?',
      ]);
      expect(view.sections.last.band, isNull);
      expect(view.sections.last.completed, 1);
      expect(view.sections.last.next, isNull);
      expect(view.sections[1].band, '12-23');
      expect(
        JourneyPresentation([], [
          first,
          second,
        ], 'outside').sections.single.complete,
        isTrue,
      );
      expect(JourneyPresentation(rows, [], 'outside').sections, isEmpty);
    },
  );
  test('unavailable rows never supply metadata and mixed routines have no common label', () {
    final json = jsonDecode(raw);
    json['entries'][8]['state'] = 'withdrawn';
    json['entries'][9]['state'] = 'suspended';
    json['entries'][10]['routine'] = 'Outra rotina';
    final section = JourneyPresentation(
      Catalog.parse(jsonEncode(json)).entries,
      [first],
      '12-23',
    ).sections.first;
    expect(section.chapters.first.rows, isEmpty);
    expect(section.chapters.first.completed, isTrue);
    expect(section.next!.routine, isNull);
    expect(section.next!.rows.length, 2);
  });
}

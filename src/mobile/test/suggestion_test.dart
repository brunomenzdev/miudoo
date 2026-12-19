import 'dart:convert';
import 'dart:io';

import 'package:caderno/assessment.dart';
import 'package:caderno/daily.dart';
import 'package:caderno/catalog.dart';
import 'package:caderno/practice.dart';
import 'package:caderno/preferences.dart';
import 'package:caderno/suggestion.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final raw = File('android/app/src/debug/assets/internal.json')
      .readAsStringSync();
  final entries = Catalog.parse(raw).entries.take(4).toList();
  final now = DateTime.utc(2026, 12, 17);
  final older = DateTime.utc(2026, 12, 11);
  Practice event(int id, DateTime day, {String author = 'adult'}) =>
      Practice.confirm(
        intent: '$id-$day',
        child: 'local',
        author: author,
        entry: entries.firstWhere((e) => e.id == id),
        day: day,
        now: now,
      );
  final first = event(100, older);
  Suggestion choose({
    Moment moment = const Moment(),
    Preferences options = const Preferences(),
    List<Practice> events = const [],
    Assessment? answer,
    List<Entry>? rows,
    int? last,
    bool home = false,
    List<String> shared = const [],
  }) => suggestNow(
    entries: rows ?? entries,
    phase: '6-11',
    now: now,
    events: events,
    preferences: options,
    ratings: {first.intent: ?answer},
    moment: moment,
    previousDay: last,
    homeWithoutMaterials: home,
    sharedRoutines: shared,
  );
  test('daily duration ranks options and never blocks a longer activity', () {
    final rows = entries.take(2).toList();
    expect(
      choose(rows: rows, options: const Preferences(minutes: 5)).entry!.id,
      101,
    );
    expect(
      choose(rows: rows, options: const Preferences(minutes: 1)).entry!.id,
      100,
    );
    expect(
      choose(
        rows: [rows.last],
        options: const Preferences(minutes: 1),
      ).entry!.id,
      101,
    );
    expect(
      choose(rows: [rows.last], moment: const Moment(minutes: 1)).gap,
      GapReason.time,
    );
  });
  test('shared constraints allow temporary choices without changing another profile', () {
    expect(choose(shared: ['Descanso']).entry!.routine, 'Descanso');
    expect(
      choose(
        shared: ['Descanso'],
        moment: const Moment(routine: 'Ao acordar'),
      ).entry!.id,
      100,
    );
    expect(choose().entry!.id, 100);
    final data = jsonDecode(raw);
    data['entries'][0]['materials'] = 'Livro';
    final rows = Catalog.parse(jsonEncode(data)).entries.take(1).toList();
    expect(choose(rows: rows, home: true).gap, GapReason.materials);
    final moment = const Moment().adjust(noMaterials: false);
    expect(
      choose(
        rows: rows,
        home: true,
        moment: Moment.decode(moment.toJson()),
      ).entry!.id,
      100,
    );
    expect(choose(rows: rows, home: true).gap, GapReason.materials);
  });
  test(
    'priority filters before history; no discard loop and stable tie break',
    () {
      expect(choose(rows: entries.reversed.toList()).entry!.id, 100);
      expect(
        choose(moment: const Moment(ready: false)).gap,
        GapReason.readiness,
      );
      expect(choose(moment: const Moment(discarded: [100])).entry!.id, 101);
      expect(
        choose(moment: const Moment(discarded: [100], minutes: 1)).entry!.id,
        102,
      );
      expect(
        choose(moment: const Moment(discarded: [100, 101, 102, 103])).gap,
        GapReason.dismissed,
      );
      expect(
        choose(options: const Preferences(suspended: [100, 101])).entry!.id,
        102,
      );
      expect(choose(last: 100).entry!.id, isNot(100));
      expect(
        choose(
          last: 100,
          moment: const Moment(minutes: 1, routine: 'Ao acordar'),
        ).reason,
        Reason.onlyOption,
      );
      final data = jsonDecode(raw);
      data['entries'][0]['materials'] = 'Livro';
      data['entries'][1]['state'] = 'withdrawn';
      expect(
        choose(
          rows: Catalog.parse(jsonEncode(data)).entries.take(2).toList(),
          moment: const Moment(noMaterials: true),
        ).gap,
        GapReason.materials,
      );
    },
  );
  test('independent difficulties, score and reduced personalization', () {
    final completed = [first, event(102, older)];
    Suggestion rated(Assessment a, {bool reduced = false}) => choose(
      events: completed,
      options: Preferences(reduced: reduced),
      answer: a,
    );
    expect(rated(const Assessment(score: 5)).entry!.id, 100);
    expect(
      rated(const Assessment(score: 5, leading: 5, participation: 1)).entry!.id,
      101,
    );
    expect(
      rated(const Assessment(score: 5, leading: 1, participation: 5)).entry!.id,
      101,
    );
    expect(
      rated(const Assessment(score: 5, leading: 1, participation: 6)).entry!.id,
      100,
    );
    expect(
      rated(const Assessment(score: 5), reduced: true).entry!.id,
      rated(const Assessment(score: 1), reduced: true).entry!.id,
    );
    const low = Assessment(score: 1);
    final reset = Preferences(resetAt: now.toUtc());
    expect(
      choose(
        events: [first],
        answer: low,
        rows: [entries.first],
        options: reset,
      ).entry!.id,
      100,
    );
    expect(Preferences.decode(reset.toJson()).resetAt, reset.resetAt);
    expect(
      choose(events: [first], answer: low, rows: [entries.first]).entry,
      isNull,
    );
    expect(
      choose(
        events: [first, event(100, now)],
        answer: low,
        rows: [entries.first],
      ).entry!.id,
      100,
    );
    expect(
      const Assessment(
        score: 4,
        participation: 6,
        leading: 5,
        fun: true,
      ).shared,
      {'score': 4, 'participation': 6},
    );
  });
  test('calendar returns and another author confirmation', () {
    final prior = Daily(older, shown: 100);
    for (final n in [0, 1, 2, 6, 7]) {
      final access = Daily.arrive(prior, older.add(Duration(days: n)), []);
      expect(
        access.prompt,
        n == 1
            ? ReturnPrompt.yesterday
            : n >= 7
            ? ReturnPrompt.planning
            : ReturnPrompt.none,
      );
    }
    final tomorrow = older.add(const Duration(days: 1));
    final other = event(100, older, author: 'other');
    expect(Daily.arrive(prior, tomorrow, [other]).prompt, ReturnPrompt.none);
    final question = Daily.arrive(prior, tomorrow, []);
    expect(Daily.arrive(question, tomorrow, [other]).prompt, ReturnPrompt.none);
    for (final choice in [ReturnAnswer.declined, ReturnAnswer.skipped]) {
      final persisted = Daily.decode(
        jsonDecode(jsonEncode(question.respond(choice))),
      );
      expect(Daily.arrive(persisted, tomorrow, []).prompt, ReturnPrompt.none);
      expect(persisted.answer, choice);
    }
  });
}

import 'dart:io';

import 'package:caderno/catalog.dart';
import 'package:caderno/journal.dart';
import 'package:caderno/local_book.dart';
import 'package:caderno/practice.dart';
import 'package:caderno/weekly.dart';
import 'package:flutter_test/flutter_test.dart';

import 'rehearsal.dart';

void main() {
  final catalog = Catalog.parse(
    File('android/app/src/debug/assets/internal.json').readAsStringSync(),
  );
  DateTime day(int date) => DateTime.utc(2026, 12, date);
  Practice event(String intent, int id, int date) => Practice.confirm(
    intent: intent,
    child: 'local',
    author: 'adult',
    entry: catalog.find(id)!,
    day: day(date),
    now: day(28),
  );

  test(
    'exact eight awards, repetitions on distinct dates and four separate weeks',
    () {
      final events = [event('a', 100, 1), event('b', 100, 1)];
      ProgressSummary progress() => ProgressSummary(events, WeeklyPlan.initial);
      expect(progress().awards, {Milestone.together, Milestone.chapter});
      events.add(event('c', 100, 3));
      expect(progress().awards, {
        Milestone.together,
        Milestone.chapter,
        Milestone.rhythm,
        Milestone.repeat,
      });
      events.add(event('d', 102, 4));
      expect(progress().garden.seeds, 29);
      expect(
        progress().awards,
        containsAll([Milestone.flower, Milestone.firstSteps]),
      );
      events.addAll([event('e', 103, 7), event('f', 103, 14)]);
      expect(progress().awards, isNot(contains(Milestone.roots)));
      events.add(event('g', 103, 28));
      expect(progress().awards, Milestone.values.toSet());
    },
  );

  test('Sunday confirmed Monday, raised goal, pause, moving a date and deletion persist', () async {
    final storage = FakeDevice();
    final book = LocalBook(storage);
    await book.load();
    await book.profile('Lua', '6-11');
    await book.confirm(event('sat', 100, 12));
    expect(book.offered, isTrue);
    await book.confirm(event('sun', 100, 13));
    expect(book.summary.days(day(14)), 0);
    expect(book.summary.achievedWeeks, 1);
    await book.setGoal(day(14), 1);
    await book.confirm(event('mon', 102, 14));
    expect(book.summary.achievedWeeks, 2);
    await book.setGoal(day(14), 7);
    expect(book.summary.achievedWeeks, 2);
    await book.setGoal(day(21), 0);
    await book.confirm(event('paused', 102, 21));
    expect(book.summary.days(day(21)), 1);
    expect(book.summary.achievedWeeks, 2);
    await book.setGoal(day(28), 3);
    final reread = LocalBook(storage);
    await reread.load();
    expect(reread.plan.goal(day(13)), 2);
    expect(reread.plan.goal(day(15)), 7);
    expect(reread.plan.goal(day(23)), 0);
    expect(reread.plan.goal(day(29)), 3);
    expect(
      () => reread.correct(reread.events[1], day(29), day(28)),
      throwsArgumentError,
    );
    final eventToMove = reread.events[1];
    final preview = reread.preview(eventToMove, day(14), day(28));
    expect(ProgressSummary(preview, reread.plan).achievedWeeks, 1);
    expect(reread.summary.achievedWeeks, 2);
    expect(await reread.correct(eventToMove, day(14), day(28)), Outcome.saved);
    expect(reread.summary.achievedWeeks, 1);
    expect(
      await reread.correct(reread.events[1], null, day(28)),
      Outcome.saved,
    );
    expect(
      await reread.correct(reread.events[1], null, day(28)),
      Outcome.saved,
    );
    await book.load();
    expect(book.summary.achievedWeeks, 0);
    expect(book.summary.awards, isNot(contains(Milestone.rhythm)));
    expect(book.summary.garden.practices, 2);
    expect(book.summary.garden.seeds, 26);
    expect(book.summary.garden.journeys, 1);
  });
}

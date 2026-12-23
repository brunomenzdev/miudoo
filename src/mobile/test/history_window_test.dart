import 'package:caderno/diary.dart';

import 'dart:io';

import 'package:caderno/catalog.dart';
import 'package:caderno/family_history.dart';
import 'package:caderno/history_window.dart';
import 'package:caderno/billing_pt.dart';
import 'package:caderno/practice.dart';
import 'package:caderno/weekly.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final entries = Catalog.parse(
    File('android/app/src/debug/assets/internal.json').readAsStringSync(),
  ).entries;
  final now = DateTime.utc(2026, 12, 18);
  Practice practice(String id, int item, int offset) => Practice.confirm(
    intent: id,
    child: 'local',
    author: 'adult',
    entry: entries.firstWhere((e) => e.id == item),
    day: now.subtract(Duration(days: offset)),
    now: now,
  );
  final events = [
    practice('c', 102, 0),
    practice('b', 100, 1),
    practice('a', 100, 8),
    practice('d', 104, 20),
  ];
  test('interval counts only earned deltas and keeps the original first occurrence', () {
    final week = HistoryWindow(
      events,
      WeeklyPlan.initial,
      now,
      HistorySpan.week,
    );
    expect(week.rows.length, 2);
    expect(week.seeds, 21);
    expect(week.repeats, 1);
    expect(week.journeys, 1);
    expect(week.chapters, 1);
    expect(week.days, 2);
    expect(week.awards, contains(Milestone.flower));
    expect(
      week.filter(ExperienceKind.repeat, events.first.journey).single.intent,
      'b',
    );
    final month = HistoryWindow(
      events,
      WeeklyPlan.initial,
      now,
      HistorySpan.month,
    );
    expect(month.seeds, 29);
    expect(month.filter(ExperienceKind.first, null).map((e) => e.intent), [
      'c',
      'a',
    ]);
    final all = HistoryWindow(events, WeeklyPlan.initial, now, HistorySpan.all);
    expect(all.seeds, 37);
    expect(all.filter(ExperienceKind.all, null).map((e) => e.intent), [
      'c',
      'b',
      'a',
      'd',
    ]);
  });
  testWidgets('expiry removes filters and restores every historical practice', (
    t,
  ) async {
    final Json child = {
      'events': [
        for (final e in events)
          {...e.toJson(), 'variation': false, 'mine': true},
      ],
      'goals': [],
    };
    final reading = DiaryReading();
    Future<void> display(bool extra) async {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: FamilyHistory(
                reading: reading,
                child: child,
                extra: extra,
                now: now,
                row: (e, event, first) => Text('row-${e["intent"]}'),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    await display(true);
    await t.tap(find.text(BillingPt.filter));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text(BillingPt.periods[1]));
    await t.pumpAndSettle();
    await t.tap(find.text(BillingPt.periods[1]));
    await t.pumpAndSettle();
    expect(find.text('row-d'), findsNothing);
    expect(find.text('row-c'), findsOneWidget);
    await display(false);
    expect(find.text(BillingPt.summary), findsNothing);
    expect(find.text('row-d'), findsOneWidget);
  });
}

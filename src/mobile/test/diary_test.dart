import 'dart:io';

import 'package:caderno/billing_pt.dart';
import 'package:caderno/catalog.dart';
import 'package:caderno/diary.dart';
import 'package:caderno/explore_art.dart';
import 'package:caderno/family_history.dart';
import 'package:caderno/history_view.dart';
import 'package:caderno/history_window.dart';
import 'package:caderno/local_book.dart';
import 'package:caderno/local_pt.dart';
import 'package:caderno/main.dart' show notebookTheme;
import 'package:caderno/practice.dart';
import 'package:caderno/routine_scene.dart';
import 'package:caderno/weekly.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'rehearsal.dart';

class _Book extends LocalBook {
  _Book(this.events) : super(FakeDevice());
  @override
  final List<Practice> events;
}

void main() {
  final catalog = Catalog.parse(
    File('android/app/src/debug/assets/internal.json').readAsStringSync(),
  );
  final today = DateTime.utc(2026, 1, 2);
  Practice practice(
    String intent,
    int days, {
    int id = 100,
    int hour = 1,
    bool variation = false,
  }) => Practice.confirm(
    intent: intent,
    child: 'local',
    author: 'adult',
    entry: catalog.find(id)!,
    day: today.subtract(Duration(days: days)),
    now: today.add(Duration(hours: hour)),
    variation: variation,
  );
  final events = [
    practice('b', 0),
    practice('c', 0, hour: 2),
    practice('a', 0, variation: true),
    practice('earlier', 1),
    practice('old', 3, id: 101),
  ];
  Future<void> show(
    WidgetTester t,
    List<Practice> rows, {
    double width = 390,
    double scale = 1,
    DiaryReading? reading,
    bool available = true,
  }) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(width, 820);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        theme: notebookTheme(),
        home: MediaQuery(
          data: MediaQueryData.fromView(t.view).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: true,
          ),
          child: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: HistoryView(
                book: _Book(rows),
                reading: reading ?? DiaryReading(),
                now: () => today,
                entries: available ? catalog.entries : [],
                open: (_) {},
                correct: (_, _) {},
                assess: (_, _) {},
                explore: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  test('civil dates, time and intent decide first even across editions and corrections', () {
    final prior = Practice.decode({...events[3].toJson(), 'version': 7});
    HistoryWindow window(List<Practice> rows) =>
        HistoryWindow(rows, WeeklyPlan.initial, today, HistorySpan.all);
    final all = window([...events.take(3), prior, events.last]);
    expect(all.filter(ExperienceKind.all, null).map((e) => e.intent), [
      'c',
      'b',
      'a',
      'earlier',
      'old',
    ]);
    expect(all.first, {'earlier', 'old'});
    expect(window(events.take(3).toList()).first, {'a'});
    expect(
      window([
        events.first.onDay(today.subtract(const Duration(days: 4)), today),
        prior,
      ]).first,
      {'b'},
    );
    expect(LocalPt.diaryDay(events.last.day, today), '30 de dezembro de 2025');
  });
  testWidgets(
    'empty, grouped dates and historical titles with unavailable or changed content',
    (t) async {
      await show(t, []);
      expect(find.text(LocalPt.diaryStart), findsOneWidget);
      final prior = Practice.decode({
        ...events.first.toJson(),
        'version': 7,
        'title': 'Memória original',
      });
      await show(t, [prior, ...events.skip(1)]);
      expect(find.text(LocalPt.today), findsOneWidget);
      expect(find.text(LocalPt.yesterday), findsOneWidget);
      expect(find.text('30 de dezembro de 2025'), findsOneWidget);
      expect(find.textContaining('Variação'), findsOneWidget);
      expect(find.textContaining(LocalPt.repeated), findsNWidgets(3));
      expect(find.text(LocalPt.firstTime), findsNWidgets(2));
      final row = find.ancestor(
        of: find.text('Memória original'),
        matching: find.byType(DiaryEntry),
      );
      expect(
        t
            .widget<ExploreIllustration>(
              find.descendant(
                of: row,
                matching: find.byType(ExploreIllustration),
              ),
            )
            .scene,
        RoutineScene.book,
      );
      await show(t, [prior], available: false);
      await t.ensureVisible(find.text('Memória original'));
      await t.pumpAndSettle();
      await t.tap(find.text('Memória original'));
      await t.pump();
      expect(find.text(LocalPt.diaryUnavailable), findsOneWidget);
      expect(find.text(LocalPt.reviewActivity), findsNothing);
    },
  );
  for (final width in [320.0, 360.0, 390.0, 430.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'diary expansion, semantics and reduced motion at $width × $scale',
        (t) async {
          await show(t, [events.first], width: width, scale: scale);
          expect(find.text(LocalPt.remove), findsNothing);
          final row = find.text(events.first.title!);
          await t.ensureVisible(row);
          await t.pumpAndSettle();
          await t.tap(row);
          await t.pump();
          expect(find.text(LocalPt.reviewActivity), findsOneWidget);
          expect(t.getSemantics(row).flagsCollection.isExpanded.name, 'isTrue');
          await t.ensureVisible(find.text(LocalPt.remove));
          await t.pumpAndSettle();
          expect(
            t
                .getSize(
                  find.ancestor(
                    of: find.text(LocalPt.remove),
                    matching: find.byWidgetPredicate((w) => w is TextButton),
                  ),
                )
                .height,
            greaterThanOrEqualTo(48),
          );
          expect(t.takeException(), isNull);
        },
      );
    }
  }
  testWidgets(
    'hundreds of experiences build in batches with no duplicated day headings',
    (t) async {
      await show(t, [for (int i = 0; i < 304; i++) practice('id$i', 0)]);
      expect(find.byType(DiaryEntry), findsNWidgets(24));
      expect(find.text('304'), findsOneWidget);
      await t.ensureVisible(find.text(LocalPt.older));
      await t.pumpAndSettle();
      await t.tap(find.text(LocalPt.older));
      await t.pumpAndSettle();
      expect(find.byType(DiaryEntry), findsNWidgets(48));
      expect(find.text(LocalPt.today), findsOneWidget);
      expect(find.text(LocalPt.firstTime), findsNothing);
    },
  );
  testWidgets(
    'empty filter selection can be cleared without losing historical authorship',
    (t) async {
      final reading = DiaryReading()..kind = ExperienceKind.repeat;
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: FamilyHistory(
                reading: reading,
                child: {
                  'events': [
                    {
                      ...events.first.toJson(),
                      'variation': false,
                      'mine': false,
                      'author': 'Sol',
                    },
                  ],
                  'goals': [],
                },
                extra: true,
                now: today,
                row: (raw, event, first) => DiaryEntry(
                  event: event,
                  first: first,
                  item: null,
                  reading: reading,
                  assessment: null,
                  read: null,
                  author: raw['author'],
                  assess: null,
                  correct: null,
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.text(BillingPt.empty), findsOneWidget);
      expect(find.text(LocalPt.diaryStart), findsNothing);
      await t.ensureVisible(find.text(LocalPt.clearFilters));
      await t.pumpAndSettle();
      await t.tap(find.text(LocalPt.clearFilters));
      await t.pumpAndSettle();
      final author = find.text(LocalPt.recordedBy('Sol'));
      await t.ensureVisible(author);
      await t.pumpAndSettle();
      await t.tap(author);
      await t.pumpAndSettle();
      expect(find.text(LocalPt.diaryUnavailable), findsOneWidget);
      expect(find.text(LocalPt.remove), findsNothing);
      expect(find.text(LocalPt.evaluate), findsNothing);
    },
  );
}

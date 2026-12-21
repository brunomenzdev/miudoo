import 'dart:io';

import 'package:caderno/daily.dart';
import 'package:caderno/family_pt.dart';
import 'package:caderno/distribution.dart';
import 'package:caderno/local_book.dart';
import 'package:caderno/local_notebook.dart';
import 'package:caderno/local_pt.dart';
import 'package:caderno/routine_art.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'rehearsal.dart';

void main() {
  final raw = File('android/app/src/debug/assets/internal.json')
      .readAsStringSync();
  testWidgets(
    'adjustment, overnight confirmation, private answers and long absence',
    (t) async {
      final storage = FakeDevice(), cache = FakeDevice();
      var now = DateTime.utc(2026, 12, 1, 22);
      var book = LocalBook(storage);
      await book.load();
      await book.profile('Lua', '6-11');
      Future<void> launch() async {
        book = LocalBook(storage);
        await t.pumpWidget(
          MaterialApp(
            home: LocalNotebook(
              key: UniqueKey(),
              book: book,
              feed: Distribution(
                internal: true,
                cache: cache,
                seed: () async => raw,
                source: () async => null,
                clock: () => now,
                validateOnline: () async => (raw: raw, verified: now),
              ),
              legacy: const SizedBox(),
            ),
          ),
        );
        await t.pumpAndSettle();
      }

      Future<void> tap(String title) async {
        final target = find.text(title).first;
        await t.ensureVisible(target);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pumpAndSettle();
      }

      await launch();
      expect(book.visit!.shown, 100);
      expect(find.text(LocalPt.notice), findsNothing);
      expect(find.text(LocalPt.directRecord), findsNothing);
      expect(find.text(LocalPt.deferred), findsNothing);
      expect(find.text(LocalPt.whyNow), findsNothing);
      await t.tap(find.byTooltip(LocalPt.actions));
      await t.pumpAndSettle();
      await tap(LocalPt.deferred);
      expect(find.text(LocalPt.read), findsNothing);
      expect(book.events, isEmpty);
      await tap(LocalPt.previous);
      expect(book.visit!.shown, 100);
      storage.unavailable = true;
      await tap(LocalPt.swap);
      expect(find.text(LocalPt.error), findsOneWidget);
      storage.unavailable = false;
      await tap(LocalPt.retry);
      expect(book.visit!.shown, 101);
      expect(book.events, isEmpty);
      await t.tap(find.byTooltip(LocalPt.actions));
      await t.pumpAndSettle();
      await tap(LocalPt.previous);
      expect(book.visit!.shown, 100);
      expect(find.text(FamilyPt.accountOffer), findsNothing);
      await tap(LocalPt.swap);
      expect(book.visit!.shown, 101);
      expect(find.text(LocalPt.adjust), findsNothing);
      await t.tap(find.byTooltip(LocalPt.actions));
      await t.pumpAndSettle();
      await tap(LocalPt.adjust);
      await tap(LocalPt.justMinute);
      expect(book.visit!.shown, 102);
      expect(book.preferences.minutes, 0);
      await launch();
      expect(book.visit!.shown, 102);
      await t.tap(find.byTooltip(LocalPt.actions));
      await t.pumpAndSettle();
      await tap(LocalPt.previous);
      expect(book.visit!.shown, 101);
      now = now.add(const Duration(hours: 3));
      await launch();
      expect(find.text(LocalPt.didIt), findsOneWidget);
      await tap(LocalPt.didIt);
      expect(book.events.single.activity, 101);
      expect(find.text(FamilyPt.accountOffer), findsNothing);
      expect(book.events.single.day, DateTime.utc(2026, 12, 1));
      await launch();
      expect(find.text(LocalPt.didIt), findsNothing);
      await tap(LocalPt.profile);
      expect(find.text(FamilyPt.accountOffer), findsOneWidget);
      await tap(FamilyPt.localOnly);
      await launch();
      expect(find.text(FamilyPt.accountOffer), findsNothing);
      await tap(LocalPt.profile);
      expect(find.text(FamilyPt.accountOffer), findsNothing);
      expect(find.text(FamilyPt.title), findsOneWidget);
      final seeds = book.summary.garden.seeds;
      await tap(LocalPt.journey);
      await tap(LocalPt.history);
      await tap(LocalPt.evaluate);
      expect(find.text(LocalPt.visibility), findsOneWidget);
      await tap('5');
      await tap('Muito difícil');
      await tap(LocalPt.unknown);
      await tap(LocalPt.saveAssessment);
      await launch();
      final answer = book.ratings.values.single;
      expect(answer.leading, 5);
      expect(answer.shared, {'score': 5, 'participation': 6});
      await tap(LocalPt.journey);
      await tap(LocalPt.history);
      await tap(LocalPt.editAssessment);
      await tap(LocalPt.removeAssessment);
      await launch();
      expect(book.ratings, isEmpty);
      expect(book.summary.garden.seeds, seeds);
      expect(book.events, hasLength(1));
      now = now.add(const Duration(days: 1));
      await launch();
      await tap(LocalPt.didNot);
      expect(book.visit!.answer, ReturnAnswer.declined);
      await launch();
      expect(find.text(LocalPt.didIt), findsNothing);
      now = now.add(const Duration(days: 7));
      await launch();
      expect(find.text(LocalPt.planning), findsOneWidget);
      expect(
        t.widget<RoutineArt>(find.byType(RoutineArt)).scene,
        RoutineScene.book,
      );
      expect(find.text(LocalPt.review), findsOneWidget);
      expect(find.text(LocalPt.replan), findsOneWidget);
      await tap(LocalPt.proceed);
      await launch();
      expect(find.text(LocalPt.planning), findsNothing);
      expect(book.events, hasLength(1));
      await t.pumpWidget(const SizedBox());
    },
  );
}

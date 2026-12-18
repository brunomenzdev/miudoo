import 'dart:io';

import 'package:caderno/distribution.dart';
import 'package:caderno/local_book.dart';
import 'package:caderno/local_notebook.dart';
import 'package:caderno/local_pt.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'rehearsal.dart';

void main() {
  final raw = File('android/app/src/debug/assets/internal.json')
      .readAsStringSync();
  testWidgets(
    '29 seeds through UI, paused goal, restart and preview before removal',
    (t) async {
      final storage = FakeDevice(), cache = FakeDevice();
      var book = LocalBook(storage);
      await book.load();
      await book.profile('Lua', '6-11');
      var now = DateTime.utc(2026, 12, 15);
      Future<void> launch() async {
        book = LocalBook(storage);
        await t.pumpWidget(
          MaterialApp(
            home: LocalNotebook(
              key: UniqueKey(),
              book: book,
              feed: Distribution(
                cache: cache,
                internal: true,
                seed: () async => raw,
                source: () async => null,
                clock: () => now,
              ),
              legacy: const SizedBox(),
            ),
          ),
        );
        await t.pumpAndSettle();
      }

      Future<void> tap(String text) async {
        final target = find.text(text).first;
        await t.ensureVisible(target);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pumpAndSettle();
      }

      Future<void> repeat() async {
        await tap(LocalPt.back);
        await tap(LocalPt.explore);
        await tap('Olá');
        await tap(LocalPt.confirm);
      }

      await launch();
      await tap(LocalPt.read);
      await tap(LocalPt.confirm);
      expect(find.text('Sementes: 8 · Práticas: 1'), findsOneWidget);
      await tap(LocalPt.skipGoal);
      await repeat();
      expect(find.text('Sementes: 8 · Práticas: 2'), findsOneWidget);
      expect(find.text(LocalPt.skipGoal), findsNothing);
      now = DateTime.utc(2026, 12, 17);
      await repeat();
      expect(find.text('Sementes: 11 · Práticas: 3'), findsOneWidget);
      expect(find.textContaining('No nosso ritmo'), findsOneWidget);
      now = DateTime.utc(2026, 12, 18);
      await tap(LocalPt.back);
      expect(find.text(LocalPt.didIt), findsOneWidget);
      await tap(LocalPt.skip);
      expect(book.events, hasLength(3));
      await tap(LocalPt.read);
      await tap(LocalPt.confirm);
      expect(find.text('Sementes: 29 · Práticas: 4'), findsOneWidget);
      expect(find.textContaining('Repetições: 2'), findsOneWidget);
      await tap(LocalPt.editGoal);
      await tap(LocalPt.pauseGoal);
      await launch();
      await tap(LocalPt.garden);
      expect(find.textContaining(LocalPt.paused), findsOneWidget);
      await tap(LocalPt.back);
      await tap(LocalPt.history);
      await tap(LocalPt.remove);
      expect(find.textContaining('Depois · Sementes: 11'), findsOneWidget);
      await tap(LocalPt.cancel);
      expect(book.events, hasLength(4));
      await tap(LocalPt.remove);
      await tap(LocalPt.confirmRemoval);
      expect(find.text('Sementes: 11 · Práticas: 3'), findsOneWidget);
      await launch();
      expect(book.events, hasLength(3));
      await t.pumpWidget(const SizedBox());
    },
  );
}

import 'dart:io';

import 'package:caderno/catalog.dart';
import 'package:caderno/distribution.dart';
import 'package:caderno/local_book.dart';
import 'package:caderno/local_notebook.dart';
import 'package:caderno/local_pt.dart';
import 'package:caderno/preferences.dart';
import 'package:caderno/pt.dart' as pt;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'rehearsal.dart';

void main() {
  final now = DateTime.utc(2026, 12, 17);
  final raw = File('android/app/src/debug/assets/internal.json')
      .readAsStringSync();

  test('birth month boundaries without a presumed day', () {
    for (final invalid in [
      '00/2026',
      '13/2026',
      '01/2027',
      '01/0000',
      '01/02/2026',
      '',
    ]) {
      expect(() => BirthMonth.parse(invalid, now), throwsFormatException);
    }
    for (final entry in {
      '12/2026': outside,
      '07/2026': outside,
      '06/2026': '6-11',
      '12/2025': '12-23',
      '12/2024': '24-35',
      '12/2023': '36-47',
      '12/2022': outside,
    }.entries) {
      expect(BirthMonth.parse(entry.key, now).phase(now), entry.value);
    }
  });

  testWidgets(
    'interrupted draft and birth refusal preserve optional settings until confirmed clear',
    (t) async {
      final storage = FakeDevice(), cache = FakeDevice();
      var book = LocalBook(storage);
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
              ),
              legacy: const SizedBox(),
            ),
          ),
        );
        await t.pumpAndSettle();
      }

      Future<void> tap(String title) async {
        final target = find.text(title).last;
        await t.ensureVisible(target);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pumpAndSettle();
      }

      await launch();
      await t.enterText(find.byType(TextField), 'Lua');
      await tap(LocalPt.band('6-11'));
      await launch();
      expect(book.ready, isFalse);
      expect(find.text('Lua'), findsOneWidget);
      expect(book.phase, '6-11');
      await tap(LocalPt.birth);
      await t.enterText(find.byType(TextField).last, '01/2027');
      await tap(LocalPt.save);
      expect(find.text(LocalPt.invalidBirth), findsOneWidget);
      await t.enterText(find.byType(TextField).last, '12/2026');
      await tap(LocalPt.more);
      await tap(LocalPt.limit(10));
      await tap(pt.supports[1]);
      await tap(LocalPt.save);
      expect(find.text(LocalPt.uncovered), findsOneWidget);
      expect(find.text(LocalPt.read), findsNothing);
      await tap(LocalPt.explore);
      await tap(LocalPt.band('12-23'));
      expect(find.text(LocalPt.visit), findsOneWidget);
      await tap(LocalPt.back);
      await tap(LocalPt.settings);
      await tap(LocalPt.removeBirth);
      await tap(LocalPt.band('24-35'));
      await tap(LocalPt.save);
      await launch();
      expect(book.preferences.birth, isNull);
      expect(book.preferences.minutes, 10);
      expect(book.preferences.support, Support.steps);
      expect(storage.raw, isNot(contains('12/2026')));
      await tap(LocalPt.read);
      expect(find.text(pt.Pt.pause), findsOneWidget);
      await tap(LocalPt.confirm);
      await tap(LocalPt.back);
      await tap(LocalPt.settings);
      await tap(LocalPt.band('36-47'));
      await tap(LocalPt.save);
      expect(book.events, hasLength(1));
      await tap(LocalPt.settings);
      await tap(LocalPt.clear);
      await tap(LocalPt.cancel);
      expect(book.events, hasLength(1));
      await tap(LocalPt.clear);
      await tap(LocalPt.clear);
      await launch();
      expect(book.name, isEmpty);
      expect(book.events, isEmpty);
      expect(storage.raw, isNot(contains('Lua')));
      await t.pumpWidget(const SizedBox());
    },
  );
}

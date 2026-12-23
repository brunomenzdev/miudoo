import 'dart:io';

import 'package:caderno/catalog.dart';
import 'package:caderno/distribution.dart';
import 'package:caderno/local_book.dart';
import 'package:caderno/local_notebook.dart';
import 'package:caderno/local_pt.dart';
import 'package:caderno/routine_art.dart';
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

  test('legacy profiles and new levels survive storage and month changes', () {
    const legacy = Preferences(support: Support.expressions, minutes: 10);
    expect(Preferences.decode(legacy.toJson()).toJson(), legacy.toJson());
    for (final level in EnglishLevel.values) {
      final p = Preferences(
        birth: BirthMonth.parse('01/2026', now),
        automatic: true,
        level: level,
        minutes: 75,
      );
      final saved = Preferences.decode(p.pause(100, true).toJson());
      expect(saved.level, level);
      expect(saved.phase('', now), '6-11');
      expect(saved.phase('', DateTime.utc(2027, 1)), '12-23');
      expect(saved.personal.containsKey('level'), isFalse);
      expect(saved.personal.containsKey('birth'), isFalse);
      expect(
        Preferences.shared({'options': saved.personal}).support,
        p.support,
      );
    }
    expect(
      () => Preferences.decode({...legacy.toJson(), 'minutes': -1}),
      throwsFormatException,
    );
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
      await tap(LocalPt.begin);
      await t.enterText(find.byType(TextField), 'Lua');
      await tap(LocalPt.next);
      await tap(LocalPt.next);
      expect(find.text(LocalPt.invalidBirth), findsOneWidget);
      await tap(LocalPt.month);
      await tap(LocalPt.months[0]);
      await tap(LocalPt.year);
      await tap('2026');
      await launch();
      expect(book.ready, isFalse);
      expect(find.text('Lua'), findsOneWidget);
      expect(book.phase, '6-11');
      await tap(LocalPt.next);
      expect(find.text('Mês · Janeiro'), findsOneWidget);
      await tap('Mês · Janeiro');
      await t.scrollUntilVisible(
        find.text('Dezembro'),
        200,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .last,
      );
      await tap('Dezembro');
      await tap(LocalPt.next);
      await tap(LocalPt.custom);
      await t.enterText(find.byType(TextField), '0');
      await tap(LocalPt.next);
      expect(find.text(LocalPt.invalidMinutes), findsOneWidget);
      await t.enterText(find.byType(TextField), '47');
      await tap(LocalPt.next);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text('47'), findsOneWidget);
      await tap(LocalPt.next);
      storage.unavailable = true;
      await tap(LocalPt.levels[1]);
      expect(find.text(LocalPt.draftError), findsOneWidget);
      storage.unavailable = false;
      await tap(LocalPt.next);
      await tap(LocalPt.finish);
      expect(find.text(LocalPt.uncovered), findsOneWidget);
      expect(find.text(LocalPt.read), findsNothing);
      await tap(LocalPt.explore);
      await tap(LocalPt.band('12-23'));
      expect(find.text(LocalPt.visit), findsOneWidget);
      await tap(LocalPt.back);
      await tap(LocalPt.profile);
      await tap(LocalPt.editProfile);
      await tap(LocalPt.removeBirth);
      await tap(LocalPt.band('24-35'));
      await tap(LocalPt.save);
      await launch();
      expect(book.preferences.birth, isNull);
      expect(book.preferences.minutes, 47);
      expect(book.preferences.level, EnglishLevel.basic);
      expect(book.preferences.support, Support.steps);
      expect(storage.raw, isNot(contains('12/2026')));
      await tap(LocalPt.read);
      expect(find.text(pt.Pt.pause), findsOneWidget);
      await tap(LocalPt.alreadyDone);
      await tap(LocalPt.today);
      await tap(LocalPt.confirm);
      await tap(LocalPt.back);
      await tap(LocalPt.profile);
      await tap(LocalPt.editProfile);
      await tap(LocalPt.band('36-47'));
      await tap(LocalPt.save);
      expect(book.events, hasLength(1));
      expect(find.text(LocalPt.experience), findsOneWidget);
      await tap(LocalPt.clear);
      await tap(LocalPt.cancel);
      expect(book.events, hasLength(1));
      await tap(LocalPt.clear);
      await tap(LocalPt.clear);
      await launch();
      expect(book.name, isEmpty);
      expect(book.events, isEmpty);
      expect(storage.raw, isNot(contains('Lua')));
      await tap(LocalPt.begin);
      await t.enterText(find.byType(TextField), 'Sol');
      await tap(LocalPt.next);
      await tap(LocalPt.skipBirth);
      await tap(LocalPt.any);
      await tap(LocalPt.next);
      await tap(LocalPt.levels.last);
      await tap(LocalPt.next);
      await tap(LocalPt.finish);
      expect(book.preferences.birth, isNull);
      expect(book.preferences.minutes, 0);
      expect(find.text(LocalPt.noAge), findsOneWidget);
      expect(
        t.widget<RoutineArt>(find.byType(RoutineArt)).scene,
        RoutineScene.book,
      );
      expect(find.text(LocalPt.read), findsNothing);
      await tap(LocalPt.profile);
      await tap(LocalPt.editProfile);
      await tap(LocalPt.band('6-11'));
      await tap(LocalPt.save);
      await tap(LocalPt.today);
      await tap(LocalPt.read);
      expect(find.text(pt.supports.first), findsNothing);
      expect(find.text(LocalPt.translation), findsOneWidget);
      await tap(LocalPt.translation);
      expect(find.byType(ExpansionTile), findsNWidgets(2));
      expect(find.widgetWithText(ExpansionTile, pt.Pt.why), findsOneWidget);
      expect(
        find.widgetWithText(ExpansionTile, LocalPt.options),
        findsOneWidget,
      );
      await t.pumpWidget(const SizedBox());
    },
  );
}

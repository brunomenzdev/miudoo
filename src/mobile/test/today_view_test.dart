import 'dart:io';

import 'package:caderno/catalog.dart';
import 'package:caderno/local_pt.dart';
import 'package:caderno/main.dart' show notebookTheme;
import 'package:caderno/practice.dart';
import 'package:caderno/routine_art.dart';
import 'package:caderno/today_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final entries = Catalog.parse(
    File('android/app/src/debug/assets/internal.json').readAsStringSync(),
  ).entries;
  testWidgets(
    'all catalog routines have art, including fallbacks for new content',
    (t) async {
      for (final entry in entries) {
        expect(
          RoutineScene.forRoutine(entry.routine),
          isNot(RoutineScene.book),
        );
      }
      expect(RoutineScene.forRoutine(' CHEGADA '), RoutineScene.arrival);
      expect(RoutineScene.forRoutine('Despedida'), RoutineScene.farewell);
      expect(RoutineScene.forRoutine('Brincadeiras'), RoutineScene.play);
      expect(RoutineScene.forRoutine('Dormir'), RoutineScene.night);
      expect(RoutineScene.forRoutine('Ao comer'), RoutineScene.meal);
      expect(RoutineScene.forRoutine('No banho'), RoutineScene.bath);
      expect(RoutineScene.forRoutine('Banho'), RoutineScene.bath);
      expect(RoutineScene.forRoutine('Alimentação'), RoutineScene.meal);
      expect(RoutineScene.forRoutine('Passeios'), RoutineScene.walk);
      expect(RoutineScene.forRoutine('Nova rotina'), RoutineScene.book);
      for (final scene in RoutineScene.values) {
        await t.pumpWidget(
          MaterialApp(
            home: Center(
              child: SizedBox(
                width: 280,
                child: RoutineArt(scene, key: ValueKey(scene)),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      }
    },
  );
  testWidgets('wide prints on paper with motion disabled', (t) async {
    const prints = Key('prints');
    await t.pumpWidget(
      const MaterialApp(
        home: Center(
          child: RepaintBoundary(
            key: prints,
            child: MediaQuery(
              data: MediaQueryData(disableAnimations: true),
              child: SizedBox(
                width: 680,
                child: Wrap(
                  children: [
                    SizedBox(
                      width: 340,
                      child: RoutineArt(RoutineScene.arrival),
                    ),
                    SizedBox(
                      width: 340,
                      child: RoutineArt(RoutineScene.farewell),
                    ),
                    SizedBox(width: 340, child: RoutineArt(RoutineScene.play)),
                    SizedBox(width: 340, child: RoutineArt(RoutineScene.book)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await expectLater(
      find.byKey(prints),
      matchesGoldenFile('goldens/routine-prints.png'),
    );
  });
  testWidgets('wave settles once and reduced motion ends it immediately', (
    t,
  ) async {
    Future<void> show(bool still) => t.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: still),
          child: const Center(child: RoutineArt(RoutineScene.farewell)),
        ),
      ),
    );
    await show(false);
    await t.pump(const Duration(milliseconds: 650));
    expect(t.hasRunningAnimations, isTrue);
    await t.pump(const Duration(milliseconds: 610));
    expect(t.hasRunningAnimations, isFalse);
    await show(false);
    expect(t.hasRunningAnimations, isFalse);
    await t.pumpWidget(const SizedBox());
    await show(false);
    await t.pump(const Duration(milliseconds: 300));
    await show(true);
    await t.pump();
    expect(t.hasRunningAnimations, isFalse);
  });
  testWidgets(
    'cards keep their icon and title at narrow widths and large text',
    (t) async {
      addTearDown(t.view.reset);
      t.view.devicePixelRatio = 1;
      final extended = Catalog.parse(
        File('android/app/src/debug/assets/internal.json')
            .readAsStringSync()
            .replaceFirst(
              '"Olá"',
              '"Um título bem mais longo para uma experiência em família"',
            ),
      ).entries.first;
      for (final width in [320.0, 360.0, 390.0, 430.0]) {
        t.view.physicalSize = Size(width, 760);
        for (final scale in [1.0, 2.0]) {
          for (final entry in [
            extended,
            for (final name in ['Chegada', 'Despedida', 'Brincadeira'])
              entries.firstWhere((e) => e.routine == name),
          ]) {
            await t.pumpWidget(
              MaterialApp(
                theme: notebookTheme(),
                home: MediaQuery(
                  data: MediaQueryData.fromView(t.view).copyWith(
                    disableAnimations: true,
                    textScaler: TextScaler.linear(scale),
                  ),
                  child: Scaffold(
                    body: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: ActivityCard(
                        entry: entry,
                        start: () {},
                        swap: () {},
                        options: () {},
                      ),
                    ),
                  ),
                ),
              ),
            );
            expect(
              t.takeException(),
              isNull,
              reason: '$width @ $scale ${entry.routine}',
            );
            expect(find.text(entry.name), findsOneWidget);
            expect(find.text(LocalPt.preview(entry.en)), findsOneWidget);
            final scene = RoutineScene.forRoutine(entry.routine);
            expect(t.widget<RoutineArt>(find.byType(RoutineArt)).scene, scene);
            expect(find.byIcon(scene.icon), findsOneWidget);
          }
        }
      }
    },
  );
  testWidgets(
    'rebuilds keep the current page and motion changes interrupt a turn',
    (t) async {
      var swaps = 0;
      Future<void> show(Entry item, {bool still = false}) => t.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: still),
            child: Scaffold(
              body: SingleChildScrollView(
                child: ActivityCard(
                  entry: item,
                  start: () {},
                  options: () {},
                  swap: () => swaps++,
                ),
              ),
            ),
          ),
        ),
      );
      final first = entries.first, second = entries[1];
      await show(first);
      await t.pumpAndSettle();
      await show(first);
      expect(t.hasRunningAnimations, isFalse);
      await t.ensureVisible(find.text(LocalPt.swap));
      await t.tap(find.text(LocalPt.swap));
      await show(second);
      await t.pump(const Duration(milliseconds: 90));
      expect(find.byType(RoutineArt), findsNWidgets(2));
      await show(second, still: true);
      await t.pump();
      expect(find.byType(RoutineArt), findsOneWidget);
      expect(find.text(LocalPt.preview(first.en)), findsNothing);
      expect(find.text(LocalPt.preview(second.en)), findsOneWidget);
      await t.ensureVisible(find.text(LocalPt.swap));
      await t.tap(find.text(LocalPt.swap));
      await show(first, still: true);
      expect(swaps, 2);
      expect(find.byType(RoutineArt), findsOneWidget);
      expect(find.text(LocalPt.preview(first.en)), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('empty garden link is accessible and opens once', (t) async {
    int visits = 0;
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProgressPreview(
            events: const [],
            today: DateTime.utc(2026, 12, 17),
            open: () => visits++,
          ),
        ),
      ),
    );
    expect(find.text(LocalPt.discoveries), findsOneWidget);
    expect(find.byIcon(Icons.eco), findsNothing);
    await t.tap(find.text(LocalPt.firstSeed));
    expect(visits, 1);
  });
  testWidgets('confirmed repeats mark one civil day, no empty streaks', (
    t,
  ) async {
    final day = DateTime.utc(2026, 12, 19);
    final events = [
      for (int i = 0; i < 2; i++)
        Practice.confirm(
          intent: 'test$i',
          child: 'local',
          author: 'adult',
          entry: entries.first,
          day: day,
          now: day,
        ),
    ];
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProgressPreview(events: events, today: day, open: () {}),
        ),
      ),
    );
    expect(find.byIcon(Icons.eco), findsOneWidget);
    expect(find.bySemanticsLabel(LocalPt.dayLabel(day, true)), findsOneWidget);
    expect(find.text(LocalPt.savedToday), findsOneWidget);
  });
  testWidgets(
    'reduced motion shows card immediately and keyboard opens its actions',
    (t) async {
      final calls = <String>[];
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 600);
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MaterialApp(
          theme: notebookTheme(),
          home: MediaQuery(
            data: MediaQueryData.fromView(t.view)
                .copyWith(disableAnimations: true),
            child: Scaffold(
              body: SingleChildScrollView(
                child: ActivityCard(
                  entry: entries.first,
                  start: () => calls.add('start'),
                  swap: () => calls.add('swap'),
                  options: () => calls.add('options'),
                ),
              ),
            ),
          ),
        ),
      );
      expect(
        t
            .widget<TweenAnimationBuilder<double>>(
              find.byType(TweenAnimationBuilder<double>),
            )
            .duration,
        Duration.zero,
      );
      expect(find.text(LocalPt.read), findsOneWidget);
      expect(find.text(LocalPt.whyNow), findsNothing);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(calls, ['options']);
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(t, meetsGuideline(textContrastGuideline));
    },
  );
}

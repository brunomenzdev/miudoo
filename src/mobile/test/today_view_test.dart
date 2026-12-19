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
          isNot(RoutineScene.garden),
        );
      }
      expect(RoutineScene.forRoutine('Banho'), RoutineScene.bath);
      expect(RoutineScene.forRoutine('Alimentação'), RoutineScene.meal);
      expect(RoutineScene.forRoutine('Passeios'), RoutineScene.walk);
      expect(RoutineScene.forRoutine('Nova rotina'), RoutineScene.garden);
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

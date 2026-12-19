import 'dart:io';

import 'package:caderno/catalog.dart';
import 'package:caderno/garden_scene.dart';
import 'package:caderno/garden_view.dart';
import 'package:caderno/local_pt.dart';
import 'package:caderno/main.dart' show notebookTheme;
import 'package:caderno/practice.dart';
import 'package:caderno/weekly.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final catalog = Catalog.parse(
    File('android/app/src/debug/assets/internal.json').readAsStringSync(),
  );
  final now = DateTime.utc(2026, 12, 20);
  final events = [
    for (final (i, id) in [
      100,
      102,
      104,
      106,
      108,
      110,
      112,
      114,
      116,
      118,
      120,
      122,
    ].indexed)
      Practice.confirm(
        intent: 'event-$i',
        child: 'local',
        author: 'adult',
        entry: catalog.find(id)!,
        day: i.isEven ? now : now.subtract(const Duration(days: 6)),
        now: now,
      ),
  ];
  const scene = Key('garden');
  Future<void> show(
    WidgetTester t,
    List<Practice> history, {
    bool still = true,
    bool saved = false,
    double width = 390,
    double scale = 1,
    bool admin = true,
    WeeklyPlan plan = WeeklyPlan.initial,
  }) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(width, 844);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        theme: notebookTheme(),
        home: MediaQuery(
          data: MediaQueryData.fromView(t.view).copyWith(
            disableAnimations: still,
            textScaler: TextScaler.linear(scale),
          ),
          child: Scaffold(
            body: SingleChildScrollView(
              child: GardenView(
                key: scene,
                events: history,
                plan: plan,
                now: now,
                saved: saved,
                offer: false,
                earned: const {},
                changeGoal: admin ? (_) {} : null,
                dismiss: () {},
                profile: 'Lua · 6–11 meses',
                back: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await t.pump();
  }

  for (final still in [false, true]) {
    testWidgets('garden illustration, reduced motion $still', (t) async {
      await show(t, events, still: still);
      await t.pump(const Duration(milliseconds: 1750));
      final art = find.descendant(
        of: find.byType(GardenScene),
        matching: find.byType(RepaintBoundary),
      );
      await expectLater(
        art,
        matchesGoldenFile('goldens/garden-${still ? "still" : "motion"}.png'),
      );
      expect(
        find.bySemanticsLabel(
          LocalPt.gardenDescription(Garden(events, 'local')),
        ),
        findsOneWidget,
      );
      expect(find.text('2 de 2 dias'), findsOneWidget);
      expect(find.bySemanticsLabel(LocalPt.achieved), findsOneWidget);
      expect(find.bySemanticsLabel('Domingo, com prática'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Segunda-feira, com prática'),
        findsOneWidget,
      );
      expect(find.text(LocalPt.newFlower), findsNothing);
      if (still) {
        expect(t.binding.hasScheduledFrame, isFalse);
        await expectLater(t, meetsGuideline(androidTapTargetGuideline));
        await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(t, meetsGuideline(textContrastGuideline));
      }
    });
  }

  for (final width in [320.0, 390.0]) {
    testWidgets('large text, read-only details at $width', (t) async {
      await show(t, [events.first], scale: 2, width: width, admin: false);
      expect(find.text('1 de 2 dias'), findsOneWidget);
      expect(find.text(LocalPt.editGoal), findsNothing);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      expect(FocusManager.instance.primaryFocus?.context, isNotNull);
      final link = find.text(LocalPt.gardenDetails);
      await t.ensureVisible(link);
      await t.tap(link);
      await t.pumpAndSettle();
      expect(find.textContaining('Atividades diferentes: 1'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('empty garden and paused target', (t) async {
    await show(t, [], plan: WeeklyPlan.initial.update(now, 0, 0), width: 320);
    expect(find.text(LocalPt.waitingSeed), findsOneWidget);
    expect(find.textContaining(LocalPt.paused), findsOneWidget);
    expect(find.text(LocalPt.newLeaf), findsNothing);
  });
  testWidgets('same-day repeat grows a leaf without a second bloom', (t) async {
    final repeat = Practice.confirm(
      intent: 'repeat',
      child: 'local',
      author: 'adult',
      entry: catalog.find(100)!,
      day: now,
      now: now,
    );
    await show(t, [events.first, events[1], repeat], saved: true);
    expect(find.text(LocalPt.newLeaf), findsOneWidget);
    expect(find.text(LocalPt.newFlower), findsNothing);
    expect(find.text('26'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    expect(find.text(LocalPt.newLeaf), findsOneWidget);
    expect(t.binding.hasScheduledFrame, isFalse);
  });
  testWidgets('only a receipt celebrates and garden taps do not add credit', (
    t,
  ) async {
    final history = events.take(2).toList();
    await show(t, history, still: false, saved: true);
    await t.pump(const Duration(seconds: 2));
    expect(find.text(LocalPt.newFlower), findsOneWidget);
    final origin = t.getTopLeft(find.byType(GardenScene));
    await t.tapAt(origin + const Offset(196, 174));
    await t.pump(const Duration(milliseconds: 300));
    await t.tapAt(origin + const Offset(60, 220));
    await t.pump(const Duration(seconds: 2));
    expect(find.text(LocalPt.newFlower), findsNothing);
    expect(find.text('26'), findsOneWidget);
    expect(history, hasLength(2));
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(milliseconds: 100));
    expect(t.takeException(), isNull);
  });
}

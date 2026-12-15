import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:caderno/field.dart';
import 'package:caderno/journal.dart';
import 'package:caderno/pt.dart';

import 'rehearsal.dart';

void main() {
  for (final width in [320.0, 390.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('journey $width @ $scale', (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = Size(width, 740);
        t.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        await journey(t, (_) async {});
      });
    }
  }
  testWidgets('empty, cancel, retry and chapter completion', (t) async {
    final w = Walk(t);
    await w.start(0, history: false);
    await w.tap(register);
    await w.tap(notes.first.name);
    await w.tap('Ontem');
    await w.tap(back);
    expect(w.device.data.events, isEmpty);
    await w.tap(notes.first.name);
    await w.tap('Ontem');
    w.device.unavailable = true;
    await w.tap(confirm);
    w.device.unavailable = false;
    await w.tap(retry);
    expect(w.device.data.events, [(0, 1)]);
    await w.tap(home);
    await w.tap(register);
    await w.tap(notes[3].name);
    await w.tap(confirm);
    await w.tap(summary);
    expect(find.text('Jornada concluída'), findsOneWidget);
    await w.launch(items: []);
    await w.tap(summary);
    expect(find.text('Jornada concluída'), findsOneWidget);
  });
  testWidgets('targets, labels and contrast', (t) async {
    final semantics = t.ensureSemantics();

    final w = Walk(t);
    await w.start(0);
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(t, meetsGuideline(textContrastGuideline));
    semantics.dispose();
  });
  testWidgets('keyboard and return preserve the journey without credit', (
    t,
  ) async {
    final w = Walk(t);
    await w.start(0);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pumpAndSettle();
    expect(FocusManager.instance.primaryFocus?.hasPrimaryFocus, isTrue);
    await w.tap('Ver atividade');
    await w.tap(explore);
    await w.tap('Casa quieta');
    await w.tap(origin);
    expect(find.text(notes.first.name), findsOneWidget);
    await w.shorten(0, none: true);
    await w.tap(explore);
    await w.tap('Casa quieta');
    expect(find.text(register), findsNothing);
    await w.tap(origin);
    await w.tap(later);
    expect(w.device.data.count(2), 1);
    await w.tap('Escolher de novo');
    expect(w.device.data.minutes, 1);
  });
  testWidgets('first repeat is explicit and double tap is ignored', (t) async {
    final w = Walk(t);
    await w.start(1, history: false);
    await w.tap('Ver atividade');
    await w.tap(register);
    await t.ensureVisible(find.text(confirm));
    await t.pumpAndSettle();
    await t.tap(find.text(confirm));
    await t.tap(find.text(confirm));
    await t.pumpAndSettle();
    expect(w.device.data.count(4), 1);
    await w.tap(again);
    await w.tap(confirm);
    expect(w.device.data.count(4), 2);
  });
  testWidgets('component gallery', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: paper,
          body: RepaintBoundary(
            key: const Key('gallery'),
            child: SizedBox(
              width: 390,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  mainAction('Ver atividade', () {}),
                  option(catalog[0], Journal.start(Phase.breeze, true), () {}),
                  choices(phases, 0, (_) {}),
                  control('Ouvir', null),
                  live(audioError),
                  control(retry, () {}),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await expectLater(
      find.byKey(const Key('gallery')),
      matchesGoldenFile('goldens/controls.png'),
    );
  });
}

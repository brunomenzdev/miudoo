import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miudoo_internal/journey.dart';
import 'package:miudoo_internal/main.dart';
import 'package:miudoo_internal/notebook.dart';
import 'package:miudoo_internal/pt.dart';
import 'package:miudoo_internal/reading_pt.dart';

import 'journey_test.dart' show Memory;

class OfflineMemory extends Memory {
  @override
  Future<bool> speak(String phrase) async => false;
}

void main() {
  late WidgetTester tester;
  late Memory store;
  Future<void> reopen() async {
    await tester.pumpWidget(Notebook(Guide(key: UniqueKey(), store: store)));
    await tester.pumpAndSettle();
  }

  Future<void> start(WidgetTester t, String phase) async {
    tester = t;
    store = OfflineMemory()
      ..raw = Journey.start(phase, historyDay: DateTime(2026, 12, 13)).encode();
    await reopen();
  }

  Future<void> tap(String label, {bool twice = false}) async {
    final button = find.text(label).first;
    expect(button, findsOneWidget, reason: label);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    if (twice) await tester.tap(button);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  for (final phase in ['Brisa', 'Trama']) {
    testWidgets('$phase switches, warns on return and preserves history', (
      t,
    ) async {
      await start(t, phase);
      await tap(Pt.open);
      await tap(Pt.change);
      await tap('1 min');
      await tap(phase == 'Brisa' ? 'Ao acordar' : 'Leitura');
      await tap(Pt.apply);
      await tap(Pt.open);
      await tap(Pt.previous);
      expect(find.text(Pt.review), findsOneWidget);
      expect(find.textContaining(Pt.tooLong(1)), findsOneWidget);
      expect(find.text(Pt.record), findsNothing);
      await tap(Pt.defer);
      await tap(Pt.again);
      final restored = Journey.decode(store.raw!);
      expect(restored.minutes, 1);
      expect(restored.choice, isNull);
      expect(restored.practices, hasLength(1));
    });
  }
  testWidgets('N explores without changing the primary phase', (t) async {
    await start(t, 'Brisa');
    await tap(Pt.open);
    await tap(Pt.change);
    for (final s in [
      '1 min',
      'Ao acordar',
      'Despedida',
      Pt.apply,
      Pt.explore,
      'Casa quieta',
    ]) {
      await tap(s);
    }
    expect(find.text(Pt.noInterest), findsOneWidget);
    await tap(Pt.home);
    expect(find.text(Pt.noMatch), findsOneWidget);
    expect(find.text(Pt.consult('Bom dia, sol')), findsOneWidget);
    expect(find.text(Pt.edit), findsOneWidget);
    await tap(Pt.defer);
    await tap(Pt.summary);
    expect(find.text(Pt.progress(1, 0, 1)), findsOneWidget);
  });
  testWidgets('I resumes Trama and cancels without progress', (t) async {
    await start(t, 'Trama');
    await tap(Pt.open);
    await tap('Passo a passo');
    await reopen();
    expect(find.text(ReadingPt.draft), findsOneWidget);
    expect(
      tester.getTopLeft(find.text(ReadingPt.draft)).dy,
      lessThan(tester.getTopLeft(find.text('Onde está a lua?')).dy),
    );
    await tap(Pt.resume('Onde está a lua?'));
    await tap('Ouvir');
    expect(find.textContaining('Áudio indisponível'), findsOneWidget);
    await tap(Pt.change);
    await tap('1 min');
    await tap('Leitura');
    await tap(Pt.apply);
    await tap(Pt.open);
    expect(Journey.decode(store.raw!).choice, 'T3');
    await tap(Pt.defer);
    await reopen();
    expect(Journey.decode(store.raw!).choice, isNull);
    await tap(Pt.record);
    await tap('Casa quieta');
    await tap(Pt.back);
    expect(Journey.decode(store.raw!).practices, hasLength(1));
  });
  testWidgets(
    'R resolves a lost response once, then permits another intentional repeat',
    (t) async {
      await start(t, 'Brisa');
      await tap(Pt.record);
      await tap('Tchau, mão');
      await tap(Pt.today);
      store.failAfter = true;
      await tap(Pt.yes, twice: true);
      expect(find.text(Pt.failure), findsOneWidget);
      store.failAfter = store.failRead = false;
      await tap(Pt.retry);
      expect(find.text(Pt.progress(2, 1, 1)), findsOneWidget);
      expect(store.writes, 1);
      expect(find.text(Pt.missing), findsOneWidget);
      expect(find.text('Ao acordar'), findsOneWidget);
      await reopen();
      await tap(Pt.summary);
      expect(find.text(Pt.progress(2, 1, 1)), findsOneWidget);
      await tap(Pt.repeat);
      await tap(Pt.yesterday);
      await tap(Pt.yes, twice: true);
      expect(find.text(Pt.progress(3, 2, 1)), findsOneWidget);
      await reopen();
      await tap(Pt.summary);
      expect(find.text(Pt.progress(3, 2, 1)), findsOneWidget);
    },
  );
  testWidgets(
    'A different group completes the journey, without opening a reading',
    (t) async {
      await start(t, 'Brisa');
      await tap(Pt.record);
      await tap('Bom dia, sol');
      await tap(Pt.yes);
      expect(find.text(Pt.completed), findsOneWidget);
      expect(find.text(Pt.progress(2, 0, 2)), findsOneWidget);
    },
  );
}

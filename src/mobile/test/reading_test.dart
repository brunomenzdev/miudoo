import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miudoo_internal/catalog.dart';
import 'package:miudoo_internal/notebook.dart';
import 'package:miudoo_internal/platform.dart';
import 'package:miudoo_internal/reading.dart';
import 'package:miudoo_internal/reading_pt.dart';

class _Audio implements DeviceStore {
  final requests = <Completer<bool>>[];
  final phrases = <String>[];
  int stopped = 0;

  @override
  Future<bool> speak(String phrase) {
    phrases.add(phrase);
    final request = Completer<bool>();
    requests.add(request);
    return request.future;
  }

  @override
  Future<void> stop() async => stopped++;
  @override
  Future<String?> read() => throw StateError('unexpected read');
  @override
  Future<void> write(String snapshot, {required String? expected}) =>
      throw StateError('unexpected write');
}

Future<void> tap(WidgetTester tester, String label) async {
  final finder = find.text(label);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Widget page(Activity item, DeviceStore store, {double scale = 1}) => Notebook(
  Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: PageSheet(
        children: [Reading(item, store: store, reason: 'Motivo atual')],
      ),
    ),
  ),
);

void main() {
  testWidgets(
    'all eight drafts preserve guidance and stopping cues in each mode at 320 and 200%',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final store = _Audio();
      for (final item in catalog) {
        await tester.pumpWidget(page(item, store, scale: 2));
        await tester.pumpAndSettle();
        expect(find.text(item.instruction), findsOneWidget);
        expect(find.text(item.care), findsOneWidget);
        await tap(tester, ReadingPt.steps);
        expect(find.textContaining(item.instruction), findsOneWidget);
        expect(find.text(ReadingPt.pause), findsOneWidget);
        expect(find.text(item.care), findsOneWidget);
        await tap(tester, ReadingPt.phrases);
        expect(find.textContaining(item.dialogue), findsOneWidget);
        expect(find.textContaining(item.translation), findsWidgets);
        expect(find.text(item.care), findsOneWidget);
        await tap(tester, ReadingPt.learn);
        expect(find.text(ReadingPt.keywords[item.id]!), findsOneWidget);
        await tap(tester, ReadingPt.why);
        expect(find.text('Motivo atual'), findsOneWidget);
        expect(find.text(ReadingPt.pending), findsOneWidget);
        await tap(tester, ReadingPt.direct);
        expect(find.text(item.instruction), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
      expect(store.phrases, isEmpty);
    },
  );

  testWidgets('failed audio can retry, stop and ignore a stale completion', (
    tester,
  ) async {
    final store = _Audio();
    final item = catalog[2];
    await tester.pumpWidget(page(item, store));
    await tap(tester, ReadingPt.listen);
    store.requests.first.complete(false);
    await tester.pumpAndSettle();
    expect(find.text(ReadingPt.failure), findsOneWidget);
    expect(find.text(item.instruction), findsOneWidget);
    await tap(tester, ReadingPt.retry);
    await tap(tester, ReadingPt.stop);
    expect(store.stopped, 1);
    await tap(tester, ReadingPt.listen);
    store.requests[1].complete(false);
    await tester.pumpAndSettle();
    expect(find.text(ReadingPt.stop), findsOneWidget);
    store.requests.last.complete(true);
    await tester.pumpAndSettle();
    expect(find.text(ReadingPt.listen), findsOneWidget);
    expect(find.text(ReadingPt.failure), findsNothing);
    expect(store.phrases, List.filled(3, item.phrase));
  });

  testWidgets('leaving a reading stops playback, with no automatic restart', (
    tester,
  ) async {
    final store = _Audio();
    await tester.pumpWidget(page(catalog.first, store));
    await tap(tester, ReadingPt.listen);
    await tester.pumpWidget(page(catalog.last, store));
    expect(store.stopped, 1);
    store.requests.first.complete(false);
    await tester.pumpAndSettle();
    expect(find.text(ReadingPt.failure), findsNothing);
    expect(store.phrases, [catalog.first.phrase]);
    await tap(tester, ReadingPt.listen);
    await tester.pumpWidget(const SizedBox());
    expect(store.stopped, 2);
    store.requests.last.complete(true);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

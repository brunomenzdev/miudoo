import 'dart:io';
import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:caderno/distribution.dart';
import 'package:caderno/local_book.dart';
import 'package:caderno/local_notebook.dart';
import 'package:caderno/local_pt.dart';
import 'package:caderno/pt.dart' as pt;

import 'rehearsal.dart';

class _Voice extends FakeDevice {
  final playing = Completer<bool>();
  final phrases = <String>[];
  bool stopped = false;
  @override
  Future<bool> speak(String phrase) async {
    phrases.add(phrase);
    if (phrases.length == 1) return false;
    return playing.future;
  }

  @override
  Future<void> stop() async {
    stopped = true;
    playing.complete(false);
  }
}

void main() {
  final raw = File('android/app/src/debug/assets/internal.json')
      .readAsStringSync();
  testWidgets(
    'resume without credit, guide, voice retry, cancel and yesterday',
    (t) async {
      final storage = FakeDevice(), cache = FakeDevice();
      final voice = _Voice();
      final date = DateTime.utc(2026, 12, 14);
      var book = LocalBook(storage);
      await book.load();
      await book.profile('Lua', '6-11');
      Future<void> launch() async {
        book = LocalBook(storage);
        await t.pumpWidget(
          MaterialApp(
            home: LocalNotebook(
              key: UniqueKey(),
              device: voice,
              book: book,
              feed: Distribution(
                cache: cache,
                internal: true,
                seed: () async => raw,
                source: () async => null,
                clock: () => date,
              ),
              legacy: const SizedBox(),
            ),
          ),
        );
        await t.pumpAndSettle();
      }

      Future<void> tap(String title) async {
        final target = find.text(title);
        await t.ensureVisible(target);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pumpAndSettle();
      }

      await launch();
      await tap(LocalPt.read);
      expect(book.open, 100);
      final bookmark = storage.raw;
      await tap(pt.supports[1]);
      expect(find.text(pt.Pt.participation), findsOneWidget);
      await tap(pt.supports[2]);
      expect(find.text(LocalPt.example), findsOneWidget);
      await tap(LocalPt.pronunciation);
      expect(find.text(pt.audioError), findsOneWidget);
      await tap(pt.retry);
      expect(voice.phrases, ['Hello there!', 'Hello there!']);
      expect(storage.raw, bookmark);
      await launch();
      expect(voice.stopped, isTrue);
      expect(find.text(LocalPt.resume), findsOneWidget);
      expect(book.events, isEmpty);
      await tap(LocalPt.back);
      expect(book.open, isNull);
      await launch();
      expect(find.text(LocalPt.today), findsOneWidget);
      await tap(LocalPt.read);
      await tap(LocalPt.alreadyDone);
      await tap(LocalPt.yesterday);
      await tap(LocalPt.confirm);
      expect(book.events.single.day, DateTime.utc(2026, 12, 13));
      expect(book.open, isNull);
      await t.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'reconnect removes open care and offers the remaining equivalent',
    (t) async {
      final book = LocalBook(FakeDevice());
      await book.load();
      await book.profile('Lua', '6-11');
      final data = jsonDecode(raw);
      final feed = Distribution(
        cache: FakeDevice(),
        internal: true,
        seed: () async => raw,
        source: () async => null,
        validateOnline: () async =>
            (raw: jsonEncode(data), verified: DateTime.now().toUtc()),
      );
      await t.pumpWidget(
        MaterialApp(
          home: LocalNotebook(book: book, feed: feed, legacy: const SizedBox()),
        ),
      );
      await t.pumpAndSettle();
      await t.ensureVisible(find.text(LocalPt.read));
      await t.tap(find.text(LocalPt.read));
      await t.pumpAndSettle();
      expect(find.text('Hello there!'), findsOneWidget);
      data['version'] = 2;
      data['entries'][0]['state'] = 'suspended';
      await t.pump(const Duration(seconds: 16));
      await t.pumpAndSettle();
      expect(find.text('Hello there!'), findsNothing);
      expect(find.text(LocalPt.confirm), findsNothing);
      await t.tap(find.textContaining('Abrir alternativa'));
      await t.pumpAndSettle();
      expect(find.text('Good morning!'), findsOneWidget);
      data['version'] = 3;
      data['entries'][1]['state'] = 'withdrawn';
      await t.pump(const Duration(seconds: 16));
      await t.pumpAndSettle();
      expect(find.textContaining('Abrir alternativa'), findsNothing);
      expect(find.text(LocalPt.gap), findsOneWidget);
      expect(book.events, isEmpty);
      await t.pumpWidget(const SizedBox());
    },
  );
  for (final width in [320, 390]) {
    for (final scale in [1, 2]) {
      testWidgets('empty to flowering and restart $width at $scale', (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = Size(width.toDouble(), width == 320 ? 600 : 844);
        addTearDown(t.view.reset);
        final storage = FakeDevice(), cache = FakeDevice();
        const key = ValueKey('screen');
        Future<void> launch() async {
          await t.pumpWidget(
            MaterialApp(
              home: MediaQuery(
                data: MediaQueryData.fromView(t.view).copyWith(
                  textScaler: TextScaler.linear(scale.toDouble()),
                  disableAnimations: true,
                ),
                child: RepaintBoundary(
                  key: key,
                  child: LocalNotebook(
                    key: UniqueKey(),
                    book: LocalBook(storage),
                    feed: Distribution(
                      clock: () => DateTime(2026, 12, 17),
                      internal: true,
                      seed: () async => raw,
                      source: () async => null,
                      cache: cache,
                    ),
                    legacy: const SizedBox(),
                  ),
                ),
              ),
            ),
          );
          await t.pumpAndSettle();
        }

        Future<void> capture(String step) async {
          if (!const bool.fromEnvironment('CAPTURE')) return;
          final layer = t.renderObject<RenderRepaintBoundary>(find.byKey(key));
          await t.runAsync(() async {
            final image = await layer.toImage();
            final data = await image.toByteData(format: ui.ImageByteFormat.png);
            await File('../../.scratch/$step-$width-$scale.png')
                .writeAsBytes(data!.buffer.asUint8List());
            image.dispose();
          });
        }

        Future<void> tap(String title) async {
          final target = find.text(title);
          await t.ensureVisible(target);
          await t.pumpAndSettle();
          await t.tap(target);
          await t.pumpAndSettle();
        }

        await launch();
        await capture('start');
        expect(find.byType(TextField), findsNothing);
        await tap(LocalPt.begin);
        await tap(LocalPt.next);
        expect(find.text(LocalPt.invalid), findsOneWidget);
        await t.enterText(find.byType(TextField), 'Lua');
        await capture('nickname');
        await tap(LocalPt.next);
        await tap(LocalPt.month);
        await tap(LocalPt.months[5]);
        await tap(LocalPt.year);
        await tap('2026');
        await capture('birth');
        await tap(LocalPt.next);
        await tap(LocalPt.any);
        await capture('time');
        await tap(LocalPt.next);
        await tap(LocalPt.levels[2]);
        await capture('level');
        await tap(LocalPt.next);
        await capture('done');
        await tap(LocalPt.finish);
        await capture('today');
        await tap(LocalPt.read);
        await capture('detail');
        await tap(LocalPt.alreadyDone);
        await tap(LocalPt.today);
        await tap(LocalPt.confirm);
        expect(find.text('Sementes: 8 · Práticas: 1'), findsOneWidget);
        await tap(LocalPt.back);
        await tap(LocalPt.read);
        await tap(LocalPt.alreadyDone);
        await tap(LocalPt.today);
        await tap(LocalPt.confirm);
        expect(find.textContaining('Floresceu'), findsOneWidget);
        await capture('garden');
        await launch();
        await tap(LocalPt.journey);
        await tap(LocalPt.garden);
        expect(find.text('Sementes: 26 · Práticas: 2'), findsOneWidget);
        await t.pumpWidget(const SizedBox());
      });
    }
  }
}

import 'dart:io';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:caderno/distribution.dart';
import 'package:caderno/local_book.dart';
import 'package:caderno/local_notebook.dart';
import 'package:caderno/local_pt.dart';

import 'rehearsal.dart';

void main() {
  final raw = File('android/app/src/debug/assets/internal.json')
      .readAsStringSync();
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
        await tap(LocalPt.save);
        expect(find.text(LocalPt.invalid), findsOneWidget);
        await t.enterText(find.byType(TextField), 'Lua');
        await tap(LocalPt.band('6-11'));
        await tap(LocalPt.save);
        await capture('today');
        await tap(LocalPt.read);
        await capture('detail');
        await tap(LocalPt.confirm);
        expect(find.text('Sementes: 8 · Práticas: 1'), findsOneWidget);
        await tap(LocalPt.back);
        await tap(LocalPt.read);
        await tap(LocalPt.confirm);
        expect(find.textContaining('Floresceu'), findsOneWidget);
        await capture('garden');
        await launch();
        await tap(LocalPt.garden);
        expect(find.text('Sementes: 26 · Práticas: 2'), findsOneWidget);
        await t.pumpWidget(const SizedBox());
      });
    }
  }
}

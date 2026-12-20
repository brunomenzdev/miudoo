import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:caderno/activity_receipt.dart';
import 'package:caderno/activity_scene.dart';
import 'package:caderno/distribution.dart';
import 'package:caderno/local_book.dart';
import 'package:caderno/local_notebook.dart';
import 'package:caderno/local_pt.dart';
import 'package:caderno/main.dart' show notebookTheme;
import 'package:caderno/pt.dart' as pt;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'rehearsal.dart';

const screen = Key('activity-screen');
const capture = String.fromEnvironment('ACTIVITY_CAPTURE');

Future<LocalBook> launch(
  WidgetTester t,
  FakeDevice storage, {
  double width = 390,
  double scale = 1,
  bool still = false,
  FakeDevice? voice,
  bool offline = false,
}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = Size(width, 844);
  addTearDown(t.view.reset);
  final book = LocalBook(storage);
  await book.load();
  await book.profile('Lua', '6-11');
  await book.bookmark(101);
  final raw = File('android/app/src/debug/assets/internal.json')
      .readAsStringSync();
  await t.pumpWidget(
    RepaintBoundary(
      key: screen,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: notebookTheme(),
        home: MediaQuery(
          data: MediaQueryData.fromView(t.view).copyWith(
            disableAnimations: still,
            textScaler: TextScaler.linear(scale),
          ),
          child: LocalNotebook(
            device: voice ?? FakeDevice(),
            book: book,
            feed: Distribution(
              cache: FakeDevice(),
              internal: true,
              seed: () async => raw,
              source: () async =>
                  offline ? throw const SocketException('offline') : null,
              clock: () => DateTime.utc(2026, 12, 19),
            ),
            legacy: const SizedBox(),
          ),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
  return book;
}

Future<void> tap(WidgetTester t, String text) async {
  final target = find.text(text).first;
  await t.ensureVisible(target);
  await t.pumpAndSettle();
  await t.tap(target);
  await t.pumpAndSettle();
}

Future<void> shot(WidgetTester t, String name) async {
  final layer = t.renderObject<RenderRepaintBoundary>(find.byKey(screen));
  await t.runAsync(() async {
    final image = await layer.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    await File('../../.scratch/activity-$capture-$name.png')
        .writeAsBytes(data!.buffer.asUint8List());
    image.dispose();
  });
}

class DelayedStorage extends FakeDevice {
  Completer<void>? gate;
  bool lost = false;
  int writes = 0;
  @override
  Future<void> replace(String? expected, String value) async {
    if (gate != null) {
      writes++;
      await gate!.future;
    }
    await super.replace(expected, value);
  }

  @override
  Future<String?> read() async {
    if (lost && writes > 0) throw StateError('reply lost');
    return super.read();
  }
}

void main() {
  testWidgets(
    'routine motifs and the neutral fallback render without semantics',
    (t) async {
      expect(ActivityRoutine.from('Ao acordar'), ActivityRoutine.morning);
      expect(ActivityRoutine.from('Dormir'), ActivityRoutine.night);
      expect(ActivityRoutine.from('Banho'), ActivityRoutine.bath);
      expect(ActivityRoutine.from('Refeição'), ActivityRoutine.meal);
      expect(ActivityRoutine.from('Outra'), ActivityRoutine.book);
      for (final scene in ActivityRoutine.values) {
        await t.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Center(
              child: SizedBox(width: 320, child: ActivityScene(scene)),
            ),
          ),
        );
        expect(find.byType(ExcludeSemantics), findsWidgets);
        expect(t.takeException(), isNull);
      }
    },
  );
  for (final still in [false, true]) {
    final mode = still ? 'still' : 'motion';
    testWidgets('consult, prepare, confirm once and celebrate $mode', (
      t,
    ) async {
      final impacts = <MethodCall>[];
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate' &&
              call.arguments == 'HapticFeedbackType.lightImpact') {
            impacts.add(call);
          }
          return null;
        },
      );
      final storage = DelayedStorage();
      final book = await launch(t, storage, still: still);
      final receipt = find.byType(ActivityReceipt);
      expect(receipt, findsNothing);
      expect(find.text('Good morning!'), findsOneWidget);
      expect(find.text(pt.Pt.draft), findsOneWidget);
      expect(find.textContaining('Pare se'), findsOneWidget);
      expect(find.textContaining('Acene devagar'), findsOneWidget);
      await expectLater(
        find.byKey(screen),
        matchesGoldenFile('goldens/activity-$mode.png'),
      );
      await tap(t, LocalPt.beginMoment);
      expect(find.text(LocalPt.enjoy), findsOneWidget);
      expect(find.textContaining('Pare se'), findsOneWidget);
      await tap(t, LocalPt.returnToRecord);
      expect(find.text(LocalPt.experienced('Bom dia')), findsOneWidget);
      expect(book.events, isEmpty);
      expect(receipt, findsNothing);
      storage.gate = Completer<void>();
      await t.tap(find.text(LocalPt.confirm));
      await t.tap(find.text(LocalPt.confirm));
      await t.pump();
      expect(find.text(pt.Pt.registering), findsOneWidget);
      expect(book.events, isEmpty);
      expect(receipt, findsNothing);
      expect(storage.writes, 1);
      expect(impacts, isEmpty);
      storage.gate!.complete();
      await t.pump();
      await t.pump();
      await t.pump(const Duration(milliseconds: 600));
      expect(book.events, hasLength(1));
      expect(receipt, findsOneWidget);
      expect(impacts, hasLength(still ? 0 : 1));
      expect(
        Focus.of(t.element(find.text(LocalPt.experienceTotal(1)))).hasFocus,
        isTrue,
      );
      expect(find.text(LocalPt.experienceTotal(1)), findsOneWidget);
      expect(find.byType(ActivityScene), still ? findsNothing : findsOneWidget);
      await expectLater(
        find.byKey(screen),
        matchesGoldenFile('goldens/activity-saved-$mode.png'),
      );
      await t.pumpAndSettle();
      expect(find.text(LocalPt.experienceTotal(1)), findsOneWidget);
      await tap(t, LocalPt.back);
      await tap(t, LocalPt.explore);
      await tap(t, 'Bom dia');
      expect(receipt, findsNothing);
      await tap(t, LocalPt.confirm);
      expect(find.text(LocalPt.experienceTotal(2)), findsOneWidget);
      expect(book.events.last.activity, 101);
      expect(impacts, hasLength(still ? 0 : 2));
      if (!still) {
        expect(
          t.widget<ActivityScene>(find.byType(ActivityScene)).repeat,
          isTrue,
        );
      }
      await t.pumpWidget(const SizedBox());
    });
  }
  testWidgets(
    'lost readback retries the original write without a second event',
    (t) async {
      final storage = DelayedStorage();
      final book = await launch(t, storage);
      storage.gate = Completer<void>()..complete();
      storage.lost = true;
      await tap(t, LocalPt.confirm);
      expect(book.uncertain, isTrue);
      expect(find.byType(ActivityReceipt), findsNothing);
      storage.lost = false;
      await tap(t, pt.retry);
      expect(storage.writes, 1);
      expect(book.events.single.activity, 101);
      expect(find.text(LocalPt.experienceTotal(1)), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    },
  );
  testWidgets('return from background resumes the moment without credit', (
    t,
  ) async {
    final book = await launch(t, FakeDevice());
    await tap(t, LocalPt.beginMoment);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await t.pump();
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(find.text(LocalPt.enjoy), findsOneWidget);
    expect(book.events, isEmpty);
    await tap(t, LocalPt.revisit);
    expect(find.textContaining('Pare se'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
  for (final width in [320.0, 390.0]) {
    testWidgets('offline audio, focus and care at $width with 200% text', (
      t,
    ) async {
      final book = await launch(
        t,
        FakeDevice(),
        width: width,
        scale: 2,
        still: true,
        offline: true,
      );
      expect(find.text(LocalPt.localCopy), findsOneWidget);
      expect(find.text('Bom dia'), findsOneWidget);
      expect(Focus.of(t.element(find.text('Bom dia'))).hasFocus, isTrue);
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(t, meetsGuideline(textContrastGuideline));
      await tap(t, pt.Pt.listen);
      expect(find.text(pt.audioError), findsOneWidget);
      expect(find.text('Good morning!'), findsOneWidget);
      expect(find.text(pt.retry), findsNWidgets(2));
      await t.ensureVisible(find.textContaining('Pare se'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(book.events, isEmpty);
      await t.pumpWidget(const SizedBox());
    });
  }

  if (capture.isNotEmpty) {
    testWidgets('activity screenshots', (t) async {
      await t.runAsync(() async {
        for (final (family, font) in [
          ('Roboto', 'arial'),
          ('serif', 'georgia'),
          ('MaterialIcons', 'icons'),
        ]) {
          final file = font == 'icons'
              ? File(
                  "${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf",
                )
              : File('C:/Windows/Fonts/$font.ttf');
          final loader = FontLoader(family)
            ..addFont(
              Future.value(ByteData.sublistView(file.readAsBytesSync())),
            );
          await loader.load();
        }
      });
      await launch(t, FakeDevice());
      await shot(t, 'open');
      await t.tap(find.text(pt.Pt.listen));
      await t.pumpAndSettle();
      await shot(t, 'audio-error');
      await t.ensureVisible(find.text(LocalPt.confirm));
      await t.pumpAndSettle();
      await shot(t, 'care');
      await tap(t, LocalPt.beginMoment);
      await shot(t, 'quiet');
      await tap(t, LocalPt.returnToRecord);
      await shot(t, 'question');
      await t.tap(find.text(LocalPt.confirm));
      await t.pump();
      await t.pump();
      await t.pump(const Duration(milliseconds: 600));
      await shot(t, 'saved');
      await t.pump(const Duration(milliseconds: 350));
      await shot(t, 'seal');
      await t.pumpAndSettle();
      await shot(t, 'summary');
      await t.pumpWidget(const SizedBox());
      await launch(t, FakeDevice(), still: true);
      await tap(t, LocalPt.confirm);
      await shot(t, 'still');
      await t.pumpWidget(const SizedBox());
      for (final width in [320.0, 390.0]) {
        await launch(t, FakeDevice(), width: width, scale: 2, still: true);
        await shot(t, 'large-$width');
        await t.ensureVisible(find.textContaining('Pare se'));
        await t.pumpAndSettle();
        await shot(t, 'care-$width');
        await t.pumpWidget(const SizedBox());
      }
    });
  }
}

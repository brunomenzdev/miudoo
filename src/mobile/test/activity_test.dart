import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:caderno/activity_guide.dart';
import 'package:caderno/activity_motion.dart';
import 'package:caderno/activity_receipt.dart';
import 'package:caderno/activity_scene.dart';
import 'package:caderno/catalog.dart';
import 'package:caderno/distribution.dart';
import 'package:caderno/local_book.dart';
import 'package:caderno/local_notebook.dart';
import 'package:caderno/local_pt.dart';
import 'package:caderno/main.dart' show notebookTheme;
import 'package:caderno/preferences.dart';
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
  double height = 844,
  int id = 101,
  EnglishLevel? level,
  double scale = 1,
  bool still = false,
  FakeDevice? voice,
  bool offline = false,
}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = Size(width, height);
  addTearDown(t.view.reset);
  final book = LocalBook(storage);
  await book.load();
  final raw = File('android/app/src/debug/assets/internal.json')
      .readAsStringSync();
  final entry = Catalog.parse(raw).find(id)!;
  await book.profile('Lua', entry.phaseKey, options: Preferences(level: level));
  await book.bookmark(id);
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

class PendingVoice extends FakeDevice {
  final calls = <String>[];
  final results = <Completer<bool>>[];
  int stops = 0;
  @override
  Future<bool> speak(String phrase) {
    calls.add(phrase);
    results.add(Completer<bool>());
    return results.last.future;
  }

  @override
  Future<void> stop() async {
    stops++;
  }
}

void main() {
  testWidgets('audio tracks the selected phrase and rejects stale results', (
    t,
  ) async {
    final voice = PendingVoice();
    final storage = DelayedStorage();
    final book = await launch(t, storage, voice: voice, id: 108, still: true);
    final item = t.widget<ActivityGuide>(find.byType(ActivityGuide)).item;
    expect(voice.calls, isEmpty);
    await tap(t, pt.supports[2]);
    await tap(t, LocalPt.pronunciation);
    expect(find.bySemanticsLabel(pt.Pt.playingAudio), findsOneWidget);
    await t.tap(find.text(pt.Pt.playingAudio));
    expect(voice.calls, [item.en]);
    storage.gate = Completer<void>();
    await tap(t, LocalPt.vary);
    expect(voice.stops, 1);
    storage.gate!.complete();
    await t.pumpAndSettle();
    expect(find.text(item.variation!.en), findsOneWidget);
    expect(find.text(item.variation!.translation), findsOneWidget);
    expect(find.text('${item.en} · ${item.translation}'), findsOneWidget);
    expect(book.variationVersion, item.version);
    await tap(t, LocalPt.pronunciation);
    voice.results.first.complete(true);
    await t.pump();
    expect(find.text(pt.Pt.playingAudio), findsOneWidget);
    voice.results.last.complete(false);
    await t.pumpAndSettle();
    expect(find.text(pt.audioError), findsOneWidget);
    await tap(t, pt.retry);
    expect(voice.calls, [item.en, item.variation!.en, item.variation!.en]);
    voice.results.last.complete(true);
    await t.pumpAndSettle();
    expect(find.text(pt.audioError), findsNothing);
    await tap(t, LocalPt.replay);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await t.pump();
    expect(voice.stops, 2);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    voice.results.last.complete(true);
    await t.pumpAndSettle();
    expect(find.text(LocalPt.replay), findsNothing);
    await tap(t, LocalPt.original);
    await tap(t, LocalPt.pronunciation);
    expect(voice.calls.last, item.en);
    await tap(t, LocalPt.back);
    expect(voice.stops, 3);
    voice.results.last.complete(false);
    await t.pumpAndSettle();
    expect(book.events, isEmpty);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('unavailable local selection stays outside the guide', (t) async {
    final book = await launch(t, FakeDevice(), id: 105);
    expect(find.byType(ActivityGuide), findsNothing);
    expect(find.text(LocalPt.gap), findsOneWidget);
    expect(book.events, isEmpty);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets(
    'long materials, instructions and care remain readable without a variation',
    (t) async {
      final data = jsonDecode(
        File('android/app/src/debug/assets/internal.json').readAsStringSync(),
      );
      final row = data['entries'].firstWhere((e) => e['id'] == 105);
      row['materials'] =
          'Material de teste com descrição longa para a verificação de leitura';
      final item = Catalog.parse(jsonEncode(data)).find(105)!;
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 600);
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData.fromView(t.view)
                  .copyWith(textScaler: TextScaler.linear(2)),
              child: SingleChildScrollView(
                child: ActivityGuide(
                  item: item,
                  session: GuideSession(),
                  device: FakeDevice(),
                  available: () => true,
                  hasEquivalent: false,
                  initial: Support.steps,
                  profile: 'Lua',
                  back: () {},
                  registration: const [],
                  actions: const [],
                  variation: false,
                  toggle: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text(LocalPt.vary), findsNothing);
      for (final text in [
        item.materials,
        LocalPt.actionStep(item),
        LocalPt.nextStep(item),
        item.care,
      ]) {
        await t.ensureVisible(find.text(text));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      }
    },
  );

  testWidgets('availability changes interrupt playback and remove variation', (
    t,
  ) async {
    final item = Catalog.parse(
      File('android/app/src/debug/assets/internal.json').readAsStringSync(),
    ).find(108)!;
    final voice = PendingVoice();
    final session = GuideSession();
    var available = true;
    Future<void> show() => t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ActivityGuide(
              item: item,
              session: session,
              device: voice,
              available: () => available,
              hasEquivalent: available,
              initial: Support.direct,
              profile: 'Lua',
              back: () {},
              registration: const [],
              actions: const [],
              variation: true,
              toggle: () {},
            ),
          ),
        ),
      ),
    );
    await show();
    await t.pumpAndSettle();
    await t.tap(find.text(LocalPt.pronunciation));
    await t.pump();
    expect(voice.calls, [item.variation!.en]);
    available = false;
    await show();
    await t.pumpAndSettle();
    expect(voice.stops, 1);
    expect(find.text(LocalPt.original), findsNothing);
    expect(find.text(item.variation!.en), findsNothing);
    voice.results.single.complete(true);
    await tap(t, LocalPt.pronunciation);
    expect(voice.calls, hasLength(1));
    expect(find.text(LocalPt.replay), findsNothing);
  });

  for (final (size, still, id, level) in const [
    (Size(320, 600), true, 127, EnglishLevel.none),
    (Size(320, 600), false, 116, EnglishLevel.advanced),
    (Size(360, 740), true, 108, EnglishLevel.basic),
    (Size(360, 740), false, 109, null),
    (Size(390, 844), true, 110, EnglishLevel.intermediate),
    (Size(390, 844), false, 118, EnglishLevel.none),
    (Size(430, 932), true, 118, EnglishLevel.fluent),
    (Size(430, 932), false, 108, EnglishLevel.intermediate),
  ]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('reading $size at $scale still=$still', (t) async {
        final book = await launch(
          t,
          FakeDevice(),
          id: id,
          width: size.width,
          height: size.height,
          scale: scale,
          still: still,
          level: level,
        );
        final item = t.widget<ActivityGuide>(find.byType(ActivityGuide)).item;
        expect(find.bySemanticsLabel(item.en), findsOneWidget);
        expect(
          find.text(item.translation),
          findsNWidgets(item.translation == item.name ? 2 : 1),
        );
        expect(
          find.text(LocalPt.translation),
          level == EnglishLevel.fluent ? findsOneWidget : findsNothing,
        );
        expect(
          find.byType(GuideStep),
          findsNWidgets(
            level == EnglishLevel.none || level == EnglishLevel.basic ? 3 : 1,
          ),
        );
        expect(
          find.text(LocalPt.example),
          level == EnglishLevel.none || level == EnglishLevel.intermediate
              ? findsOneWidget
              : findsNothing,
        );
        expect(
          find.text(pt.supports.first),
          level == null ? findsOneWidget : findsNothing,
        );
        final care = find.text(item.care);
        expect(
          t.getBottomLeft(care).dy,
          lessThan(t.getTopLeft(find.text(LocalPt.beginMoment)).dy),
        );
        await tap(t, pt.Pt.why);
        expect(find.text(item.goal), findsOneWidget);
        await t.ensureVisible(care);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        expect(book.events, isEmpty);
        await t.pumpWidget(const SizedBox());
      });
    }
  }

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
      await tap(t, LocalPt.pronunciation);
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
      await t.tap(find.text(LocalPt.pronunciation));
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

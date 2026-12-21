import 'dart:convert';
import 'dart:io';

import 'package:caderno/activity_scene.dart';
import 'package:caderno/catalog.dart';
import 'package:caderno/distribution.dart';
import 'package:caderno/explore_art.dart';
import 'package:caderno/explore_view.dart';
import 'package:caderno/local_book.dart';
import 'package:caderno/local_notebook.dart';
import 'package:caderno/local_pt.dart';
import 'package:caderno/main.dart' show notebookTheme;
import 'package:caderno/preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'rehearsal.dart';

void main() {
  final raw = File('android/app/src/debug/assets/internal.json')
      .readAsStringSync();
  final items = Catalog.parse(raw).entries;

  Future<void> render(
    WidgetTester t,
    List<Entry> rows, {
    bool empty = false,
    VoidCallback? retry,
    ValueChanged<Entry>? open,
    double scale = 1,
    bool still = false,
  }) async {
    await t.pumpWidget(
      MaterialApp(
        theme: notebookTheme(),
        home: MediaQuery(
          data: MediaQueryData(
            textScaler: TextScaler.linear(scale),
            disableAnimations: still,
          ),
          child: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ExploreView(
                profile: 'Nome de perfil muito longo · 36–47 meses',
                band: ageBands.last,
                visiting: false,
                rows: rows,
                catalogEmpty: empty,
                select: (_) {},
                open: open ?? (_) {},
                retry: retry ?? () {},
                back: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets(
    'groups interleaved entries in editorial order, full tile has one accessible action',
    (t) async {
      final semantics = t.ensureSemantics();

      Entry? opened;
      final rows = [items[2], items[0], items[3]];
      await render(t, rows, open: (item) => opened = item);
      final titles = t.widgetList<Text>(find.byType(Text)).map((e) => e.data);
      expect(
        titles,
        containsAllInOrder([
          LocalPt.momentTitle(items[2].routine),
          items[2].name,
          items[3].name,
          items[0].routine,
          items[0].name,
        ]),
      );
      expect(find.text(LocalPt.momentTitle(items[2].routine)), findsOneWidget);
      expect(
        find.bySemanticsLabel(LocalPt.exploreLabel(items[2])),
        findsOneWidget,
      );
      expect(
        t.getSemantics(find.text(items[2].name)),
        matchesSemantics(
          label: LocalPt.exploreLabel(items[2]),
          isButton: true,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
        ),
      );
      expect(
        t.getSemantics(find.text(LocalPt.band(ageBands.last))),
        isSemantics(isSelected: true, isButton: true, hasTapAction: true),
      );
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(t, meetsGuideline(textContrastGuideline));
      await t.tap(find.byType(ExploreIllustration).at(1));
      semantics.dispose();
      expect(opened, items[2]);
      expect(ActivityRoutine.from('Rotina nova'), ActivityRoutine.book);
    },
  );

  testWidgets('empty band and unavailable catalog offer reload', (t) async {
    var retries = 0;
    for (final empty in [true, false]) {
      await render(t, [], empty: empty, retry: () => retries++);
      expect(
        find.text(empty ? LocalPt.emptyExplore : LocalPt.emptyBand),
        findsOneWidget,
      );
      await t.tap(find.text(LocalPt.retry));
      await t.pumpAndSettle();
    }
    expect(retries, 2);
  });

  testWidgets(
    'narrow and enlarged layouts reveal selection without motion or truncation',
    (t) async {
      final extended = Catalog.parse(
        raw
            .replaceFirst(
              '"Olá"',
              '"Um título bem mais longo para uma experiência em família"',
            )
            .replaceFirst(
              '"Sem materiais"',
              '"Um livro com ilustrações e uma caixa grande de papelão"',
            ),
      ).entries.first;
      addTearDown(() => t.binding.setSurfaceSize(null));
      for (final width in [320.0, 360.0, 390.0, 430.0]) {
        for (final scale in [1.0, 1.3, 2.0]) {
          await t.binding.setSurfaceSize(Size(width, 800));
          await render(t, [extended], scale: scale, still: true);
          expect(t.takeException(), isNull);
          expect(find.text(extended.name), findsOneWidget);
          expect(find.textContaining(extended.materials), findsOneWidget);
          final chip = find.text(LocalPt.band(ageBands.last));
          expect(
            chip.hitTestable(),
            findsOneWidget,
            reason: '$width @ $scale ${t.getRect(chip)}',
          );
          expect(t.getRect(chip).right, lessThanOrEqualTo(width - 16));
          expect(
            t.widget<AnimatedScale>(find.byType(AnimatedScale)).duration,
            Duration.zero,
          );
          expect(find.byType(TweenAnimationBuilder<double>), findsNothing);
        }
      }
    },
  );

  testWidgets('refresh removes suspended and withdrawn items while browsing', (
    t,
  ) async {
    final book = LocalBook(FakeDevice());
    await book.load();
    await book.profile('Lua', ageBands.first);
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
    await t.tap(find.text(LocalPt.explore));
    await t.pumpAndSettle();
    final visible = t.widget<ExploreView>(find.byType(ExploreView)).rows;
    expect(visible.length, greaterThan(1));
    data['version'] = 2;
    for (final row in data['entries']) {
      if (visible.any((e) => e.id == row['id'])) {
        row['state'] = row['id'] == visible.first.id
            ? 'suspended'
            : 'withdrawn';
      }
    }
    await t.pump(const Duration(seconds: 16));
    await t.pumpAndSettle();
    for (final item in visible) {
      expect(find.text(item.name), findsNothing);
    }
    expect(find.text(LocalPt.emptyBand), findsOneWidget);
    await t.ensureVisible(find.text(LocalPt.retry));
    await t.tap(find.text(LocalPt.retry));
    await t.pumpAndSettle();
    expect(find.text(LocalPt.emptyBand), findsOneWidget);
    await t.tap(find.text(LocalPt.band(ageBands[1])));
    await t.pumpAndSettle();
    expect(t.widget<ExploreView>(find.byType(ExploreView)).rows, isNotEmpty);
    expect(book.events, isEmpty);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets(
    'offline visit survives detail and system back without changing profile or progress',
    (t) async {
      final book = LocalBook(FakeDevice());
      await book.load();
      await book.profile('Lua', ageBands.first);
      await t.pumpWidget(
        MaterialApp(
          home: LocalNotebook(
            book: book,
            legacy: const SizedBox(),
            feed: Distribution(
              internal: true,
              cache: FakeDevice(),
              seed: () async => raw,
              source: () async => null,
              clock: () => DateTime(2026, 12, 17),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      Future<void> tap(String title) async {
        final target = find.text(title);
        await t.ensureVisible(target);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pumpAndSettle();
      }

      await tap(LocalPt.explore);
      expect(
        t.widget<ExploreView>(find.byType(ExploreView)).band,
        ageBands.first,
      );
      await tap(LocalPt.band(ageBands.last));
      expect(find.text(LocalPt.visit), findsOneWidget);
      final entry = items.firstWhere((e) => e.phaseKey == ageBands.last);
      await tap(entry.name);
      expect(book.open, entry.id);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(
        t.widget<ExploreView>(find.byType(ExploreView)).band,
        ageBands.last,
      );
      expect(Focus.of(t.element(find.text(entry.name))).hasFocus, isTrue);
      expect(book.open, isNull);
      expect(book.events, isEmpty);
      expect(book.phase, ageBands.first);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byType(ExploreView), findsNothing);
      await t.pumpWidget(const SizedBox());
    },
  );
}

import 'dart:convert';
import 'dart:io';

import 'package:caderno/activity_tile.dart';
import 'package:caderno/billing_pt.dart';
import 'package:caderno/catalog.dart';
import 'package:caderno/device.dart';
import 'package:caderno/distribution.dart';
import 'package:caderno/family_page.dart';
import 'package:caderno/family_pt.dart';
import 'package:caderno/journey_view.dart';
import 'package:caderno/local_book.dart';
import 'package:caderno/local_pt.dart';
import 'package:caderno/main.dart' show notebookTheme;
import 'package:caderno/practice.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'rehearsal.dart';

void main() {
  final raw = File('android/app/src/debug/assets/internal.json')
      .readAsStringSync();
  final catalog = Catalog.parse(raw);
  final rows = catalog.entries;
  final now = DateTime.utc(2026, 12, 17);
  final entry = catalog.find(108)!;
  final first = Practice.confirm(
    intent: 'a',
    child: 'local',
    author: 'adult',
    entry: entry,
    day: now,
    now: now,
  );
  final second = Practice.confirm(
    intent: 'b',
    child: 'local',
    author: 'adult',
    entry: catalog.find(110)!,
    day: now,
    now: now,
  );
  Future<void> tap(WidgetTester t, String text) async {
    final target = find.text(text).last;
    await t.ensureVisible(target);
    await t.pumpAndSettle();
    await t.tap(target);
    await t.pumpAndSettle();
  }

  Future<void> show(
    WidgetTester t,
    JourneyReading reading,
    List<Entry> items,
    List<Practice> events, {
    bool large = false,
    ValueChanged<Entry>? open,
  }) async {
    await t.pumpWidget(
      MaterialApp(
        theme: notebookTheme(),
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: MediaQuery(
              data: MediaQueryData.fromView(t.view).copyWith(
                textScaler: TextScaler.linear(large ? 2 : 1),
                disableAnimations: large,
              ),
              child: JourneyView(
                reading: reading,
                rows: items,
                events: events,
                phase: '12-23',
                title: (item) => item.access == Access.subscription
                    ? BillingPt.item(item.name)
                    : item.name,
                open: open ?? (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('long journey and activity labels reflow at 200 percent', (
    t,
  ) async {
    await t.binding.setSurfaceSize(const Size(320, 600));
    addTearDown(() => t.binding.setSurfaceSize(null));
    const name = 'Descobertas em família durante os pequenos momentos do dia';
    const activity = 'Uma conversa sobre a chegada de quem estava longe';
    final json = jsonDecode(raw);
    for (final row in json['entries']) {
      if (row['journey'] == entry.journey) row['journey'] = name;
      if (row['id'] == entry.id) row['name'] = activity;
    }
    await show(
      t,
      JourneyReading(),
      Catalog.parse(jsonEncode(json)).entries,
      [],
      large: true,
    );
    expect(find.text(activity), findsOneWidget);
    await tap(t, name);
    expect(find.text(activity), findsNothing);
    await tap(t, name);
    expect(find.text(activity), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('independent credits keep replay and optional choices open', (
    t,
  ) async {
    final reading = JourneyReading();
    final opened = <int>[];
    await show(t, reading, rows, [first, first], open: (e) => opened.add(e.id));
    expect(find.text(LocalPt.advance(1)), findsOneWidget);
    expect(find.text(LocalPt.frequency(1)), findsOneWidget);
    expect(find.text(LocalPt.anotherOption), findsOneWidget);
    expect(find.byType(ActivityTile), findsNWidgets(4));
    expect(
      t.getSemantics(find.text(entry.name)),
      isSemantics(
        isButton: true,
        hasTapAction: true,
        label: LocalPt.journeyActivity(
          entry.name,
          entry,
          LocalPt.frequency(1),
          true,
        ),
      ),
    );
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(t, meetsGuideline(textContrastGuideline));
    for (final id in [108, 109, 110]) {
      await tap(t, catalog.find(id)!.name);
    }
    expect(opened, [108, 109, 110]);
    await show(t, reading, rows, [second]);
    expect(find.text(LocalPt.chapter(0, false)), findsOneWidget);
    expect(find.text(LocalPt.chapter(1, true)), findsOneWidget);
    await show(t, reading, rows, [first, second]);
    expect(find.text(LocalPt.finished(entry.journey)), findsOneWidget);
    expect(find.text(LocalPt.anotherOption), findsNWidgets(2));
    await show(t, reading, [], [first, second]);
    expect(find.text(LocalPt.chapterGap), findsOneWidget);
    for (final i in Garden.chapterIndices) {
      expect(find.text(LocalPt.chapter(i, true)), findsOneWidget);
    }
    expect(find.byType(ActivityTile), findsNothing);
    await show(t, reading, [], []);
    expect(find.text(LocalPt.noJourneys), findsOneWidget);
  });

  testWidgets(
    'manual collapse survives rebuild, expanded paid rows disappear on loss of access',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 600);
      addTearDown(t.view.reset);
      final reading = JourneyReading();
      final paid = catalog.find(112)!;
      await show(t, reading, rows, [], large: true);
      await tap(t, entry.journey);
      await show(t, reading, rows, [first], large: true);
      expect(find.byType(ActivityTile), findsNothing);
      await tap(t, paid.journey);
      expect(find.text(BillingPt.item(paid.name)), findsOneWidget);
      expect(find.text(paid.name), findsNothing);
      await tap(t, entry.journey);
      expect(find.byType(ActivityTile), findsNWidgets(8));
      await show(
        t,
        reading,
        rows.where((e) => e.access == Access.free).toList(),
        [first],
        large: true,
      );
      expect(find.byType(ActivityTile), findsNWidgets(4));
      expect(find.text(paid.journey), findsNothing);
      expect(find.bySemanticsLabel(RegExp(paid.name)), findsNothing);
      expect(reading.expanded, {entry.journey});
    },
  );

  testWidgets(
    'missing return target restores its section without reopening instructions',
    (t) async {
      final reading = JourneyReading()
        ..returnTo = (name: entry.journey, id: entry.id);
      await show(t, reading, rows.where((e) => e.id != 108).toList(), [first]);
      expect(find.text(entry.name), findsNothing);
      expect(
        t.getSemantics(find.text(entry.journey)),
        isSemantics(isFocused: true),
      );
      expect(find.text(LocalPt.anotherOption), findsOneWidget);
    },
  );

  testWidgets(
    'offline family guide restores Journey for both back actions and keeps other origins',
    (t) async {
      final feed = Distribution(
        cache: FakeDevice(),
        internal: true,
        seed: () async => raw,
        source: () async => null,
        clock: () => now,
      );
      await feed.check();
      final clock = DateTime.now().toUtc();
      var data = jsonEncode({
        'account': {
          'expires': clock.add(const Duration(hours: 2)).toIso8601String(),
        },
        'selected': 'a',
        'snapshot': {
          'id': 'house',
          'epoch': 1,
          'name': 'Casa teste',
          'admin': false,
          'validated': clock.millisecondsSinceEpoch,
          'children': [
            for (final (id, name, band) in [
              ('a', 'Lua', '12-23'),
              ('b', 'Sol', '6-11'),
            ])
              {
                'id': id,
                'name': name,
                'phase': band,
                'goals': [],
                'events': [],
                'visitRevision': 1,
              },
          ],
        },
      });
      final messenger = t.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(Device.channel, (call) async {
        if (call.method == 'readFamily') return data;
        if (call.method == 'replaceFamily') data = call.arguments['value'];
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(Device.channel, null),
      );
      await t.pumpWidget(
        MaterialApp(home: FamilyPage(LocalBook(FakeDevice()), feed)),
      );
      await t.pumpAndSettle();
      await tap(t, 'Casa teste');
      await tap(t, LocalPt.journey);
      expect(find.text(catalog.find(112)!.journey), findsNothing);
      for (final system in [true, false]) {
        await tap(t, entry.name);
        expect(find.byType(JourneyView), findsNothing);
        if (system) {
          await t.binding.handlePopRoute();
          await t.pumpAndSettle();
        } else {
          await tap(t, LocalPt.back);
        }
        expect(find.byType(JourneyView), findsOneWidget);
        expect(
          t.getSemantics(find.text(entry.name)),
          isSemantics(isFocused: true),
        );
      }
      await tap(t, FamilyPt.returnToProfile);
      await tap(t, LocalPt.read);
      await tap(t, LocalPt.back);
      expect(find.text(FamilyPt.profiles), findsOneWidget);
      await tap(t, 'Sol');
      await tap(t, LocalPt.journey);
      expect(find.text(entry.journey), findsNothing);
      expect(find.text(catalog.find(100)!.journey), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    },
  );
}

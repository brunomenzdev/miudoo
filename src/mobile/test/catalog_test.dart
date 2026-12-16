import 'package:flutter/widgets.dart';

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:caderno/catalog.dart';
import 'package:caderno/distribution.dart';
import 'package:caderno/journal.dart';
import 'package:caderno/pt.dart';
import 'package:caderno/recommend.dart';

import 'fixture.dart';
import 'rehearsal.dart';

String revision(int version, void Function(List<Json>) edit) {
  final data = jsonDecode(rawFixture) as Json;
  data['version'] = version;
  edit((data['entries'] as List).cast<Json>());
  return jsonEncode(data);
}

const legacy =
    '{"v":1,"rev":4,"phase":0,"seed":true,"time":5,"moments":[0,1],"open":0,"previous":1,"events":[[0,1]]}';

void main() {
  test('structural errors never supply instructions', () {
    for (final change in <void Function(List<Json>)>[
      (rows) => rows[0].remove('supervision'),
      (rows) => rows[0]['stop'] = ' ',
      (rows) => rows[0]['minutes'] = 0,
      (rows) => rows[0]['alternative'] = 12,
      (rows) => rows[1]['id'] = 0,
      (rows) => rows[1]['equivalents'] = [],
      (rows) => rows[0]['supports'] = ['steps', 'direct'],
      (rows) => rows[0]['continues'] = [0],
      (rows) => rows[0]['references'] = [''],
      (rows) => rows[0]['state'] = 'ready',
    ]) {
      expect(() => Catalog.parse(revision(2, change)), throwsFormatException);
    }
    expect(() => Catalog.parse(revision(0, (_) {})), throwsFormatException);
    expect(
      () =>
          Catalog.parse(rawFixture.replaceFirst('"schema": 1', '"schema": 3')),
      throwsFormatException,
    );
  });
  test('drafts and simulated approvals remain outside family use', () {
    final draft = Catalog.parse(rawFixture);
    expect(draft.forAudience(Audience.family), isEmpty);
    expect(draft.forAudience(Audience.simulatedRelease), isEmpty);
    expect(draft.forAudience(Audience.rehearsal), hasLength(8));
    String submitted(
      List<String> areas, {
      String reviewer = 'simulation-reviewer',
      int version = 1,
    }) => revision(2, (rows) {
      rows[0].addAll({
        'author': 'simulation-author',
        'rights': 'simulation-only',
        'references': ['simulation-only'],
        'state': 'ready',
        'reviews': [
          for (final area in areas)
            {
              'simulation': true,
              'expertise': area,
              'reviewer': reviewer,
              'competence': 'simulation-only',
              'date': '2000-01-02',
              'decision': 'approve',
              'version': version,
            },
        ],
      });
    });
    const areas = ['age', 'english'];
    expect(() => Catalog.parse(submitted(['age'])), throwsFormatException);
    expect(
      () => Catalog.parse(submitted(areas, reviewer: 'simulation-author')),
      throwsFormatException,
    );
    expect(
      () => Catalog.parse(submitted(areas, version: 2)),
      throwsFormatException,
    );
    final simulation = Catalog.parse(submitted(areas));
    expect(simulation.forAudience(Audience.simulatedRelease).single.id, 0);
    expect(simulation.forAudience(Audience.family), isEmpty);
  });

  late FakeDevice cache;
  late DateTime now;
  String? candidate;
  Distribution reopen() => Distribution(
    cache: cache,
    seed: () async => rawFixture,
    source: () async => candidate,
    clock: () => now,
  );
  late Distribution feed;
  setUp(() {
    cache = FakeDevice();
    now = DateTime.utc(2026, 12, 15);
    candidate = null;
    feed = reopen();
  });
  test(
    'a corrected edition survives restart without mutating v1 history',
    () async {
      await feed.check();
      final journal = Journal.decode(legacy);
      candidate = revision(2, (rows) {
        rows[0]
          ..['version'] = 2
          ..['name'] = 'Correção do ensaio';
      });
      await feed.check();
      candidate = null;
      final restored = reopen();
      await restored.check();
      expect(restored.entries.first.name, 'Correção do ensaio');
      expect(journal.count(restored.entries.first.id), 1);
      expect(journal.completed(0), isTrue);
      expect(journal.encode(), legacy);
      final saved = cache.raw;
      for (final invalid in [
        '{',
        rawFixture,
        revision(3, (rows) => rows[0]['name'] = 'sem versão'),
        revision(3, (rows) {
          rows[0]
            ..['version'] = 3
            ..['routine'] = 'Descanso';
        }),
        revision(3, (rows) {
          rows[0]
            ..['version'] = 3
            ..['group'] = 'rest';
        }),
      ]) {
        candidate = invalid;
        await restored.check();
        expect(restored.rejected, isTrue);
        expect(cache.raw, saved);
        expect(restored.version, 2);
      }
    },
  );
  test(
    'before expiry reconnect withdraws suggestion even with reordered keys',
    () async {
      await feed.check();
      final j = Journal.start(Phase.breeze, true);
      expect(j.suggest(feed.entries)!.id, 0);
      now = now.add(const Duration(days: 6));
      candidate = revision(2, (rows) {
        rows[0] = Map.fromEntries(rows[0].entries.toList().reversed)
          ..['state'] = 'suspended'
          ..['signals'] = [
            {
              'version': 1,
              'issue': 'simulation',
              'triage': 'simulation',
              'action': 'suspend',
            },
          ];
      });
      await feed.check();
      expect(j.suggest(feed.entries)!.id, 1);
      expect(j.alternativeFor(feed.entries.first, feed.entries)?.id, isNot(0));
      now = now.add(const Duration(days: 2));
      await feed.check();
      expect(feed.remaining, const Duration(days: 5));
      now = now.add(const Duration(days: 5));
      expect(feed.entries, isEmpty);
      await feed.check();
      expect(feed.entries, isEmpty);
      candidate = revision(3, (rows) {
        rows[0]['state'] = 'withdrawn';
        rows[1]['state'] = 'suspended';
      });
      await feed.check();
      expect(j.suggest(feed.entries)!.id, 2);
      expect(feed.entries.where((e) => e.chapter == 0), isEmpty);
      now = now.subtract(const Duration(minutes: 1));
      expect(feed.entries, isEmpty);
    },
  );
  test('interrupted activation cannot reopen a known suspension', () async {
    await feed.check();
    final original = cache.raw;
    candidate = revision(2, (rows) => rows[0]['state'] = 'suspended');
    cache.unavailable = true;
    await expectLater(feed.check(), throwsStateError);
    expect(cache.raw, original);
    expect(feed.entries, isEmpty);
    candidate = null;
    cache.unavailable = false;
    now = now.add(const Duration(days: 6));
    await feed.check();
    expect(feed.remaining, const Duration(days: 1));
    expect(feed.version, 2);
    expect(feed.entries.any((e) => e.id == 0), isFalse);
  });
  testWidgets(
    'resume, previous choice and summary cannot reopen withdrawn instructions',
    (t) async {
      final w = Walk(t);
      w.device.raw = legacy;
      await w.launch();
      expect(find.text(catalog.first.care), findsOneWidget);
      w.candidate = revision(2, (rows) {
        rows[0]['state'] = 'suspended';
        rows[1]['state'] = 'withdrawn';
      });
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(find.text(Pt.previousChoice), findsNothing);
      expect(find.text(Pt.missing(moments.first)), findsOneWidget);
      expect(find.text(Pt.unavailable), findsNothing);
      expect(find.text(catalog.first.care), findsNothing);
      await w.tap(summary);
      expect(find.text(Pt.finished), findsOneWidget);
      expect(find.text(Pt.gapInGroup), findsOneWidget);
      expect(find.text(catalog.first.name), findsNothing);
      expect(w.device.raw, legacy);
      await w.tap(back);
      await w.tap(later);
      expect(w.device.data.total, 2);
    },
  );
  testWidgets('long revised instructions reflow and expire during reading', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 480);
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    const title =
        'Um título de ensaio muito mais comprido para testar a quebra de linha';
    const translation =
        'Esta tradução de teste ocupa várias linhas para verificar a leitura ampliada sem cortes.';
    final w = Walk(t);
    w.candidate = revision(2, (rows) {
      rows.first
        ..['version'] = 2
        ..['name'] = title
        ..['translation'] = translation;
    });
    await w.start(0);
    expect(find.text(title), findsOneWidget);
    await w.tap(Pt.viewActivity);
    expect(find.text(translation), findsOneWidget);
    await w.tap(supports.last);
    expect(find.text(catalog.first.care), findsOneWidget);
    w.now = w.now.add(Distribution.lifetime);
    await t.pump(Distribution.lifetime);
    await t.pumpAndSettle();
    expect(find.text(Pt.expired), findsOneWidget);
    expect(find.text(translation), findsNothing);
    await w.tap(summary);
    await w.tap(back);
    expect(find.text(translation), findsNothing);
    expect(w.device.data.events, isEmpty);
  });
  testWidgets(
    'a retry crossing the seven-day boundary cannot show stale care',
    (t) async {
      final w = Walk(t);
      await w.start(0);
      w.device.unavailable = true;
      await w.tap(Pt.viewActivity);
      w.now = w.now.add(Distribution.lifetime);
      await t.pump(Distribution.lifetime);
      w.device.unavailable = false;
      await w.tap(retry);
      expect(find.text(Pt.expired), findsOneWidget);
      expect(find.text(catalog.first.care), findsNothing);
      await w.tap(summary);
      expect(find.text(Pt.doneChapter), findsOneWidget);
      await w.tap(home);
      w.candidate = revision(2, (rows) => rows[0]['state'] = 'suspended');
      await w.tap(Pt.reload);
      expect(find.text(catalog[1].care), findsOneWidget);
    },
  );
}

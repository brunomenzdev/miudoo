import 'dart:convert';
import 'dart:io';

import 'package:caderno/catalog.dart';
import 'package:caderno/distribution.dart';

import 'rehearsal.dart';

import 'package:caderno/coverage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final raw = File('android/app/src/debug/assets/internal.json')
      .readAsStringSync();
  test(
    'a staged withdrawal survives failed activation and offline restart',
    () async {
      final cache = FakeDevice(), stage = FakeDevice();
      var now = DateTime.utc(2026, 12, 1);
      final data = jsonDecode(raw);
      data['version'] = 2;
      data['entries'][0]['state'] = 'withdrawn';
      String? online;
      Distribution open() => Distribution(
        internal: true,
        cache: cache,
        stage: stage,
        clock: () => now,
        seed: () async => raw,
        source: () async => null,
        validateOnline: () async =>
            online == null ? null : (raw: online, verified: now),
      );
      final feed = open();
      await feed.check();
      expect(feed.entries.first.id, 100);
      cache.unavailable = true;
      online = jsonEncode(data);
      await expectLater(feed.check(background: true), throwsStateError);
      expect(feed.entries, isEmpty);
      cache.unavailable = false;
      online = null;
      now = now.add(const Duration(days: 6));
      final restored = open();
      await restored.check();
      expect(restored.entries.first.id, 101);
      expect(restored.remaining, const Duration(days: 1));
      now = now.add(const Duration(days: 1));
      expect(restored.entries, isEmpty);
      online = raw;
      await restored.check();
      expect(restored.rejected, isTrue);
      expect(restored.entries, isEmpty);
      online = jsonEncode(data);
      await restored.check();
      expect(restored.entries.first.id, 101);
      expect(restored.remaining, const Duration(days: 7));
      now = now.subtract(const Duration(minutes: 1));
      await restored.check();
      expect(restored.entries, isEmpty);
    },
  );
  test(
    'internal free feed survives restart, blocks replay and expires',
    () async {
      final cache = FakeDevice();
      var now = DateTime.utc(2026, 12, 1);
      String? candidate;
      Distribution open() => Distribution(
        cache: cache,
        seed: () async => raw,
        source: () async => candidate,
        clock: () => now,
        internal: true,
      );
      var feed = open();
      await feed.check();
      expect(feed.entries, hasLength(16));
      expect(feed.entries.every((e) => e.access == Access.free), isTrue);
      final data = jsonDecode(raw);
      data['version'] = 2;
      data['entries'][0]['state'] = 'withdrawn';
      candidate = jsonEncode(data);
      await feed.check();
      expect(feed.entries.first.id, 101);
      feed = open();
      candidate = raw;
      now = now.add(const Duration(days: 6));
      await feed.check();
      expect(feed.rejected, isTrue);
      expect(feed.entries.first.id, 101);
      now = now.add(const Duration(days: 1));
      expect(feed.entries, isEmpty);
      data['version'] = 3;
      candidate = jsonEncode(data);
      await feed.check();
      expect(feed.entries.first.id, 101);
    },
  );
  test('eight internal journeys with independent alternatives and no family release', () {
    final catalog = Catalog.parse(raw);
    final report = auditInternalStructure(catalog);
    expect(report.gaps, isEmpty);
    expect(report.counts, {Access.free: 16, Access.subscription: 16});
    final rows = catalog.entries;
    expect(rows.map((e) => e.journey).toSet(), hasLength(8));
    expect(rows.map((e) => e.group).toSet(), hasLength(16));
    expect(rows.map((e) => e.en).toSet(), hasLength(32));
    for (final e in rows) {
      expect(e.id, greaterThan(7));
      expect(e.state, Editorial.draft);
      expect(e.equivalents.single, e.alternative);
    }
    expect(catalog.forAudience(Audience.family), isEmpty);
    expect(auditCoverage(catalog).counts, {
      Access.free: 0,
      Access.subscription: 0,
    });
  });
  test('suspension leaves an incomplete group even with another accessible activity', () {
    final data = jsonDecode(raw);
    data['entries'][0]['state'] = 'suspended';
    final report = auditInternalStructure(Catalog.parse(jsonEncode(data)));
    expect(report.counts[Access.free], 15);
    expect(report.gaps.single, contains('moment-0'));
  });
}

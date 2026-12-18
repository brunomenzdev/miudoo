import 'dart:convert';
import 'dart:io';

import 'package:caderno/catalog.dart';
import 'package:caderno/coverage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final raw = File('assets/internal.json').readAsStringSync();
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

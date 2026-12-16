import 'dart:convert';
import 'dart:io';

import 'package:caderno/catalog.dart';
import 'package:caderno/coverage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final raw = File('assets/catalog.json').readAsStringSync();

  test('draft journeys cannot fill an age band or a paid requirement', () {
    final catalog = Catalog.parse(raw);
    final report = auditCoverage(catalog);
    expect(report.counts, {Access.free: 0, Access.subscription: 0});
    expect(report.gaps, hasLength(8));
    final free = auditCoverage(catalog, freeOnly: true);
    expect(free.counts, {Access.free: 0});
    expect(free.gaps, hasLength(4));
  });

  test('a single remaining option cannot cover an essential group', () {
    expect(rehearsalGaps(Catalog.parse(raw)), isEmpty);
    final data = jsonDecode(raw);
    data['entries'][1]['state'] = 'suspended';
    final incomplete = Catalog.parse(jsonEncode(data));
    expect(rehearsalGaps(incomplete).single, contains('dawn'));
  });

  test('a simulated subscription journey cannot complete the free tier', () {
    final data = jsonDecode(raw);
    for (final entry in (data['entries'] as List).take(4)) {
      entry.addAll({
        'phaseKey': '6-11',
        'access': 'subscription',
        'state': 'ready',
        'author': 'simulation-author',
        'rights': 'simulation-only',
        'references': ['simulation-only'],
        'reviews': [
          for (final domain in ['age', 'english'])
            {
              'simulation': true,
              'expertise': domain,
              'reviewer': 'simulation-reviewer',
              'competence': 'simulation-only',
              'decision': 'approve',
              'version': 1,
              'date': '2000-01-01',
            },
        ],
      });
    }
    final report = auditCoverage(Catalog.parse(jsonEncode(data)));
    expect(report.counts, {Access.free: 0, Access.subscription: 4});
    expect(report.gaps, hasLength(7));
    expect(report.gaps.first, contains('6-11 meses / gratuito'));
  });

  test('a matching duration cannot supply the required alternative', () {
    final data = jsonDecode(raw);
    data['entries'][1]['minutes'] = data['entries'][0]['minutes'];
    expect(
      rehearsalGaps(Catalog.parse(jsonEncode(data))).single,
      contains('duração diferente'),
    );
  });
}

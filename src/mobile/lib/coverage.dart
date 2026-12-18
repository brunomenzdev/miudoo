import 'catalog.dart';

const _ageBands = ['6-11', '12-23', '24-35', '36-47'];

// Audit the English launch plan independently of what the rehearsal can open.
typedef Coverage = ({Map<Access, int> counts, List<String> gaps});

Coverage auditCoverage(Catalog catalog, {bool freeOnly = false}) =>
    _audit(catalog.forAudience(Audience.simulatedRelease), freeOnly);

Coverage auditInternalStructure(Catalog catalog) =>
    _audit(catalog.forAudience(Audience.rehearsal), false);

Coverage _audit(Iterable<Entry> candidates, bool freeOnly) {
  final tiers = [Access.free, if (!freeOnly) Access.subscription];
  final counts = {for (final tier in tiers) tier: 0};
  final gaps = <String>[];
  final english = candidates.where((e) => e.discipline == 'english');
  for (final phase in _ageBands) {
    final entries = english.where((e) => e.phaseKey == phase);
    final free = entries.where((e) => e.access == Access.free);
    for (final tier in tiers) {
      final label = tier == Access.free ? 'gratuito' : 'assinatura';
      final path = '$phase meses / $label';
      final batch = entries.where((e) => e.access == tier);
      counts[tier] = counts[tier]! + batch.map((e) => e.id).toSet().length;
      final journeys = batch.map((e) => e.journey).toSet();
      if (journeys.isEmpty) gaps.add('$path sem jornada elegível');
      for (final journey in journeys) {
        final rows = batch.where((e) => e.journey == journey);
        final name = '$path / $journey';
        if (tier == Access.subscription) {
          if (free.any((e) => e.journey == journey)) {
            gaps.add('$name repete a jornada gratuita');
          }
          final goals = free.map((e) => e.goal).toSet();
          if (rows.every((e) => goals.contains(e.goal))) {
            gaps.add('$name sem objetivo adicional');
          }
        }
        gaps.addAll(journeyGaps(rows, name));
      }
    }
  }
  return (counts: counts, gaps: gaps);
}

Iterable<String> rehearsalGaps(Catalog catalog, {bool freeOnly = false}) sync* {
  final samples = catalog.entries.where(
    (e) =>
        e.discipline == 'english' &&
        e.available &&
        (!freeOnly || e.access == Access.free) &&
        !_ageBands.contains(e.phaseKey),
  );
  for (final (phase, access, journey)
      in samples.map((e) => (e.phaseKey, e.access, e.journey)).toSet()) {
    final rows = samples.where(
      (e) => e.phaseKey == phase && e.access == access && e.journey == journey,
    );
    yield* journeyGaps(rows, 'Ensaio / $phase / ${access.name} / $journey');
  }
}

// Input is one journey at a single access tier. Check this separately so
// editors can rehearse the structure even before submitting it for review.
Iterable<String> journeyGaps(Iterable<Entry> rows, String name) sync* {
  final chapters = rows.map((e) => e.chapter).toSet();
  if (chapters.length < 2) yield '$name precisa de dois capítulos';
  final routines = <String>{};
  for (final chapter in chapters) {
    final activities = rows.where((e) => e.chapter == chapter);
    final path = '$name / capítulo $chapter';
    final moments = activities.map((e) => e.routine).toSet();
    if (moments.length != 1 || !routines.add(moments.single)) {
      yield '$path precisa de uma rotina própria';
    }
    final groups = activities.map((e) => e.group).toSet();
    if (groups.length != 1) yield '$path precisa de um grupo essencial';
    for (final group in groups) {
      final options = activities.where((e) => e.group == group);
      final short = options.where(
        (e) => e.minutes <= 5 && e.materials == 'Sem materiais',
      );
      if (short.isEmpty) {
        yield '$path / $group sem opção de até 5 min sem materiais';
      } else if (!short.any(
        (a) => options.any(
          (b) =>
              a.id != b.id &&
              a.minutes != b.minutes &&
              a.equivalents.contains(b.id) &&
              b.equivalents.contains(a.id),
        ),
      )) {
        yield '$path / $group sem equivalente de duração diferente';
      }
    }
  }
}

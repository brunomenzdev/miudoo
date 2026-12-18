import 'package:caderno/weekly.dart';
import 'package:flutter_test/flutter_test.dart';

// Synthetic AV-02/03 exercise only. The application collects no cohort data.
typedef Observation = ({
  String family,
  DateTime enrolled,
  List<DateTime> practices,
  DateTime? through,
});
typedef Continuity = ({List<int> participation, int returning});

Continuity? measure(List<Observation> data) {
  final ordered = [...data]..sort((a, b) => a.enrolled.compareTo(b.enrolled));
  final cohort = <String, Observation>{};
  for (final row in ordered) {
    cohort.putIfAbsent(row.family, () => row);
    if (cohort.length == 5) break;
  }
  if (cohort.length < 5) return null;
  final participation = List.filled(4, 0);
  var returning = 0;
  for (final family in cohort.values) {
    final first = monday(family.enrolled).add(const Duration(days: 7));
    if (family.through == null ||
        family.through!.isBefore(first.add(const Duration(days: 27)))) {
      return null;
    }
    final weeks = family.practices
        .map((date) => monday(date).difference(first).inDays ~/ 7)
        .where((w) => w >= 0 && w < 4)
        .toSet();
    for (final w in weeks) {
      participation[w]++;
    }
    if (weeks.length >= 2) returning++;
  }
  return (participation: participation, returning: returning);
}

void main() {
  test(
    'AV-02 AV-03 four complete weeks, corrections and incomplete observations',
    () {
      DateTime d(int n) => DateTime.utc(2026, 12, n);
      final data = <Observation>[
        for (var i = 0; i < 6; i++)
          (
            family: 'F$i',
            enrolled: d(1 + i),
            through: d(35),
            practices: [
              d(6),
              if (i < 4) ...[d(7), d(8)],
              if (i < 3) d(21),
              d(35),
            ],
          ),
      ];
      expect(measure(data)!.participation, [4, 0, 3, 0]);
      expect(measure(data)!.returning, 3);
      data.first.practices[3] = d(9);
      expect(measure(data)!.returning, 2);
      expect(measure(data.take(4).toList()), isNull);
      data[1] = (family: 'F1', enrolled: d(2), through: d(31), practices: []);
      expect(measure(data), isNull);
    },
  );
}

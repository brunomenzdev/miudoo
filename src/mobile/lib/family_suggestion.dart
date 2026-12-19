import 'assessment.dart';
import 'catalog.dart';
import 'daily.dart';
import 'family.dart';
import 'preferences.dart';
import 'suggestion.dart';

Suggestion familySuggestion(
  Json family,
  Json child,
  List<Entry> entries,
  DateTime now,
  Daily daily,
) {
  final history = SharedHistory(child);
  final allowed = family['personalized'] == true;
  final ratings = <String, Assessment>{};
  if (allowed) {
    for (final row in child.list('events')) {
      if (row['assessment'] != null) {
        ratings[row['intent']] = Assessment.decode(row['assessment']);
      }
    }
  }
  return suggestNow(
    entries: entries,
    phase: child['phase'],
    now: now,
    events: history.events,
    preferences: Preferences.shared(child, allowed: allowed),
    ratings: ratings,
    moment: daily.moment,
    homeWithoutMaterials: family['noMaterials'] == true,
    sharedRoutines: List<String>.from(child['routines'] ?? []),
    previousDay: daily.previous,
  );
}

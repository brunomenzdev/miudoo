import 'catalog.dart';
import 'journal.dart';

extension Rehearsal on Entry {
  Phase get phase => phaseOf(id);
}

extension Selection on Journal {
  bool fits(Entry item) =>
      item.available &&
      item.access == Access.free &&
      phase == item.phase &&
      minutes >= item.minutes &&
      routines.contains(item.chapter);

  Entry? suggest(List<Entry> items) {
    final options = items.where(fits);
    return options.where((a) => !completed(a.chapter)).firstOrNull ??
        options.where((a) => a.id == rated).firstOrNull ??
        options.firstOrNull;
  }

  Entry? alternativeFor(Entry entry, List<Entry> items) {
    final candidates = items.where(
      (a) =>
          a.available &&
          a.access == entry.access &&
          a.phase == entry.phase &&
          a.id != entry.id,
    );
    return candidates
            .where((a) => entry.equivalents.contains(a.id) && fits(a))
            .firstOrNull ??
        candidates
            .where((a) => a.id == entry.alternative && fits(a))
            .firstOrNull ??
        candidates.where(fits).firstOrNull ??
        candidates.where((a) => entry.equivalents.contains(a.id)).firstOrNull ??
        candidates.where((a) => a.id == entry.alternative).firstOrNull;
  }
}

import 'assessment.dart';
import 'catalog.dart';
import 'practice.dart';
import 'preferences.dart';

enum GapReason {
  noContent,
  unavailable,
  routine,
  time,
  materials,
  readiness,
  dismissed,
  paused,
  deferred,
}

enum Reason {
  first,
  equivalent,
  next,
  variety,
  liked,
  simpler,
  repeat,
  onlyOption,
}

class Moment {
  const Moment({
    this.minutes,
    this.routine,
    this.noMaterials = false,
    this.hasMaterials = false,
    this.ready = true,
    this.simpler = false,
    this.variety = false,
    this.deferred = false,
    this.discarded = const [],
  });
  final int? minutes;
  final String? routine;
  final bool noMaterials, hasMaterials, ready, simpler, variety, deferred;
  final List<int> discarded;
  Moment adjust({
    int? minutes,
    String? routine,
    bool? noMaterials,
    bool? ready,
    bool? simpler,
    bool? variety,
    bool? deferred,
    List<int>? discarded,
  }) => Moment(
    minutes: minutes ?? this.minutes,
    routine: routine ?? this.routine,
    noMaterials: noMaterials ?? this.noMaterials,
    hasMaterials: noMaterials == null ? hasMaterials : !noMaterials,
    ready: ready ?? this.ready,
    simpler: simpler ?? this.simpler,
    variety: variety ?? this.variety,
    deferred: deferred ?? this.deferred,
    discarded: discarded ?? this.discarded,
  );
  Moment dismiss(int id) => adjust(discarded: [...discarded, id]);
  Json toJson() => {
    'minutes': ?minutes,
    'routine': ?routine,
    'noMaterials': noMaterials,
    if (hasMaterials) 'hasMaterials': true,
    'ready': ready,
    'simpler': simpler,
    'variety': variety,
    'deferred': deferred,
    'discarded': discarded,
  };
  factory Moment.decode(Json data) => Moment(
    minutes: data['minutes'],
    routine: data['routine'],
    noMaterials: data['noMaterials'],
    hasMaterials: data['hasMaterials'] ?? false,
    ready: data['ready'],
    simpler: data['simpler'],
    variety: data['variety'],
    deferred: data['deferred'],
    discarded: List<int>.unmodifiable(data['discarded']),
  );
}

class Suggestion {
  const Suggestion(this.entry, this.reason) : gap = null;
  const Suggestion.none(this.gap) : entry = null, reason = null;
  final Entry? entry;
  final GapReason? gap;
  final Reason? reason;
}

Set<String> routineSignals(
  List<Entry> entries,
  List<Practice> events,
  Map<String, Assessment> ratings,
  Preferences options,
) {
  final days = <String, Set<DateTime>>{};
  if (!options.reduced) {
    for (final e in events) {
      if (options.resetAt != null && !e.recorded.isAfter(options.resetAt!)) {
        continue;
      }
      if ((ratings[e.intent]?.score ?? 0) < 4) continue;
      final item = entries.where((a) => a.id == e.activity).firstOrNull;
      if (item != null) {
        days.putIfAbsent(item.routine, () => {}).add(e.day);
      }
    }
  }
  return days.keys.where((r) => days[r]!.length >= 2).toSet();
}

/// The caller supplies only authorized instructions. The price and access tier
/// never enter the ordering. Local demo activities have no prescribed interval.
Suggestion suggestNow({
  required List<Entry> entries,
  required String phase,
  required DateTime now,
  required List<Practice> events,
  required Preferences preferences,
  required Map<String, Assessment> ratings,
  Moment moment = const Moment(),
  String? primary,
  int? previousDay,
  bool homeWithoutMaterials = false,
  List<String> sharedRoutines = const [],
  int? preferred,
}) {
  if (moment.deferred) return const Suggestion.none(GapReason.deferred);
  if (!moment.ready) return const Suggestion.none(GapReason.readiness);
  final today = civilDay(now),
      yesterday = today.subtract(const Duration(days: 1));
  final history = events.where((event) => !event.day.isAfter(today)).toList()
    ..sort((a, b) {
      final order = b.day.compareTo(a.day);
      return order != 0 ? order : b.recorded.compareTo(a.recorded);
    });
  final latest = <int, Practice>{};
  final assessments = <int, Assessment>{};
  final likedRoutines = routineSignals(entries, history, ratings, preferences);
  for (final event in history) {
    latest.putIfAbsent(event.activity, () => event);
    if (preferences.reduced ||
        preferences.resetAt != null &&
            !event.recorded.isAfter(preferences.resetAt!)) {
      continue;
    }
    final rating = ratings[event.intent];
    if (rating == null) continue;
    assessments.putIfAbsent(event.activity, () => rating);
  }
  final garden = Garden(history, 'local');
  final limit = moment.minutes ?? 0;
  final routines = moment.routine == null
      ? preferences.routines.isEmpty
            ? sharedRoutines
            : preferences.routines
      : moment.routine == ''
      ? <String>[]
      : [moment.routine!];
  final pool = entries
      .where((e) => e.available && e.phaseKey == phase)
      .toList();
  if (pool.isEmpty) return const Suggestion.none(GapReason.noContent);
  pool.removeWhere((e) => preferences.suspended.contains(e.id));
  if (pool.isEmpty) return const Suggestion.none(GapReason.paused);
  pool.removeWhere((e) => routines.isNotEmpty && !routines.contains(e.routine));
  if (pool.isEmpty) return const Suggestion.none(GapReason.routine);
  pool.removeWhere((e) => limit > 0 && e.minutes > limit);
  if (pool.isEmpty) return const Suggestion.none(GapReason.time);
  final without =
      moment.noMaterials || homeWithoutMaterials && !moment.hasMaterials;
  pool.removeWhere((e) => without && e.materials != 'Sem materiais');
  if (pool.isEmpty) return const Suggestion.none(GapReason.materials);
  pool.removeWhere((e) => moment.discarded.contains(e.id));
  if (pool.isEmpty) return const Suggestion.none(GapReason.dismissed);
  // A new editorial version or explicit choice after the rating changes context.
  pool.removeWhere((e) {
    if (assessments[e.id]?.score != 1) return false;
    final last = latest[e.id]!;
    return last.version == e.version && ratings[last.intent]?.score == 1;
  });
  if (pool.isEmpty) return const Suggestion.none(GapReason.unavailable);
  if (preferred != null) {
    final retained = pool.where((e) => e.id == preferred).firstOrNull;
    if (retained != null) return Suggestion(retained, Reason.repeat);
  }
  bool consecutive(Entry e) =>
      latest[e.id]?.day == yesterday || e.id == previousDay;
  if (pool.any((e) => !consecutive(e))) pool.removeWhere(consecutive);
  final lastDismissed = moment.discarded.lastOrNull;
  bool equivalent(Entry e) => e.equivalents.contains(lastDismissed);
  bool difficult(Entry e) {
    final a = assessments[e.id];
    return (a?.leading ?? 0) >= 4 || [4, 5].contains(a?.participation);
  }

  int rank(Entry e) {
    if (lastDismissed != null && equivalent(e) && !moment.variety) return 0;
    if (primary != null && e.journey != primary) return 6;
    if (moment.variety && latest.containsKey(e.id)) return 5;
    if (!garden.completed(e.journey, e.chapter)) return 1;
    if (difficult(e) || assessments[e.id]?.score == 2) return 5;
    if ((assessments[e.id]?.score ?? 0) >= 4) return 2;
    if (!latest.containsKey(e.id)) return 3;
    return 4;
  }

  int historyWeight(Entry e) {
    final a = assessments[e.id];
    var weight = 3 - (a?.score ?? 3);
    if (likedRoutines.contains(e.routine)) weight--;
    if (difficult(e)) weight += 4;
    if (a?.participation == 1 && e.minutes > 1) weight--;
    if (a?.participation == 2) weight++;
    if (e.equivalents.any(
      (id) =>
          assessments[id]?.leading == 5 || assessments[id]?.participation == 5,
    )) {
      weight -= 2;
    }
    return weight;
  }

  List<int> order(Entry e) => [
    if (moment.simpler) e.minutes,
    if (moment.minutes == null && preferences.minutes > 0)
      e.minutes > preferences.minutes ? e.minutes - preferences.minutes : 0,
    rank(e),
    if (moment.minutes == null && preferences.minutes > 0)
      (e.minutes - preferences.minutes).abs(),
    if (history.isEmpty) e.materials == 'Sem materiais' ? 0 : 1,
    if (history.isEmpty) e.minutes,
    if (!preferences.reduced) historyWeight(e),
    if (moment.variety && lastDismissed != null) equivalent(e) ? 1 : 0,
    if (!preferences.reduced && history.isNotEmpty)
      latest[e.id]?.day.millisecondsSinceEpoch ?? -1,
    if (routines.length > 1)
      now.hour < 11 && e.routine == 'Ao acordar' ? -1 : 0,
    e.chapter,
    e.minutes,
    e.id,
  ];
  pool.sort((a, b) {
    final left = order(a), right = order(b);
    for (int i = 0; i < left.length; i++) {
      final diff = left[i].compareTo(right[i]);
      if (diff != 0) return diff;
    }
    return 0;
  });
  final item = pool.first;
  return Suggestion(
    item,
    consecutive(item)
        ? Reason.onlyOption
        : moment.simpler
        ? Reason.simpler
        : moment.variety
        ? Reason.variety
        : equivalent(item)
        ? Reason.equivalent
        : history.isEmpty
        ? Reason.first
        : rank(item) == 2
        ? Reason.liked
        : latest.containsKey(item.id)
        ? Reason.repeat
        : Reason.next,
  );
}

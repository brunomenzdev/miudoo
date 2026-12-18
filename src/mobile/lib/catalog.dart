import 'dart:convert';
import 'dart:collection';

enum Audience { rehearsal, simulatedRelease, family }

enum Access { free, subscription }

enum Editorial { draft, ready, suspended, withdrawn }

enum Support { direct, steps, expressions }

enum Expertise { age, english }

typedef Json = Map<String, dynamic>;

Never invalid(String field) =>
    throw FormatException('Invalid catalog field: $field');

extension on Json {
  String text(String field) {
    final value = this[field];
    if (value is! String || value.trim().isEmpty || value != value.trim()) {
      invalid(field);
    }
    return value;
  }

  String? pending(String field) =>
      containsKey(field) && this[field] == null ? null : text(field);
  int number(String field, {int min = 1}) {
    final n = this[field];
    if (n is! int || n < min) invalid(field);
    return n;
  }

  List<dynamic> list(String field) =>
      this[field] is List ? this[field] : invalid(field);
  T choice<T extends Enum>(String field, List<T> values) =>
      values.where((x) => x.name == this[field]).firstOrNull ?? invalid(field);
  List<int> links(String field) {
    final ids = list(field);
    if (ids.any((i) => i is! int || i < 0) ||
        ids.toSet().length != ids.length) {
      invalid(field);
    }
    return List.unmodifiable(ids.cast<int>());
  }
}

Json _object(dynamic value) => value is Json ? value : invalid('object');

DateTime _reviewDate(String value) {
  final date = DateTime.tryParse(value);
  if (date == null || date.toIso8601String().split('T').first != value) {
    invalid('review date');
  }
  return date;
}

class Review {
  Review._(Json data)
    : reviewer = data.text('reviewer'),
      competence = data.text('competence'),
      expertise = data.choice('expertise', Expertise.values),
      version = data.number('version'),
      date = _reviewDate(data.text('date')),
      decision = data.text('decision'),
      simulation = data['simulation'] == true {
    if (!simulation || !['approve', 'reject', 'pending'].contains(decision)) {
      invalid('simulation/decision');
    }
  }
  final String reviewer, competence, decision;
  final Expertise expertise;
  final int version;
  final DateTime date;
  final bool simulation;
}

typedef Signal = ({int version, String issue, String triage, String action});

class Entry {
  Entry._(Json data)
    : id = data.number('id', min: 0),
      version = data.number('version'),
      discipline = data.text('discipline'),
      phaseKey = data.text('phaseKey'),
      journey = data.text('journey'),
      chapter = data.number('chapter', min: 0),
      group = data.text('group'),
      routine = data.text('routine'),
      minutes = data.number('minutes'),
      materials = data.text('materials'),
      condition = data.text('condition'),
      supervision = data.text('supervision'),
      stop = data.text('stop'),
      name = data.text('name'),
      goal = data.text('goal'),
      action = data.text('action'),
      en = data.text('en'),
      translation = data.text('translation'),
      end = data.text('end'),
      cue = data.text('cue'),
      alternative = data.number('alternative', min: 0),
      equivalents = data.links('equivalents'),
      continues = data.links('continues'),
      access = data.choice('access', Access.values),
      state = data.choice('state', Editorial.values),
      author = data.pending('author'),
      rights = data.pending('rights'),
      change = data.text('change'),
      references = List.unmodifiable(
        data.list('references').map((r) {
          if (r is! String || r.trim().isEmpty) invalid('references');
          return r;
        }),
      ),
      reviews = List.unmodifiable(
        data.list('reviews').map((r) => Review._(_object(r))),
      ),
      signals = List.unmodifiable(
        data.list('signals').map((s) {
          final signal = _object(s);
          return (
            version: signal.number('version'),
            issue: signal.text('issue'),
            triage: signal.text('triage'),
            action: signal.text('action'),
          );
        }),
      ),
      supports = List.unmodifiable(
        data
            .list('supports')
            .map(
              (s) =>
                  Support.values.where((v) => v.name == s).firstOrNull ??
                  invalid('supports'),
            ),
      ),
      _content = jsonEncode(
        SplayTreeMap<String, dynamic>.of(data)
          ..remove('state')
          ..remove('signals')
          ..remove('reviews'),
      ) {
    if (supports.length != 3 || supports.toSet().length != 3) {
      invalid('supports');
    }
    if (signals.any((s) => s.version > version)) invalid('signals.version');
  }
  final int id, version, chapter, minutes, alternative;
  final String discipline,
      phaseKey,
      journey,
      group,
      routine,
      materials,
      condition,
      supervision,
      stop,
      name,
      goal,
      action,
      en,
      translation,
      end,
      cue,
      change,
      _content;
  final String? author, rights;
  final List<String> references;
  final List<Review> reviews;
  final List<Signal> signals;
  final List<Support> supports;
  final List<int> equivalents, continues;
  final Access access;
  final Editorial state;
  String get care => '$condition $supervision $stop';
  ({String en, String translation})? get variation {
    final words = cue.split(' · ');
    if (words.length != 2 ||
        words.any((s) => s.trim().isEmpty) ||
        words.first == en) {
      return null;
    }
    return (en: words.first, translation: words.last);
  }

  bool get available => state == Editorial.draft || state == Editorial.ready;
  // Only a simulated editorial gate. No real publishing path exists.
  bool get eligible =>
      state == Editorial.ready &&
      author != null &&
      rights != null &&
      references.isNotEmpty &&
      reviews.every(
        (r) =>
            r.version == version &&
            r.reviewer.toLowerCase() != author!.toLowerCase() &&
            r.decision == 'approve',
      ) &&
      Expertise.values.every((area) => reviews.any((r) => r.expertise == area));
}

class Catalog {
  Catalog._(this.version, this.entries);
  final int version;
  final List<Entry> entries;
  // Every parsed catalog is synthetic, including fixtures with mock reviews.
  Iterable<Entry> forAudience(Audience audience) => switch (audience) {
    Audience.rehearsal => entries.where((e) => e.available),
    Audience.simulatedRelease => entries.where((e) => e.eligible),
    Audience.family => const <Entry>[],
  };
  Entry? find(int? id) => entries.where((e) => e.id == id).firstOrNull;
  factory Catalog.parse(String raw) {
    final data = _object(jsonDecode(raw));
    if (data.number('schema') != 1 || data.text('mode') != 'synthetic') {
      invalid('schema/mode');
    }
    final catalog = Catalog._(
      data.number('version'),
      List.unmodifiable(
        data.list('entries').map((row) => Entry._(_object(row))),
      ),
    );
    final ids = <int>{};
    for (final e in catalog.entries) {
      if (!ids.add(e.id)) invalid('duplicate id ${e.id}');
      if (e.state == Editorial.ready && !e.eligible) {
        invalid('pending reviews for ${e.id}');
      }
      for (final link in [e.alternative, ...e.equivalents, ...e.continues]) {
        final target = catalog.find(link);
        if (target == null ||
            link == e.id ||
            target.discipline != e.discipline) {
          invalid('link ${e.id} -> $link');
        }
        if (link == e.alternative &&
            (target.access != e.access || target.phaseKey != e.phaseKey)) {
          invalid('alternative');
        }
        if (e.equivalents.contains(link) &&
            (!target.equivalents.contains(e.id) ||
                target.group != e.group ||
                target.chapter != e.chapter ||
                target.journey != e.journey ||
                target.phaseKey != e.phaseKey ||
                target.access != e.access)) {
          invalid('equivalents');
        }
      }
    }
    return catalog;
  }
  void validateUpdate(Catalog old) {
    if (version <= old.version) invalid('version');
    for (final prior in old.entries) {
      final next = find(prior.id);
      if (next == null) invalid('missing tombstone for ${prior.id}');
      if (next.version < prior.version ||
          next.version == prior.version &&
              (next._content != prior._content ||
                  !prior.available && next.available)) {
        invalid('editorial version ${prior.id}');
      }
      if ((
            next.discipline,
            next.phaseKey,
            next.journey,
            next.chapter,
            next.group,
            next.access,
          ) !=
          (
            prior.discipline,
            prior.phaseKey,
            prior.journey,
            prior.chapter,
            prior.group,
            prior.access,
          )) {
        invalid('explicit progress mapping required');
      }
    }
  }
}

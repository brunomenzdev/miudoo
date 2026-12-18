import 'dart:convert';

import 'catalog.dart';
import 'journal.dart';
import 'pt.dart' show moments, journeys;

typedef CatalogSource = Future<String?> Function();

/// A local synthetic check-in is a new catalog revision, even if only
/// verification changed. Re-reading a cached file never renews access.
class Distribution {
  Distribution({
    required this.cache,
    required this.seed,
    required this.source,
    this.internal = false,
    DateTime Function()? clock,
  }) : now = clock ?? DateTime.now;
  final Storage cache;
  final bool internal;
  final CatalogSource seed, source;
  final DateTime Function() now;
  Catalog? _current;
  ({String raw, DateTime verified})? _pending;
  DateTime? _checked;
  bool rejected = false;
  bool _checking = false;
  static const lifetime = Duration(days: 7);
  Duration get remaining {
    final checked = _checked;
    if (checked == null) return Duration.zero;
    final elapsed = now().toUtc().difference(checked);
    return elapsed.isNegative ? Duration.zero : lifetime - elapsed;
  }

  bool get expired => remaining <= Duration.zero;
  List<Entry> get entries => expired
      ? const []
      : _current
                ?.forAudience(Audience.rehearsal)
                .where((e) => e.access == Access.free)
                .toList(growable: false) ??
            const [];
  int? get version => _current?.version;

  Catalog _validate(String raw) {
    final catalog = Catalog.parse(raw);
    if (internal) {
      if (catalog.entries.length != 32) invalid('internal size');
      for (final e in catalog.entries) {
        final index = e.id - 100;
        if (index < 0 ||
            index >= 32 ||
            e.discipline != 'english' ||
            e.phaseKey !=
                const ['6-11', '12-23', '24-35', '36-47'][index ~/ 8] ||
            e.access != (index % 8 < 4 ? Access.free : Access.subscription) ||
            e.chapter != index ~/ 2 % 2 ||
            e.group != 'moment-${index ~/ 2}' ||
            e.equivalents.length != 1 ||
            e.equivalents.single != (e.id ^ 1)) {
          invalid('unmapped internal identity');
        }
      }
      return catalog;
    }
    for (final entry in catalog.entries) {
      final chapter = recordedChapters[entry.id];
      if (chapter == null ||
          entry.discipline != 'english' ||
          entry.access != Access.free ||
          entry.phaseKey != phaseOf(entry.id).key ||
          chapter != entry.chapter ||
          entry.group != groups[chapter] ||
          entry.routine != moments[chapter] ||
          entry.journey != journeys[phaseOf(entry.id).index]) {
        invalid('unmapped rehearsal identity ${entry.id}');
      }
    }
    return catalog;
  }

  Future<void> check() async {
    if (_checking) throw StateError('Concurrent catalog check');
    _checking = true;
    rejected = false;
    _current = null;
    _checked = null;
    try {
      final previous = await cache.read();
      Catalog? catalog;
      DateTime? checked;
      String? active;
      if (previous != null) {
        final saved = jsonDecode(previous) as Json;
        active = saved['catalog'] as String;
        catalog = _validate(active);
        checked = DateTime.parse(saved['verified'] as String).toUtc();
      }
      String? update;
      if (previous == null) {
        active = await seed();
        if (active != null) {
          catalog = _validate(active);
          update = active;
        }
      }
      // Hold a validated replacement through a failed write. A disappearing
      // inbox must not reopen instructions known to be suspended.
      final retry = _pending;
      if (retry != null && retry.raw != active) {
        final pending = _validate(retry.raw);
        if (catalog != null) pending.validateUpdate(catalog);
        update = retry.raw;
        catalog = pending;
      }
      try {
        final candidate = await source();
        if (candidate != null) {
          final next = _validate(candidate);
          if (catalog == null || next.version > catalog.version) {
            if (catalog != null) next.validateUpdate(catalog);
            update = candidate;
          } else if (next.version < catalog.version ||
              candidate != (update ?? active)) {
            rejected = true;
          }
        }
      } catch (_) {
        rejected = true;
      }

      if (update != null) {
        final next = _validate(update);
        final time = retry != null && retry.raw == update
            ? retry.verified
            : now().toUtc();
        _pending = (raw: update, verified: time);
        final value = jsonEncode({
          'verified': time.toIso8601String(),
          'catalog': update,
        });
        try {
          await cache.replace(previous, value);
        } catch (_) {
          // An interrupted acknowledgment may have followed a durable replacement.
        }
        if (await cache.read() != value) {
          throw StateError('Catalog write was not confirmed');
        }
        catalog = next;
        checked = time;
      }
      _pending = null;
      _current = catalog;
      _checked = checked;
    } finally {
      _checking = false;
    }
  }
}

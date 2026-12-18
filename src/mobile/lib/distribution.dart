import 'dart:convert';

import 'catalog.dart';
import 'journal.dart';
import 'test_service.dart' show Validation;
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
    this.validateOnline,
    this.stage,
    DateTime Function()? clock,
  }) : now = clock ?? DateTime.now;
  final Storage cache;
  final Storage? stage;
  final Future<Validation?> Function()? validateOnline;
  final bool internal;
  final CatalogSource seed, source;
  final DateTime Function() now;
  Catalog? _current;
  ({String raw, DateTime verified})? _pending;
  DateTime? _checked;
  bool rejected = false;
  bool _checking = false;
  bool get checking => _checking;
  static const lifetime = Duration(days: 7);
  Duration get remaining {
    final checked = _checked;
    if (checked == null) return Duration.zero;
    final elapsed = now().toUtc().difference(checked);
    return elapsed.isNegative ? Duration.zero : lifetime - elapsed;
  }

  bool get expired => remaining <= Duration.zero;
  List<Entry> get entries => authorized(additional: false);
  List<Entry> authorized({required bool additional}) => expired
      ? const []
      : _current
                ?.forAudience(Audience.rehearsal)
                .where((e) => e.access == Access.free || internal && additional)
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

  Future<void> check({
    bool background = false,
    void Function()? onInvalidate,
  }) async {
    if (_checking) throw StateError('Concurrent catalog check');
    _checking = true;
    rejected = false;
    if (!background) {
      _current = null;
      _checked = null;
    }
    try {
      final previous = await cache.read();
      final staged = await stage?.read();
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
      DateTime? receipt;
      // A verified replacement takes precedence after an interrupted activation,
      // even when the service is now unreachable.
      if (staged != null && staged != previous) {
        final saved = jsonDecode(staged) as Json;
        final raw = saved['catalog'] as String;
        final next = _validate(raw);
        final stamp = DateTime.parse(saved['verified'] as String).toUtc();
        if (catalog != null && raw != active) next.validateUpdate(catalog);
        if (checked != null && stamp.isBefore(checked)) {
          invalid('stage rollback');
        }
        update = raw;
        catalog = next;
        receipt = stamp;
      }
      if (previous == null && update == null) {
        active = await seed();
        if (active != null) {
          catalog = _validate(active);
          update = active;
        }
      }
      // Hold a validated replacement through a failed write. A disappearing
      // inbox must not reopen instructions known to be suspended.
      final retry = _pending;
      if (retry != null && retry.raw != (update ?? active)) {
        final pending = _validate(retry.raw);
        if (catalog != null) pending.validateUpdate(catalog);
        update = retry.raw;
        catalog = pending;
        receipt = retry.verified;
      }
      try {
        final validation = await validateOnline?.call();
        final candidate = validation?.raw ?? await source();
        if (candidate != null) {
          final next = _validate(candidate);
          final instant = validation?.verified;
          final floor = receipt ?? checked;
          if (instant != null &&
              (instant.isAfter(now().toUtc()) ||
                  floor != null && instant.isBefore(floor))) {
            invalid('verification time');
          }
          if (catalog == null || next.version > catalog.version) {
            if (catalog != null) next.validateUpdate(catalog);
            update = candidate;
            receipt = instant;
          } else if (next.version < catalog.version ||
              candidate != (update ?? active)) {
            rejected = true;
          } else if (instant != null &&
              (floor == null || instant.isAfter(floor))) {
            update = candidate;
            receipt = instant;
          }
        }
      } catch (_) {
        rejected = true;
      }

      if (update != null) {
        final next = _validate(update);
        final time =
            receipt ??
            (retry != null && retry.raw == update
                ? retry.verified
                : now().toUtc());
        if (_current != null && _current!.version != next.version) {
          _current = null;
          _checked = null;
          onInvalidate?.call();
        }
        _pending = (raw: update, verified: time);
        final value = jsonEncode({
          'verified': time.toIso8601String(),
          'catalog': update,
        });
        if (stage != null && staged != value) {
          try {
            await stage!.replace(staged, value);
          } catch (_) {
            // Read back before deciding whether activation is safe.
          }
          if (await stage!.read() != value) {
            throw StateError('Catalog not staged');
          }
        }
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
    } catch (_) {
      _current = null;
      _checked = null;
      rethrow;
    } finally {
      _checking = false;
    }
  }
}

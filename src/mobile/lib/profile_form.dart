import 'package:material_ui/material_ui.dart';

import 'catalog.dart';
import 'field.dart';
import 'history_view.dart';
import 'local_book.dart';
import 'local_pt.dart';
import 'preferences.dart';
import 'suggestion.dart';
import 'pt.dart' show supports;
import 'journal.dart';

class ProfileForm extends StatefulWidget {
  const ProfileForm({
    super.key,
    required this.book,
    required this.now,
    required this.entries,
    required this.save,
    required this.clear,
  });
  final LocalBook book;
  final DateTime Function() now;
  final List<Entry> entries;
  final void Function(String, String, Preferences) save;
  final VoidCallback clear;
  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  LocalBook get book => widget.book;
  late final name = TextEditingController(text: book.name);
  late final birth = TextEditingController(
    text: book.preferences.birth?.toString() ?? '',
  );
  late String phase = book.phaseAt(widget.now());
  late bool automatic = book.preferences.automatic;
  late bool useBirth = book.preferences.birth != null;
  late int minutes = book.preferences.minutes;
  late Support? support = book.preferences.support;
  late bool reduced = book.preferences.reduced;
  late DateTime? resetAt = book.preferences.resetAt;
  late final routines = book.preferences.routines.toSet();
  late final suspended = book.preferences.suspended.toSet();
  bool expanded = false, finishing = false;
  String? error;
  Future<void> pending = Future.value();

  @override
  void dispose() {
    name.dispose();
    birth.dispose();
    super.dispose();
  }

  Preferences options() {
    final month = useBirth ? BirthMonth.parse(birth.text, widget.now()) : null;
    return Preferences(
      birth: month,
      automatic: automatic && month != null,
      minutes: minutes,
      support: support,
      reduced: reduced,
      resetAt: resetAt,
      routines: routines.toList(),
      suspended: suspended.toList(),
    );
  }

  void change(VoidCallback edit) {
    if (finishing) return;
    setState(() {
      error = null;
      edit();
    });
    Preferences prefs;
    try {
      prefs = options();
    } on FormatException {
      return;
    }
    if (automatic) phase = prefs.phase(phase, widget.now());
    if (book.ready) return;
    final draftName = name.text;
    final draftPhase = phase;
    pending = pending.then((_) async {
      try {
        if (book.uncertain && await book.retry() != Outcome.saved) {
          throw StateError('Unresolved draft');
        }
        if (await book.saveDraft(draftName, draftPhase, prefs) !=
            Outcome.saved) {
          throw StateError('Draft not saved');
        }
      } catch (_) {
        if (mounted) {
          setState(() {
            error = LocalPt.draftError;
          });
        }
      }
    });
  }

  Future<void> submit() async {
    if (finishing) return;
    Preferences prefs;
    try {
      prefs = options();
    } on FormatException {
      setState(() {
        error = LocalPt.invalidBirth;
      });
      return;
    }
    if (name.text.trim().isEmpty || phase.isEmpty) {
      setState(() {
        error = LocalPt.invalid;
      });
      return;
    }
    finishing = true;
    await pending;
    if (!mounted) return;
    if (book.uncertain && await book.retry() != Outcome.saved) {
      if (mounted) {
        setState(() {
          finishing = false;
          error = LocalPt.draftError;
        });
      }
      return;
    }
    if (mounted) {
      widget.save(name.text, prefs.phase(phase, widget.now()), prefs);
    }
  }

  @override
  Widget build(BuildContext context) {
    final inferred = routineSignals(
      widget.entries,
      book.events,
      book.ratings,
      Preferences(reduced: reduced, resetAt: resetAt),
    );
    final available = widget.entries
        .where((e) => e.phaseKey == phase)
        .map((e) => e.routine)
        .toSet();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading(book.ready ? LocalPt.settings : LocalPt.start),
        gap,
        if (!book.ready) ...[
          const Text(LocalPt.intro),
          gap,
          const Text(LocalPt.loss),
          space,
        ],
        TextField(
          controller: name,
          maxLength: 48,
          onChanged: (_) => change(() {}),
          decoration: const InputDecoration(labelText: LocalPt.name),
        ),
        gap,
        label(LocalPt.phase),
        gap,
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final band in ageBands)
              control(
                LocalPt.band(band),
                () => change(() {
                  automatic = false;
                  if (phase != band) routines.clear();
                  phase = band;
                }),
                selected: band == phase,
              ),
          ],
        ),
        gap,
        control(
          useBirth ? LocalPt.removeBirth : LocalPt.birth,
          () => change(() {
            useBirth = !useBirth;
            automatic = useBirth;
            if (!useBirth) {
              birth.clear();
              if (phase == outside) phase = '';
            }
          }),
        ),
        if (useBirth) ...[
          const Text(LocalPt.birthHint),
          TextField(
            controller: birth,
            onChanged: (_) => change(() {
              routines.clear();
            }),
            maxLength: 7,
            decoration: const InputDecoration(labelText: LocalPt.birthLabel),
          ),
          control(
            LocalPt.autoPhase,
            () => change(() {
              automatic = !automatic;
            }),
            selected: automatic,
          ),
          if (phase == outside) live(LocalPt.uncovered),
        ],
        if (!book.ready)
          control(
            LocalPt.more,
            () => setState(() {
              expanded = !expanded;
            }),
            selected: expanded,
          ),
        if (expanded || book.ready) ...[
          gap,
          label(LocalPt.time),
          gap,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final n in Preferences.limits)
                control(
                  LocalPt.limit(n),
                  () => change(() {
                    minutes = n;
                  }),
                  selected: n == minutes,
                ),
            ],
          ),
          space,
          label(LocalPt.english),
          const Text(LocalPt.englishHint),
          gap,
          choices(
            [...supports, LocalPt.any],
            support?.index ?? 3,
            (i) => change(() {
              support = i == 3 ? null : Support.values[i];
            }),
          ),
          if (available.isNotEmpty) ...[
            space,
            label(LocalPt.routine),
            gap,
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in available)
                  control(
                    r,
                    () => change(() {
                      if (!routines.remove(r)) routines.add(r);
                    }),
                    selected: routines.contains(r),
                  ),
              ],
            ),
          ],
          gap,
          control(
            LocalPt.reduced,
            () => change(() {
              reduced = !reduced;
            }),
            selected: reduced,
          ),
          const Text(LocalPt.reducedHint),
          if (inferred.isNotEmpty) ...[
            label(LocalPt.signals),
            Text(inferred.join(' · ')),
          ],
          gap,
          const Text(LocalPt.resetHint),
          if (suspended.isNotEmpty) ...[
            gap,
            label(LocalPt.reactivate),
            for (final item in widget.entries.where(
              (e) => suspended.contains(e.id),
            ))
              control(
                item.name,
                () => change(() {
                  suspended.remove(item.id);
                }),
              ),
          ],
          control(
            LocalPt.reset,
            () => change(() {
              reduced = false;
              resetAt = widget.now().toUtc();
              support = null;
              minutes = 0;
              routines.clear();
              suspended.clear();
            }),
          ),
        ],
        gap,
        if (error != null) live(error!),
        control(LocalPt.save, submit, primary: true),
        if (book.ready)
          control(LocalPt.clear, () async {
            if (await confirmAction(
                  context,
                  LocalPt.clearWarning,
                  LocalPt.clear,
                ) &&
                mounted) {
              widget.clear();
            }
          }),
      ],
    );
  }
}

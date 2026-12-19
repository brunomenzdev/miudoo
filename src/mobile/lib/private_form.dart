import 'package:material_ui/material_ui.dart';

import 'assessment.dart';
import 'catalog.dart';
import 'family.dart';
import 'field.dart';
import 'local_pt.dart';
import 'preferences.dart';
import 'profile_questions.dart';
import 'pt.dart' show supports;
import 'suggestion.dart';

class PrivateForm extends StatefulWidget {
  const PrivateForm({
    super.key,
    required this.child,
    required this.entries,
    required this.allowed,
    required this.now,
    required this.save,
  });
  final Json child;
  final List<Entry> entries;
  final bool allowed;
  final DateTime Function() now;
  final void Function(int, Preferences) save;
  @override
  State<PrivateForm> createState() => _PrivateFormState();
}

class _PrivateFormState extends State<PrivateForm> {
  late final original = Preferences.shared(widget.child);
  late final int revision = widget.child['optionsRevision'];
  EnglishLevel? level;
  late Support? support = original.support;
  late final time = DurationChoice(original.minutes);
  @override
  void dispose() {
    time.input.dispose();
    super.dispose();
  }

  late bool reduced = original.reduced;
  late DateTime? reset = original.resetAt;
  late final routines = original.routines.toSet();
  late final suspended = original.suspended.toSet();

  Preferences options() => Preferences(
    level: level,
    support: level == null ? support : null,
    minutes: time.value ?? 0,
    reduced: reduced,
    resetAt: reset,
    routines: routines.toList(),
    suspended: suspended.toList(),
  );
  @override
  Widget build(BuildContext context) {
    final available = widget.entries
        .where((e) => e.phaseKey == widget.child['phase'])
        .map((e) => e.routine)
        .toSet();
    final ratings = <String, Assessment>{
      for (final e in widget.child.list('events'))
        if (e['assessment'] != null)
          e['intent']: Assessment.decode(e['assessment']),
    };
    final inferred = routineSignals(
      widget.entries,
      SharedHistory(widget.child).events,
      ratings,
      options(),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading(LocalPt.personal, 24),
        label(widget.child['name']),
        gap,
        const Text(LocalPt.onlyMe),
        gap,
        if (level == null && support != null)
          Text(LocalPt.currentSupport(supports[support!.index])),
        label(LocalPt.english),
        LevelInput(level, (v) => setState(() => level = v)),
        gap,
        label(LocalPt.time),
        gap,
        TimeInput(time, () => setState(() {})),
        if (time.value == null) live(LocalPt.invalidMinutes),
        gap,
        label(LocalPt.routine),
        for (final r in {...available, ...routines})
          control(
            r,
            () => setState(() {
              if (!routines.remove(r)) {
                routines.add(r);
              }
            }),
            selected: routines.contains(r),
          ),
        if (widget.allowed) ...[
          control(
            LocalPt.reduced,
            () => setState(() => reduced = !reduced),
            selected: reduced,
          ),
          const Text(LocalPt.reducedHint),
          if (inferred.isNotEmpty) ...[
            label(LocalPt.signals),
            Text(inferred.join(' · ')),
          ],
        ],
        if (suspended.isNotEmpty) ...[
          label(LocalPt.reactivate),
          for (final item in widget.entries.where(
            (e) => suspended.contains(e.id),
          ))
            control(item.name, () => setState(() => suspended.remove(item.id))),
        ],
        gap,
        const Text(LocalPt.resetHint),
        control(
          LocalPt.reset,
          () => setState(() {
            time.selected = 0;
            time.input.clear();
            level = null;
            support = null;
            reduced = false;
            routines.clear();
            suspended.clear();
            reset = widget.now().toUtc();
          }),
        ),
        control(
          LocalPt.saveOptions,
          time.value == null ? null : () => widget.save(revision, options()),
          primary: true,
        ),
      ],
    );
  }
}

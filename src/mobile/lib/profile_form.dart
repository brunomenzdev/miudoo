import 'package:material_ui/material_ui.dart';

import 'catalog.dart';
import 'field.dart';
import 'history_view.dart';
import 'local_book.dart';
import 'local_pt.dart';
import 'preferences.dart';
import 'suggestion.dart';
import 'profile_questions.dart';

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
  late final birth = BirthChoice(book.preferences.birth);
  late String phase = book.phaseAt(widget.now());
  late bool useBirth = book.preferences.birth != null;
  late bool automatic = book.preferences.automatic;
  late final time = DurationChoice(book.preferences.minutes);
  late EnglishLevel? level = book.preferences.level;
  late Support? legacy = book.preferences.support;
  late bool reduced = book.preferences.reduced;
  late DateTime? resetAt = book.preferences.resetAt;
  late final routines = book.preferences.routines.toSet();
  late final suspended = book.preferences.suspended.toSet();
  String? error;
  @override
  void dispose() {
    name.dispose();
    time.input.dispose();
    super.dispose();
  }

  void change(VoidCallback edit) => setState(() {
    error = null;
    edit();
  });

  void submit() {
    if (name.text.trim().isEmpty) {
      setState(() => error = LocalPt.invalid);
      return;
    }
    if (time.value == null) {
      setState(() => error = LocalPt.invalidMinutes);
      return;
    }
    try {
      final prefs = Preferences(
        birth: useBirth ? birth.read(widget.now()) : null,
        automatic: useBirth && automatic,
        minutes: time.value!,
        level: level,
        support: level == null ? legacy : null,
        reduced: reduced,
        resetAt: resetAt,
        routines: routines.toList(),
        suspended: suspended.toList(),
      );
      widget.save(name.text, prefs.phase(phase, widget.now()), prefs);
    } on FormatException {
      setState(() => error = LocalPt.invalidBirth);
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
        heading(LocalPt.settings),
        gap,
        NicknameInput(name, () => change(() {})),
        gap,
        if (useBirth)
          BirthInput(
            birth,
            widget.now(),
            () => change(() {
              automatic = true;
              try {
                final next = birth.read(widget.now()).phase(widget.now());
                if (next != phase) routines.clear();
                phase = next;
              } on FormatException {
                error = LocalPt.invalidBirth;
              }
            }),
          ),
        control(
          useBirth ? LocalPt.removeBirth : LocalPt.birth,
          () => change(() {
            useBirth = !useBirth;
            automatic = useBirth;
            if (!useBirth) {
              birth.month = null;
              birth.year = null;
            }
          }),
        ),
        if (!useBirth) ...[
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
        ],
        space,
        label(LocalPt.time),
        gap,
        TimeInput(time, () => change(() {})),
        space,
        label(LocalPt.english),
        gap,
        LevelInput(level, (v) => change(() => level = v)),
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
            level = null;
            legacy = null;
            time.selected = 0;
            time.input.clear();
            routines.clear();
            suspended.clear();
          }),
        ),
        gap,
        if (error != null) live(error!),
        control(LocalPt.save, submit, primary: true),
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

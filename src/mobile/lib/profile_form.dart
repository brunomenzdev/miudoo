import 'package:material_ui/material_ui.dart';

import 'distribution.dart';
import 'explore_art.dart';
import 'field.dart';
import 'history_view.dart';
import 'journal.dart';
import 'local_book.dart';
import 'local_pt.dart';
import 'preferences.dart';
import 'profile_draft.dart';
import 'profile_questions.dart';
import 'profile_print.dart';
import 'routine_scene.dart';
import 'suggestion.dart';

class ProfileForm extends StatefulWidget {
  const ProfileForm({
    super.key,
    required this.book,
    required this.feed,
    required this.topic,
    required this.changes,
    required this.save,
  });
  final LocalBook book;
  final Distribution feed;
  final ProfileTopic topic;
  final Listenable changes;
  final Future<Outcome> Function(String, String, Preferences) save;

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  LocalBook get book => widget.book;
  Distribution get feed => widget.feed;
  ProfileTopic get topic => widget.topic;
  late final draft = ProfileDraft(topic, book, feed.now());
  final issue = GlobalKey();
  final issueFocus = FocusNode();
  String? error;
  bool busy = false, reload = false, conflict = false, closing = false;
  bool get blocked => busy || reload || book.uncertain;
  bool get reset => topic == ProfileTopic.reset;
  Set<String> get available => feed.entries
      .where((e) => e.phaseKey == draft.phase)
      .map((e) => e.routine)
      .toSet();

  @override
  void initState() {
    super.initState();
    widget.changes.addListener(refresh);
  }

  @override
  void dispose() {
    widget.changes.removeListener(refresh);
    draft.dispose();
    issueFocus.dispose();
    super.dispose();
  }

  void refresh() {
    if (blocked) return;
    setState(() {
      if (draft.refreshPhase(book, feed.now()) &&
          (draft.child || topic == ProfileTopic.routines)) {
        error = LocalPt.calendarChanged;
      }
    });
  }

  void change(VoidCallback update) => setState(() {
    error = null;
    update();
  });

  void report(String message) {
    setState(() {
      busy = false;
      error = message;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || issue.currentContext == null) return;
      issueFocus.requestFocus();
      Scrollable.ensureVisible(issue.currentContext!, alignment: .4);
    });
  }

  Future<void> cancel() async {
    if (blocked || closing) return;
    closing = true;
    final leave =
        reset ||
        !draft.changed(book) ||
        await confirmAction(context, LocalPt.discardQuestion, LocalPt.discard);
    closing = false;
    if (mounted && leave) Navigator.pop(context, false);
  }

  Future<void> recover() async {
    reload = true;
    try {
      await book.load();
    } catch (_) {
      if (mounted) report(LocalPt.reloadProfile);
      return;
    }
    if (!mounted) return;
    reload = false;
    if (!book.ready || book.open != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text(LocalPt.profileChanged)));
      Navigator.pop(context, false);
      return;
    }
    conflict = true;
    draft.reconcile(book, feed.now());
    report(LocalPt.profileConflict);
  }

  Future<void> submit() async {
    if (busy || closing) return;
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      error = null;
    });
    if (reload) {
      await recover();
      return;
    }
    try {
      final Outcome result;
      if (book.uncertain) {
        result = await book.retry();
      } else {
        final now = feed.now();
        if (draft.refreshPhase(book, now) &&
            (draft.child || topic == ProfileTopic.routines)) {
          report(LocalPt.calendarChanged);
          return;
        }
        if (draft.nickname(book).isEmpty) {
          report(LocalPt.invalid);
          return;
        }
        if (topic == ProfileTopic.time && draft.time.value == null) {
          report(
            draft.time.selected == null ? LocalPt.pick : LocalPt.invalidMinutes,
          );
          return;
        }
        if (draft.child && draft.useBirth && draft.automatic) {
          final next = draft.birth.read(now).phase(now);
          if (next != draft.phase) {
            draft.phase = next;
            report(LocalPt.calendarChanged);
            return;
          }
        }
        if (!draft.changed(book)) {
          Navigator.pop(context, false);
          return;
        }
        if (draft.editsRoutines &&
            draft.routines.any(
              (r) =>
                  !available.contains(r) &&
                  (draft.child || !book.preferences.routines.contains(r)),
            )) {
          report(LocalPt.reviewRoutines);
          return;
        }
        final options = draft.options(book, now);
        result = await widget.save(
          draft.nickname(book),
          options.phase(draft.child ? draft.phase : book.phase, now),
          options,
        );
      }
      if (!mounted) return;
      switch (result) {
        case Outcome.saved:
          Navigator.pop(context, true);
        case Outcome.retry:
          report(LocalPt.uncertainProfile);
        case Outcome.conflict:
          await recover();
      }
    } on FormatException {
      if (mounted) report(LocalPt.invalidBirth);
    } catch (_) {
      if (mounted) {
        report(book.uncertain ? LocalPt.uncertainProfile : LocalPt.error);
      }
    }
  }

  String get title => switch (topic) {
    ProfileTopic.child => LocalPt.aboutChild(book.name),
    ProfileTopic.time => LocalPt.dailyTime,
    ProfileTopic.english => LocalPt.myEnglish,
    ProfileTopic.routines => LocalPt.routine,
    ProfileTopic.personalization => LocalPt.customization,
    ProfileTopic.paused => LocalPt.pausedActivities,
    ProfileTopic.reset => LocalPt.reset,
  };

  List<Widget> routines() {
    final other = draft.routines.difference(available);
    Widget row(String value) =>
        _check(value, draft.routines.contains(value), () {
          if (!draft.routines.remove(value)) draft.routines.add(value);
        }, routine: available.contains(value) ? value : null);
    return [
      if (available.isEmpty) const Text(LocalPt.noRoutines),
      for (final r in available) row(r),
      if (other.isNotEmpty) ...[
        gap,
        label(LocalPt.oldRoutines),
        for (final r in other) row(r),
      ],
    ];
  }

  Widget _check(
    String text,
    bool value,
    VoidCallback update, {
    String? routine,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: choiceRow(
      context,
      text,
      () => change(update),
      selected: value,
      multiple: true,
      art: routine == null
          ? null
          : ExploreIllustration(RoutineScene.from(routine)),
      detail: topic == ProfileTopic.paused ? routine : null,
    ),
  );

  List<Widget> fields() {
    switch (topic) {
      case ProfileTopic.child:
        return [
          NicknameInput(draft.name, () => change(() {})),
          gap,
          if (draft.useBirth) ...[
            BirthInput(
              draft.birth,
              feed.now(),
              () => change(() {
                try {
                  draft.updateBirth(feed.now());
                } on FormatException {
                  error = LocalPt.invalidBirth;
                }
              }),
              showCheck: true,
            ),
            if (draft.automatic &&
                draft.birth.year != null &&
                draft.birth.month != null &&
                error != LocalPt.invalidBirth) ...[
              gap,
              label(LocalPt.band(draft.phase)),
              const Text(LocalPt.autoAge),
            ],
          ],
          control(
            draft.useBirth ? LocalPt.removeBirth : LocalPt.birth,
            () => change(draft.toggleBirth),
          ),
          if (!draft.useBirth) ...[
            gap,
            label(LocalPt.phase),
            gap,
            for (final band in ageBands) ...[
              choiceRow(
                context,
                LocalPt.band(band),
                () => change(() {
                  draft.phase = band;
                }),
                selected: draft.phase == band,
              ),
              const SizedBox(height: 8),
            ],
          ],
          if (draft.editsRoutines) ...[
            gap,
            if (book.preferences.routines.isNotEmpty)
              const Text(LocalPt.newBand),
            gap,
            label(LocalPt.routine),
            ...routines(),
          ],
        ];
      case ProfileTopic.time:
        return [
          const Text(LocalPt.timeHint),
          gap,
          TimeInput(draft.time, () => change(() {}), compact: true),
        ];
      case ProfileTopic.english:
        return [
          if (book.preferences.level == null &&
              book.preferences.support != null) ...[
            Text(profileEnglish(book.preferences)),
            gap,
          ],
          LevelInput(
            draft.level,
            (level) => change(() => draft.level = level),
            onboarding: true,
          ),
        ];
      case ProfileTopic.routines:
        return [
          label(profileBand(draft.phase, book.preferences.birth)),
          gap,
          ...routines(),
        ];
      case ProfileTopic.personalization:
        final inferred = routineSignals(
          feed.entries,
          book.events,
          book.ratings,
          draft.options(book, feed.now()),
        );
        return [
          _check(LocalPt.reduced, draft.reduced, () {
            draft.reduced = !draft.reduced;
          }),
          const Text(LocalPt.reducedHint),
          if (inferred.isNotEmpty) ...[
            space,
            label(LocalPt.signals),
            Text(inferred.join(' · ')),
          ],
        ];
      case ProfileTopic.paused:
        final ids = book.preferences.suspended;
        final rows = feed.entries.where((e) => ids.contains(e.id));
        return [
          const Text(LocalPt.resumeHint),
          gap,
          for (final entry in rows)
            _check(entry.name, draft.reactivated.contains(entry.id), () {
              if (!draft.reactivated.remove(entry.id)) {
                draft.reactivated.add(entry.id);
              }
            }, routine: entry.routine),
          if (rows.length < ids.length) const Text(LocalPt.unavailablePaused),
        ];
      case ProfileTopic.reset:
        return [];
    }
  }

  String get current {
    final p = book.preferences;
    return switch (topic) {
      ProfileTopic.child => [
        book.name,
        if (p.birth != null) p.birth,
        profileBand(book.phaseAt(feed.now()), p.birth),
        ...p.routines,
      ].join(' · '),
      ProfileTopic.time => LocalPt.timePerDay(p.minutes),
      ProfileTopic.english => profileEnglish(p),
      ProfileTopic.routines =>
        p.routines.isEmpty ? LocalPt.any : p.routines.join(' · '),
      ProfileTopic.personalization =>
        p.reduced ? LocalPt.reducedMode : LocalPt.standardMode,
      ProfileTopic.paused || ProfileTopic.reset =>
        '${book.name} · ${LocalPt.pausedCount(p.suspended.length)}',
    };
  }

  Widget header(bool sheet) {
    final scaled = MediaQuery.textScalerOf(context).scale(16);
    final large = scaled > 18;
    final narrow = MediaQuery.sizeOf(context).width < 360;
    final back = IconButton(
      tooltip: LocalPt.back,
      onPressed: blocked ? null : cancel,
      icon: const Icon(Icons.arrow_back, color: green),
    );
    final caption = Focus(
      autofocus: true,
      skipTraversal: true,
      child: heading(
        title,
        scaled > 26 && narrow
            ? 20
            : large || narrow
            ? 24
            : 28,
      ),
    );
    if (large) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [if (!sheet) back, caption],
      );
    }
    return Row(
      children: [
        if (!sheet) back,
        Expanded(child: caption),
        if (topic != ProfileTopic.child && topic != ProfileTopic.paused)
          CustomPaint(
            size: Size.square(narrow ? 40 : 50),
            painter: PreferencePrint(topic),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final sheet = topic == ProfileTopic.english;
    final issueMessage = Focus(
      key: issue,
      focusNode: issueFocus,
      child: live(error ?? ''),
    );
    final body = reset
        ? ProfileConfirmation(
            title: title,
            description: LocalPt.resetReview,
            consequence: LocalPt.resetKept,
            confirm: blocked ? LocalPt.retry : LocalPt.reset,
            accept: busy ? null : submit,
            cancel: blocked ? null : cancel,
            status: [
              if (conflict) ...[label(LocalPt.reviewCurrent), Text(current)],
              if (error != null) issueMessage,
            ],
          )
        : SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              24 + (sheet ? MediaQuery.viewInsetsOf(context).bottom : 0),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    header(sheet),
                    gap,
                    if (conflict) ...[
                      label(LocalPt.reviewCurrent),
                      Text(current),
                      gap,
                    ],
                    ExcludeFocus(
                      excluding: blocked,
                      child: AbsorbPointer(
                        absorbing: blocked,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: fields(),
                        ),
                      ),
                    ),
                    gap,
                    if (error != null) ...[issueMessage, gap],
                    if (busy)
                      live(LocalPt.savingProfile)
                    else
                      control(
                        blocked ? LocalPt.retry : LocalPt.save,
                        submit,
                        primary: true,
                      ),
                    if (!blocked) control(LocalPt.cancel, cancel),
                  ],
                ),
              ),
            ),
          );
    return PopScope<bool>(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) cancel();
      },
      child: reset
          ? body
          : sheet
          ? SafeArea(child: body)
          : Scaffold(body: SafeArea(child: body)),
    );
  }
}

class ProfileConfirmation extends StatelessWidget {
  const ProfileConfirmation({
    super.key,
    required this.title,
    required this.description,
    required this.consequence,
    required this.confirm,
    required this.accept,
    required this.cancel,
    this.destructive = false,
    this.status = const [],
  });
  final String title, description, consequence, confirm;
  final VoidCallback? accept, cancel;
  final bool destructive;
  final List<Widget> status;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? rust : green;
    return Dialog(
      backgroundColor: paper,
      clipBehavior: Clip.antiAlias,
      insetPadding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Focus(
              autofocus: true,
              skipTraversal: true,
              child: heading(
                title,
                MediaQuery.textScalerOf(context).scale(16) > 24 ? 20 : 24,
              ),
            ),
            gap,
            Text(
              description,
              style: const TextStyle(fontSize: 16, height: 1.4, color: ink),
            ),
            gap,
            line(),
            gap,
            Text(
              consequence,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            ...status,
            space,
            if (cancel != null) ...[
              control(LocalPt.cancel, cancel, primary: true),
              const SizedBox(height: 12),
            ],
            if (accept == null)
              live(LocalPt.savingProfile)
            else
              OutlinedButton(
                onPressed: accept,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 54),
                  foregroundColor: color,
                  side: BorderSide(color: color, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.all(12),
                  textStyle: const TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  animationDuration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 140),
                ),
                child: Text(confirm, textAlign: TextAlign.center),
              ),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import 'field.dart';
import 'garden_view.dart';
import 'journal.dart';
import 'local_book.dart';
import 'local_pt.dart';
import 'preferences.dart';
import 'profile_questions.dart';

class Onboarding extends StatefulWidget {
  const Onboarding({
    super.key,
    required this.book,
    required this.now,
    required this.save,
    required this.account,
  });
  final LocalBook book;
  final DateTime Function() now;
  final void Function(String, String, Preferences) save;
  final Widget account;
  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  LocalBook get book => widget.book;
  late final original = book.preferences;
  late final name = TextEditingController(text: book.name);
  late final birth = BirthChoice(original.birth);
  late final time = DurationChoice(
    original.minutes == 0 ? null : original.minutes,
  );
  late EnglishLevel? level = original.level;
  late int step = book.name.isEmpty ? 0 : 1;
  bool skipped = false, busy = false;
  String? error;
  Future<void> pending = Future.value();

  @override
  void dispose() {
    name.dispose();
    time.input.dispose();
    super.dispose();
  }

  Preferences options() {
    final month = skipped || birth.month == null || birth.year == null
        ? null
        : birth.read(widget.now());
    return Preferences(
      birth: month,
      automatic: month != null,
      minutes: time.value ?? 0,
      level: level,
      reduced: original.reduced,
      resetAt: original.resetAt,
      suspended: original.suspended,
      routines: month?.phase(widget.now()) == book.phase
          ? original.routines
          : const [],
    );
  }

  void change() {
    setState(() => error = null);
    Preferences prefs;
    try {
      prefs = options();
    } on FormatException {
      return;
    }
    final nickname = name.text;
    final phase = prefs.phase(outside, widget.now());
    pending = pending.then((_) async {
      try {
        if (book.uncertain && await book.retry() != Outcome.saved) {
          throw StateError('Unresolved draft');
        }
        if (await book.saveDraft(nickname, phase, prefs) != Outcome.saved) {
          throw StateError('Draft not saved');
        }
      } catch (_) {
        if (mounted) setState(() => error = LocalPt.draftError);
      }
    });
  }

  void move(int next) {
    if (busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      step = next;
      error = null;
    });
  }

  Future<void> advance({bool skip = false}) async {
    if (busy) return;
    String? issue;
    if (step == 1 && name.text.trim().isEmpty) issue = LocalPt.invalid;
    if (step == 2) {
      skipped = skip;
      if (!skip) {
        try {
          birth.read(widget.now());
        } on FormatException {
          issue = LocalPt.invalidBirth;
        }
      }
      if (issue == null) change();
    }
    if (step == 3 && time.value == null) {
      issue = time.selected == null ? LocalPt.pick : LocalPt.invalidMinutes;
    }
    if (step == 4 && level == null) issue = LocalPt.pick;
    if (issue != null) {
      setState(() => error = issue);
      return;
    }
    if (step < 5) {
      move(step + 1);
      return;
    }
    setState(() => busy = true);
    await pending;
    if (!mounted) return;
    if (book.uncertain && await book.retry() != Outcome.saved) {
      if (mounted) {
        setState(() {
          busy = false;
          error = LocalPt.draftError;
        });
      }
      return;
    }
    final prefs = options();
    if (mounted) {
      widget.save(name.text, prefs.phase(outside, widget.now()), prefs);
    }
  }

  Widget question(String title, Widget input) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(liveRegion: true, child: heading(title, 30)),
      space,
      input,
    ],
  );

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final body = switch (step) {
      0 => const _Milestone(false),
      1 => question(
        LocalPt.nickname,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NicknameInput(name, change),
            gap,
            const Text(LocalPt.intro),
            control(
              LocalPt.privacy,
              () => showDialog<void>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text(LocalPt.privacy),
                  content: const Text(LocalPt.loss),
                  actions: [control(LocalPt.back, () => Navigator.pop(ctx))],
                ),
              ),
            ),
          ],
        ),
      ),
      2 => question(
        LocalPt.born,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BirthInput(birth, widget.now(), () {
              skipped = false;
              change();
            }),
            gap,
            control(LocalPt.skipBirth, () => advance(skip: true)),
          ],
        ),
      ),
      3 => question(
        LocalPt.availability,
        TimeInput(time, change, compact: true),
      ),
      4 => question(
        LocalPt.english,
        LevelInput(level, (v) {
          level = v;
          change();
        }),
      ),
      _ => const _Milestone(true),
    };
    return PopScope(
      canPop: step == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && step > 0) move(step - 1);
      },
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (step > 0)
                      IconButton(
                        tooltip: LocalPt.back,
                        onPressed: busy ? null : () => move(step - 1),
                        icon: const Icon(Icons.arrow_back),
                      ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 22),
                        child: LinearProgressIndicator(
                          value: (step + 1) / 6,
                          semanticsLabel: LocalPt.progress(step + 1),
                          color: green,
                          backgroundColor: rule,
                        ),
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) => SingleChildScrollView(
                      key: ValueKey(step),
                      primary: false,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: box.maxHeight),
                        child: Center(
                          child: TweenAnimationBuilder<double>(
                            duration: still
                                ? Duration.zero
                                : const Duration(milliseconds: 240),
                            tween: Tween(begin: still ? 1.0 : 0.0, end: 1.0),
                            curve: Curves.easeOut,
                            builder: (_, v, child) => Opacity(
                              opacity: v,
                              child: Transform.translate(
                                offset: Offset(0, 12 * (1 - v)),
                                child: child,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: body,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (error != null)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(context).height * .12,
                    ),
                    child: SingleChildScrollView(child: live(error!)),
                  ),
                if (step == 0) widget.account,
                control(
                  step == 0
                      ? LocalPt.begin
                      : step == 5
                      ? LocalPt.finish
                      : LocalPt.next,
                  busy ? null : advance,
                  primary: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Milestone extends StatelessWidget {
  const _Milestone(this.done);
  final bool done;
  @override
  Widget build(BuildContext context) {
    final animate = done && !MediaQuery.disableAnimationsOf(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TweenAnimationBuilder<double>(
          duration: animate ? const Duration(milliseconds: 850) : Duration.zero,
          tween: Tween(begin: animate ? 0.0 : 1.0, end: 1.0),
          curve: Curves.easeOutBack,
          builder: (_, v, _) => CustomPaint(
            size: const Size(180, 140),
            painter: GardenPlant(done ? 6 : 2, done, v),
          ),
        ),
        space,
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(
            done ? LocalPt.complete : LocalPt.welcome,
            textAlign: TextAlign.center,
            style: serif(36),
          ),
        ),
        gap,
        Text(
          done ? LocalPt.celebration : LocalPt.welcomeHint,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, height: 1.45, color: ink),
        ),
      ],
    );
  }
}

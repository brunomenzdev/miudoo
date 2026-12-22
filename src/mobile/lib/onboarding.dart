import 'package:material_ui/material_ui.dart';

import 'field.dart';
import 'onboarding_art.dart';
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
  bool skipped = false, busy = false, forward = true;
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
      forward = next > step;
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
      if (issue == LocalPt.invalidMinutes) FocusScope.of(context).unfocus();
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

  Widget privacy() => control(
    LocalPt.privacy,
    () => showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: const Text(LocalPt.privacy),
        content: const Text(LocalPt.loss),
        actions: [control(LocalPt.back, () => Navigator.pop(ctx))],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final large = MediaQuery.textScalerOf(context).scale(16) >= 24;
    final narrow = MediaQuery.sizeOf(context).width < 360;
    final milestone = step == 0 || step == 5;
    final nickname = name.text.trim();
    final (title, hint) = switch (step) {
      0 => (LocalPt.welcome, LocalPt.welcomeHint),
      1 => (LocalPt.nickname, LocalPt.intro),
      2 => (LocalPt.born(nickname), LocalPt.bornHint),
      3 => (LocalPt.availability, LocalPt.timeHint),
      4 => (LocalPt.yourEnglish, LocalPt.englishHint),
      _ => (LocalPt.complete, LocalPt.celebration(nickname)),
    };
    final input = switch (step) {
      1 => NicknameInput(name, change, submit: advance),
      2 => BirthInput(birth, widget.now(), () {
        skipped = false;
        change();
      }),
      3 => TimeInput(time, change, compact: true, submit: advance),
      4 => LevelInput(level, (v) {
        level = v;
        change();
      }, onboarding: true),
      _ => null,
    };
    final action = control(
      step == 0
          ? LocalPt.begin
          : step == 5
          ? LocalPt.finish
          : LocalPt.next,
      busy ? null : advance,
      primary: true,
    );
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: green),
    );
    return PopScope(
      canPop: step == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && step > 0) move(step - 1);
      },
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              narrow ? 20 : 24,
              4,
              narrow ? 20 : 24,
              12,
            ),
            child: LayoutBuilder(
              builder: (context, box) {
                final compact = large || box.maxHeight < 650;
                final inline = box.maxHeight < (large ? 270 : 220);
                final artHeight = milestone
                    ? (compact ? 182.0 : 278.0)
                    : box.maxHeight < 440
                    ? 0.0
                    : compact
                    ? 88.0
                    : step >= 3
                    ? 124.0
                    : 158.0;
                final align = milestone ? TextAlign.center : TextAlign.start;
                final page = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: artHeight, child: OnboardingArt(step)),
                    SizedBox(
                      height: artHeight == 0
                          ? 0
                          : compact
                          ? 12
                          : 24,
                    ),
                    Focus(
                      autofocus:
                          step != 3 || time.selected != DurationChoice.custom,
                      skipTraversal: true,
                      child: Semantics(
                        header: true,
                        liveRegion: true,
                        child: Text(
                          title,
                          textAlign: align,
                          style: serif(
                            narrow || large
                                ? 26
                                : milestone
                                ? 34
                                : 30,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      hint,
                      textAlign: align,
                      style: TextStyle(
                        fontSize: milestone ? 18 : 16,
                        height: 1.4,
                        color: ink,
                      ),
                    ),
                    if (input != null) ...[
                      SizedBox(height: compact ? 16 : 24),
                      InputDecorationTheme(
                        data: InputDecorationThemeData(
                          filled: true,
                          fillColor: const Color(0xfffffdf5),
                          labelStyle: const TextStyle(color: green),
                          floatingLabelStyle: const TextStyle(color: green),
                          enabledBorder: border,
                          focusedBorder: border.copyWith(
                            borderSide: const BorderSide(
                              color: green,
                              width: 2.5,
                            ),
                          ),
                        ),
                        child: input,
                      ),
                    ],
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: _Issue(error!),
                      ),
                    if (step == 1) privacy(),
                    if (step == 2)
                      control(LocalPt.skipBirth, () => advance(skip: true)),
                    if (step == 0) ...[gap, Center(child: widget.account)],
                    if (inline) ...[gap, action],
                  ],
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Progress(step, busy ? null : () => move(step - 1)),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (_, viewport) => SingleChildScrollView(
                          key: ValueKey(step),
                          primary: false,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: (viewport.maxHeight - 16).clamp(
                                0,
                                double.infinity,
                              ),
                            ),
                            child: TweenAnimationBuilder<double>(
                              duration: still
                                  ? Duration.zero
                                  : const Duration(milliseconds: 320),
                              tween: Tween(begin: still ? 1.0 : 0.0, end: 1.0),
                              curve: Curves.easeOut,
                              builder: (_, v, child) => Transform.translate(
                                offset: Offset(
                                  (forward ? 20 : -20) * (1 - v),
                                  0,
                                ),
                                child: Opacity(
                                  opacity: .55 + .45 * v,
                                  child: child,
                                ),
                              ),
                              child: page,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (!inline) ...[const SizedBox(height: 8), action],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress(this.step, this.back);
  final int step;
  final VoidCallback? back;
  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Row(
      children: [
        if (step > 0)
          IconButton(
            tooltip: LocalPt.back,
            onPressed: back,
            icon: const Icon(Icons.arrow_back, color: green),
          )
        else
          const SizedBox(width: 48, height: 48),
        Expanded(
          child: Semantics(
            label: LocalPt.progress(step + 1),
            child: Row(
              children: [
                for (int i = 0; i < 6; i++)
                  Expanded(
                    child: AnimatedContainer(
                      duration: still
                          ? Duration.zero
                          : const Duration(milliseconds: 240),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      height: i == step ? 7 : 4,
                      decoration: BoxDecoration(
                        color: i == step
                            ? rust
                            : i < step
                            ? green
                            : rule,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 48),
      ],
    );
  }
}

class _Issue extends StatefulWidget {
  const _Issue(this.text);
  final String text;
  @override
  State<_Issue> createState() => _IssueState();
}

class _IssueState extends State<_Issue> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Scrollable.ensureVisible(
          context,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => live(widget.text);
}

import 'package:material_ui/material_ui.dart';

import 'activity_motion.dart';
import 'activity_scene.dart';
import 'catalog.dart';
import 'device.dart';
import 'field.dart';
import 'local_pt.dart';
import 'pt.dart';
import 'preferences.dart';
import 'practice_confirmation.dart';
import 'practice.dart';
import 'onboarding_art.dart';
import 'today_view.dart' show MomentButton;

// Retain the off-screen step through a lifecycle refresh without persisting it.
enum GuideStage { reading, quiet, recording }

enum _Audio { idle, playing, completed, failed }

class GuideSession {
  (int, int)? _selection;
  PracticeDate? _date;
  GuideStage _stage = GuideStage.reading;

  GuideStage stageFor(Entry item) =>
      _selection == (item.id, item.version) ? _stage : GuideStage.reading;
  void select(Entry item, GuideStage stage, PracticeDate? date) {
    assert((stage == GuideStage.recording) == (date != null));
    _date = date;
    _selection = (item.id, item.version);
    _stage = stage;
  }

  void reset() {
    _selection = null;
    _date = null;
  }
}

class ActivityGuide extends StatefulWidget {
  const ActivityGuide({
    super.key,
    required this.item,
    required this.session,
    required this.device,
    required this.available,
    required this.hasEquivalent,
    required this.initial,
    this.level,
    required this.profile,
    required this.back,
    required this.now,
    required this.confirm,
    required this.report,
    this.name,
    this.allowYesterday = false,
    this.participants = const [],
    required this.actions,
    this.resumed = false,
    this.retryCatalog,
    this.visit,
    required this.variation,
    required this.toggle,
  });
  final String profile;
  final String? visit;
  final bool resumed;
  final VoidCallback back;
  final VoidCallback? retryCatalog;
  final DateTime Function() now;
  final ValueChanged<PracticeDate>? confirm;
  final String? name;
  final bool allowYesterday;
  final Widget report;
  final List<Widget> participants, actions;
  final Entry item;
  final GuideSession session;
  final Device device;
  final bool Function() available;
  final bool hasEquivalent;
  final Support initial;
  final EnglishLevel? level;
  final bool variation;
  final VoidCallback toggle;

  @override
  State<ActivityGuide> createState() => _ActivityGuideState();
}

class _ActivityGuideState extends State<ActivityGuide>
    with WidgetsBindingObserver {
  late Support support = widget.initial;
  _Audio audio = _Audio.idle;
  bool get playing => audio == _Audio.playing;
  bool get alternate =>
      widget.variation && widget.hasEquivalent && widget.item.variation != null;
  bool active = true;
  bool get quiet => widget.session.stageFor(widget.item) == GuideStage.quiet;
  bool get recording =>
      widget.session.stageFor(widget.item) == GuideStage.recording;
  int generation = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    active = state == AppLifecycleState.resumed;
    if (!active && playing) {
      stop();
      setState(() {});
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) == false && playing) stop();
  }

  void stop([Device? device]) {
    generation++;
    if (playing) (device ?? widget.device).stop();
    audio = _Audio.idle;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    stop();
    super.dispose();
  }

  Future<void> speak() async {
    if (!active || playing || !widget.available()) return;
    final token = ++generation;
    setState(() => audio = _Audio.playing);
    final success = await widget.device.speak(
      alternate ? widget.item.variation!.en : widget.item.en,
    );
    if (!mounted || generation != token) return;
    setState(() {
      audio = !widget.available()
          ? _Audio.idle
          : success
          ? _Audio.completed
          : _Audio.failed;
    });
  }

  @override
  void didUpdateWidget(ActivityGuide old) {
    super.didUpdateWidget(old);
    if (old.variation != widget.variation ||
        old.hasEquivalent != widget.hasEquivalent ||
        old.item.id != widget.item.id ||
        old.item.version != widget.item.version ||
        old.device != widget.device ||
        !widget.available()) {
      stop(old.device);
    }
  }

  void toggle() {
    if (!widget.available()) return;
    setState(() => stop());
    widget.toggle();
  }

  Future<void> register() async {
    setState(() => stop());
    final date = await choosePracticeDate(
      context,
      widget.now,
      yesterday: widget.allowYesterday,
    );
    if (mounted && date != null && widget.available()) {
      change(GuideStage.recording, date);
    }
  }

  void change([GuideStage stage = GuideStage.reading, PracticeDate? date]) {
    if (stage == GuideStage.recording) {
      if (!widget.available()) return;
      date ??= (choice: Registration.today, day: civilDay(widget.now()));
    }
    stop();
    setState(() {
      widget.session.select(widget.item, stage, date);
    });
    Scrollable.of(context).position.jumpTo(0);
  }

  Widget care(Entry item) => Container(
    decoration: const BoxDecoration(
      border: BorderDirectional(start: BorderSide(width: 2, color: rust)),
    ),
    padding: const EdgeInsetsDirectional.only(start: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.pan_tool_outlined, size: 20, color: rust),
            const SizedBox(width: 8),
            Expanded(child: heading(LocalPt.careTitle, 21)),
          ],
        ),
        const SizedBox(height: 5),
        Text(item.care),
      ],
    ),
  );

  Widget fact(IconData icon, String text) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 18, color: green),
      const SizedBox(width: 5),
      Flexible(
        child: Text(text, style: const TextStyle(fontSize: 14, color: ink)),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final phrase = alternate
        ? item.variation!
        : (en: item.en, translation: item.translation);
    final scene = item.routineScene;
    final inset = EdgeInsets.symmetric(
      horizontal: MediaQuery.sizeOf(context).width < 360 ? 16 : 24,
    );
    final large = MediaQuery.textScalerOf(context).scale(16) >= 26;
    final sectionMotion = MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : const AnimationStyle(duration: enter, curve: Curves.easeOut);
    final title = quiet ? LocalPt.enjoy : item.name;
    final question = LocalPt.experienced(item.name);
    final hasExample = widget.hasEquivalent && item.variation != null;
    final step = LocalPt.actionStep(item);
    final end = LocalPt.nextStep(item);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: inset,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 54),
            child: Row(
              children: [
                TextButton.icon(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    padding: EdgeInsets.zero,
                    foregroundColor: green,
                  ),
                  onPressed: quiet || recording ? () => change() : widget.back,
                  icon: const Icon(Icons.arrow_back, size: 20),
                  label: const Text(LocalPt.back),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.profile,
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      color: rust,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        line(),
        if (item.state == Editorial.draft)
          Padding(
            padding: inset.add(const EdgeInsets.symmetric(vertical: 6)),
            child: Text(
              Pt.draft,
              style: const TextStyle(
                fontSize: 14,
                color: rust,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        if (widget.visit != null)
          Padding(padding: inset, child: label(widget.visit!)),
        if (quiet || recording)
          FamilyPrint(scene, compact: recording)
        else
          ActivityScene(scene),
        Padding(
          padding: inset,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              gap,
              if (widget.resumed && !quiet && !recording) label(LocalPt.resume),
              Focus(
                key: ValueKey((title, recording)),
                autofocus: true,
                child: heading(
                  recording ? question : title,
                  quiet
                      ? (large ? 23 : 36)
                      : recording && large
                      ? 22
                      : 26,
                ),
              ),
              if (quiet) ...[
                gap,
                Text(LocalPt.putAway(widget.name)),
                space,
                control(
                  LocalPt.returnToRecord,
                  () => change(GuideStage.recording),
                  primary: true,
                ),
                control(LocalPt.revisit, () => change()),
                space,
                care(item),
              ] else if (recording)
                PracticeConfirmation(
                  date: widget.session._date!,
                  participants: widget.participants,
                  confirm: widget.confirm,
                  cancel: change,
                )
              else ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    fact(Icons.schedule, LocalPt.durationShort(item.minutes)),
                    fact(scene.icon, item.routine),
                    fact(Icons.pan_tool_outlined, item.materials),
                  ],
                ),
                if (widget.retryCatalog != null) ...[
                  const Text(LocalPt.localCopy),
                  control(retry, widget.retryCatalog),
                ],
                gap,
              ],
            ],
          ),
        ),
        if (!quiet && !recording)
          _ExpressionBlock(
            english: phrase.en,
            translation: phrase.translation,
            showLabel: widget.level == EnglishLevel.fluent,
            tint: scene.sky,
            audio: audio,
            speak: speak,
            alternate: alternate,
            toggle: hasExample ? toggle : null,
          ),
        Padding(
          padding: inset,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!quiet && !recording) ...[
                space,
                heading(Pt.guide, 23),
                gap,
                if (widget.level == null) ...[
                  choices(
                    supports,
                    support.index,
                    (index) => setState(() => support = Support.values[index]),
                  ),
                  gap,
                ],
                if (support == Support.steps) ...[
                  GuideStep(0, Icons.waving_hand_outlined, step),
                  GuideStep(1, Icons.chat_bubble_outline, end),
                  GuideStep(
                    2,
                    Icons.pause_circle_outline,
                    Pt.finalStep(item.end),
                  ),
                ] else
                  GuideStep(null, Icons.waving_hand_outlined, '$step $end'),
                if (hasExample &&
                    (support == Support.expressions ||
                        widget.level == EnglishLevel.none)) ...[
                  label(LocalPt.example),
                  Text(
                    alternate ? '${item.en} · ${item.translation}' : item.cue,
                  ),
                ],
                gap,
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color.alphaBlend(rust.withValues(alpha: .06), paper),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: care(item),
                  ),
                ),
                gap,
                MomentButton(LocalPt.beginMoment, () {
                  if (widget.available()) change(GuideStage.quiet);
                }),
                gap,
                guideAction(
                  Icons.event_available_outlined,
                  LocalPt.alreadyDone,
                  register,
                ),
                line(),
                ExpansionTile(
                  shape: const Border(),
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(bottom: 12),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  expansionAnimationStyle: sectionMotion,
                  title: heading(Pt.why, 21),
                  children: [
                    Text(item.goal),
                    gap,
                    Text('${item.journey} · ${item.routine}'),
                    const SizedBox(height: 6),
                    const Text(LocalPt.participation),
                  ],
                ),
                if (widget.actions.isNotEmpty) ...[
                  line(),
                  ExpansionTile(
                    shape: const Border(),
                    tilePadding: EdgeInsets.zero,
                    expansionAnimationStyle: sectionMotion,
                    title: heading(LocalPt.options, 21),
                    expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                    children: widget.actions,
                  ),
                ],
                line(),
                widget.report,
              ],
              space,
            ],
          ),
        ),
      ],
    );
  }
}

Widget guideAction(IconData icon, String title, VoidCallback? action) =>
    TextButton.icon(
      style: TextButton.styleFrom(
        alignment: AlignmentDirectional.centerStart,
        foregroundColor: green,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(vertical: 8),
        textStyle: const TextStyle(
          fontFamily: 'Roboto',
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      onPressed: action,
      icon: Icon(icon, size: 20),
      label: Text(title),
    );

class _ExpressionBlock extends StatelessWidget {
  const _ExpressionBlock({
    required this.english,
    required this.translation,
    required this.showLabel,
    required this.tint,
    required this.audio,
    required this.speak,
    required this.alternate,
    required this.toggle,
  });
  final String english, translation;
  final bool showLabel, alternate;
  final Color tint;
  final _Audio audio;
  final VoidCallback speak;
  final VoidCallback? toggle;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final playing = audio == _Audio.playing;
    final action = switch (audio) {
      _Audio.idle => LocalPt.pronunciation,
      _Audio.playing => Pt.playingAudio,
      _Audio.completed => LocalPt.replay,
      _Audio.failed => retry,
    };
    return AnimatedContainer(
      duration: still ? Duration.zero : enter,
      color: Color.alphaBlend(
        tint.withValues(alpha: playing ? .52 : .29),
        paper,
      ),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
      child: Column(
        children: [
          Expression(english),
          const SizedBox(height: 6),
          if (showLabel) label(LocalPt.translation),
          Text(
            translation,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 12),
          Semantics(
            liveRegion: playing || audio == _Audio.completed,
            child: TextButton.icon(
              style: TextButton.styleFrom(
                animationDuration: still ? Duration.zero : brief,
                minimumSize: Size(
                  MediaQuery.textScalerOf(context).scale(16) * 14,
                  48,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                foregroundColor: green,
                disabledForegroundColor: green,
                backgroundColor: paper,
                disabledBackgroundColor: paper,
                side: const BorderSide(color: green, width: 1.5),
                textStyle: const TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onPressed: playing ? null : speak,
              icon: playing
                  ? const Wave(true)
                  : Icon(
                      audio == _Audio.completed
                          ? Icons.replay_rounded
                          : Icons.volume_up_rounded,
                    ),
              label: Text(action, textAlign: TextAlign.center),
            ),
          ),
          if (audio == _Audio.failed) ...[gap, live(audioError)],
          if (toggle != null)
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: green,
                minimumSize: const Size(48, 48),
                textStyle: const TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onPressed: toggle,
              icon: const Icon(Icons.swap_horiz_rounded, size: 20),
              label: Text(
                alternate ? LocalPt.original : LocalPt.vary,
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }
}

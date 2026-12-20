import 'package:material_ui/material_ui.dart';

import 'activity_motion.dart';
import 'activity_scene.dart';
import 'catalog.dart';
import 'device.dart';
import 'field.dart';
import 'local_pt.dart';
import 'pt.dart';
import 'preferences.dart';

// Retain the off-screen step through a lifecycle refresh without persisting it.
enum GuideStage { reading, quiet, recording }

class GuideSession {
  (int, int)? _selection;
  GuideStage _stage = GuideStage.reading;

  GuideStage stageFor(Entry item) =>
      _selection == (item.id, item.version) ? _stage : GuideStage.reading;
  void select(Entry item, GuideStage stage) {
    _selection = (item.id, item.version);
    _stage = stage;
  }

  void reset() => _selection = null;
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
    required this.registration,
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
  final List<Widget> registration, actions;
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
  bool playing = false, unavailable = false;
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
    if (state != AppLifecycleState.resumed && playing) {
      stop();
      setState(() {});
    }
  }

  void stop() {
    generation++;
    if (playing) widget.device.stop();
    playing = false;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    stop();
    super.dispose();
  }

  Future<void> speak() async {
    if (playing || !widget.available()) return;
    final token = ++generation;
    setState(() {
      playing = true;
      unavailable = false;
    });
    final success = await widget.device.speak(
      widget.variation ? widget.item.variation!.en : widget.item.en,
    );
    if (!mounted || generation != token) return;
    setState(() {
      playing = false;
      unavailable = !success;
    });
  }

  @override
  void didUpdateWidget(ActivityGuide old) {
    super.didUpdateWidget(old);
    if (old.variation != widget.variation) {
      stop();
      unavailable = false;
    }
  }

  void change([GuideStage stage = GuideStage.reading]) {
    stop();
    setState(() {
      widget.session.select(widget.item, stage);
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
    final phrase = widget.variation
        ? item.variation!
        : (en: item.en, translation: item.translation);
    final scene = item.routineScene;
    final inset = EdgeInsets.symmetric(
      horizontal: MediaQuery.sizeOf(context).width < 360 ? 16 : 24,
    );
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
        if (!recording) ActivityScene(scene, quiet: quiet),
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
                child: heading(recording ? question : title, quiet ? 36 : 26),
              ),
              if (quiet) ...[
                gap,
                const Text(LocalPt.putAway),
                space,
                control(
                  LocalPt.returnToRecord,
                  () => change(GuideStage.recording),
                ),
                control(LocalPt.revisit, () => change()),
                space,
                care(item),
              ] else if (!recording) ...[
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
                space,
                Expression(phrase.en),
                const SizedBox(height: 4),
                if (widget.level == EnglishLevel.fluent)
                  label(LocalPt.translation),
                Text(
                  phrase.translation,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Wrap(
                  spacing: 16,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        padding: EdgeInsets.zero,
                        foregroundColor: green,
                        disabledForegroundColor: green,
                      ),
                      onPressed: playing ? null : speak,
                      icon: Wave(playing),
                      label: Text(
                        playing
                            ? Pt.playingAudio
                            : unavailable
                            ? retry
                            : Pt.listen,
                      ),
                    ),
                    if (hasExample)
                      control(
                        widget.variation ? LocalPt.original : LocalPt.vary,
                        widget.toggle,
                      ),
                  ],
                ),
                if (unavailable) live(audioError),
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
                  GuideStep(2, Icons.pause_circle_outline, Pt.pause),
                ] else
                  GuideStep(0, Icons.waving_hand_outlined, '$step $end'),
                if (hasExample &&
                    (support == Support.expressions ||
                        widget.level == EnglishLevel.none)) ...[
                  label(LocalPt.example),
                  Text(
                    widget.variation
                        ? '${item.en} · ${item.translation}'
                        : item.cue,
                  ),
                ],
                gap,
                care(item),
                gap,
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(bottom: 12),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  expansionAnimationStyle:
                      MediaQuery.disableAnimationsOf(context)
                      ? AnimationStyle.noAnimation
                      : const AnimationStyle(
                          duration: enter,
                          curve: Curves.easeOut,
                        ),
                  title: heading(Pt.why, 21),
                  subtitle: Text(item.goal),
                  children: [
                    Text('${item.journey} · ${item.routine}'),
                    const Text(LocalPt.participation),
                  ],
                ),
                space,
                control(
                  LocalPt.beginMoment,
                  () => change(GuideStage.quiet),
                  primary: true,
                ),
                space,
                line(),
                space,
                heading(question, 21),
              ],
              if (!quiet) ...[
                ...widget.registration,
                if (!recording) ...[gap, line(), ...widget.actions],
              ],
              space,
            ],
          ),
        ),
      ],
    );
  }
}

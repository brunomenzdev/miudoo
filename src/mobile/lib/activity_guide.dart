import 'package:material_ui/material_ui.dart';

import 'catalog.dart';
import 'device.dart';
import 'field.dart';
import 'local_pt.dart';
import 'pt.dart';
import 'preferences.dart';

class ActivityGuide extends StatefulWidget {
  const ActivityGuide({
    super.key,
    required this.item,
    required this.device,
    required this.available,
    required this.hasEquivalent,
    required this.initial,
    this.level,
    required this.variation,
    required this.toggle,
  });
  final Entry item;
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
  Widget build(BuildContext context) {
    final item = widget.item;
    final phrase = widget.variation
        ? item.variation!
        : (en: item.en, translation: item.translation);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(phrase.en, style: serif(30).copyWith(fontStyle: FontStyle.italic)),
        if (widget.level != EnglishLevel.fluent)
          Text(phrase.translation)
        else
          ExpansionTile(
            title: const Text(LocalPt.translation),
            children: [Text(phrase.translation)],
          ),
        control(
          playing
              ? Pt.playingAudio
              : unavailable
              ? retry
              : Pt.listen,
          playing ? null : speak,
        ),
        if (unavailable) live(audioError),
        if (widget.hasEquivalent && item.variation != null)
          control(
            widget.variation ? LocalPt.original : LocalPt.vary,
            widget.toggle,
          ),
        gap,
        careNote(item.care),
        space,
        heading(Pt.guide, 23),
        gap,
        if (widget.level == null)
          choices(
            supports,
            support.index,
            (index) => setState(() {
              support = Support.values[index];
            }),
          ),
        gap,
        if (support == Support.steps) ...[
          if (widget.level == EnglishLevel.none && widget.hasEquivalent) ...[
            label(LocalPt.example),
            Text(widget.variation ? item.steps : item.cue),
            gap,
          ],
          Text(LocalPt.stepOne(item)),
          gap,
          Text(LocalPt.stepTwo(item, phrase)),
          gap,
          const Text(Pt.pause),
        ] else ...[
          if (support == Support.expressions) ...[
            Text(phrase.en, style: serif(24)),
            Text(phrase.translation),
            if (widget.hasEquivalent) ...[
              gap,
              label(LocalPt.example),
              Text(widget.variation ? item.steps : item.cue),
            ],
            gap,
          ],
          Text(
            LocalPt.instruction(
              item,
              phrase,
              translate: widget.level != EnglishLevel.fluent,
            ),
          ),
        ],
        space,
        heading(Pt.why, 23),
        gap,
        Text(LocalPt.about(item)),
        label(Pt.draft),
        space,
        line(true),
        space,
        heading(LocalPt.directions, 23),
        gap,
        Text(
          LocalPt.instruction(
            item,
            phrase,
            translate: widget.level != EnglishLevel.fluent,
          ),
        ),
        Text(item.stop),
        gap,
        const Text(LocalPt.putAway),
        gap,
        const Text(LocalPt.participation),
      ],
    );
  }
}

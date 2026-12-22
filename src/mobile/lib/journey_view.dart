import 'package:material_ui/material_ui.dart';

import 'activity_motion.dart' show enter, drift;
import 'activity_tile.dart';
import 'catalog.dart';
import 'explore_art.dart';
import 'field.dart';
import 'journey_art.dart';
import 'journey_presentation.dart';
import 'local_pt.dart';
import 'practice.dart';
import 'routine_scene.dart';

/// Kept by the enclosing profile only while navigating the book and its guide.
class JourneyReading {
  Set<String>? expanded;
  double? offset;
  ({String name, int id})? returnTo;
}

class JourneyView extends StatefulWidget {
  const JourneyView({
    super.key,
    required this.rows,
    required this.events,
    required this.phase,
    required this.reading,
    required this.open,
    this.actions,
    this.retry,
    this.title,
  });
  final List<Entry> rows;
  final List<Practice> events;
  final String phase;
  final JourneyReading reading;
  final ValueChanged<Entry> open;
  final Widget? actions;
  final VoidCallback? retry;
  final String Function(Entry)? title;
  @override
  State<JourneyView> createState() => _JourneyViewState();
}

class _JourneyViewState extends State<JourneyView> {
  late JourneyPresentation data;
  final target = FocusNode();
  ({String name, int id})? restore;

  @override
  void initState() {
    super.initState();
    update();
    restore = widget.reading.returnTo;
    widget.reading.returnTo = null;
    final offset = widget.reading.offset;
    widget.reading.offset = null;
    if (restore != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final anchor = target.context;
        if (anchor != null) {
          target.requestFocus();
          final position = Scrollable.maybeOf(anchor)?.position;
          if (position != null && offset != null) {
            position.jumpTo(
              offset.clamp(position.minScrollExtent, position.maxScrollExtent),
            );
          }
          Scrollable.ensureVisible(
            anchor,
            alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
          );
          Scrollable.ensureVisible(
            anchor,
            alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
          );
        }
      });
    }
  }

  @override
  void didUpdateWidget(JourneyView old) {
    super.didUpdateWidget(old);
    update();
  }

  @override
  void dispose() {
    target.dispose();
    super.dispose();
  }

  void update() {
    data = JourneyPresentation(widget.rows, widget.events, widget.phase);
    final reading = widget.reading;
    final names = data.sections.map((s) => s.name).toSet();
    final opened = reading.expanded;
    if (opened != null && opened.isNotEmpty) {
      opened.retainAll(names);
      if (opened.isEmpty) reading.expanded = null;
    }
    if (names.isNotEmpty) reading.expanded ??= {names.first};
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final sections = data.sections;
    final current = sections.where((s) => s.name == restore?.name).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Focus(
          focusNode: restore != null && current == null ? target : null,
          skipTraversal: true,
          child: heading(LocalPt.journey, 34),
        ),
        if (widget.actions != null) widget.actions!,
        const SizedBox(height: 10),
        if (sections.isEmpty) ...[
          space,
          const Center(
            child: SizedBox(
              width: 110,
              child: ExploreIllustration(RoutineScene.book),
            ),
          ),
          gap,
          live(LocalPt.noJourneys),
        ],
        for (final section in sections) sectionView(section, still),
        if (widget.rows.isEmpty && widget.retry != null)
          control(LocalPt.retry, widget.retry),
      ],
    );
  }

  Widget sectionView(JourneySection section, bool still) {
    final opened = widget.reading.expanded!;
    final expanded = opened.contains(section.name);
    final large = MediaQuery.textScalerOf(context).scale(16) > 22;
    final active = restore?.name == section.name;
    final hasTarget =
        active &&
        expanded &&
        section.chapters.any((c) => c.rows.any((e) => e.id == restore?.id));
    final body = expanded
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (section.complete)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      const ExcludeSemantics(
                        child: Icon(Icons.auto_stories_outlined, color: rust),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: label(LocalPt.finished(section.name))),
                    ],
                  ),
                ),
              if (section.band == null)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: Text(LocalPt.chapterGap),
                ),
              for (final chapter in section.chapters)
                chapterView(
                  chapter,
                  chapter == section.next,
                  chapter != section.chapters.last,
                  hasTarget,
                  section.band == null,
                ),
            ],
          )
        : const SizedBox(width: double.infinity);
    return Padding(
      key: ValueKey(section.name),
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            expanded: expanded,
            button: true,
            header: true,
            child: InkWell(
              focusNode: active && !hasTarget ? target : null,
              borderRadius: BorderRadius.circular(12),
              onTap: () => setState(() {
                restore = null;
                if (!opened.remove(section.name)) opened.add(section.name);
              }),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (expanded) ...[
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 390),
                        child: TweenAnimationBuilder<double>(
                          duration: still ? Duration.zero : drift,
                          tween: Tween(begin: still ? 1.0 : 0.0, end: 1.0),
                          curve: Curves.easeOut,
                          builder: (_, v, child) => Transform.translate(
                            offset: Offset(0, 6 * (1 - v)),
                            child: child,
                          ),
                          child: JourneyCover(section),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (!expanded && large)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SizedBox(width: 94, child: JourneyCover(section)),
                    ),
                  Row(
                    children: [
                      if (!expanded && !large) ...[
                        SizedBox(width: 78, child: JourneyCover(section)),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (section.band != widget.phase)
                              label(
                                section.band == null
                                    ? LocalPt.historical
                                    : LocalPt.band(section.band!),
                              ),
                            Text(
                              section.name,
                              style: serif(expanded ? 28 : 22),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              LocalPt.advance(section.completed),
                              style: const TextStyle(
                                fontSize: 15,
                                color: green,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        expanded ? Icons.expand_less : Icons.expand_more,
                        color: green,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (final chapter in section.chapters)
                        Expanded(
                          child: AnimatedContainer(
                            margin: EdgeInsets.only(
                              left: chapter.index == 0 ? 0 : 6,
                            ),
                            duration: still ? Duration.zero : enter,
                            height: 5,
                            decoration: BoxDecoration(
                              color: chapter.completed ? green : rule,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),

          if (still)
            body
          else
            AnimatedSize(
              duration: enter,
              alignment: Alignment.topCenter,
              child: body,
            ),
        ],
      ),
    );
  }

  Widget chapterView(
    JourneyChapter chapter,
    bool next,
    bool connected,
    bool hasTarget,
    bool historical,
  ) {
    final routine = chapter.routine;
    final title = LocalPt.chapter(chapter.index, chapter.completed);
    return Stack(
      children: [
        if (connected)
          const Positioned(
            left: 15,
            top: 28,
            bottom: 0,
            width: 2,
            child: ColoredBox(color: rule),
          ),
        if (chapter.index > 0)
          const Positioned(
            left: 15,
            top: 0,
            height: 16,
            width: 2,
            child: ColoredBox(color: rule),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: chapter.completed
                        ? green
                        : next
                        ? solar
                        : paper,
                    border: Border.all(
                      color: next ? rust : green,
                      width: next ? 2 : 1,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: chapter.completed
                      ? const Icon(Icons.check, color: paper, size: 20)
                      : Text(
                          '${chapter.index + 1}',
                          textScaler: TextScaler.noScaling,
                          style: const TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      excludeSemantics: true,
                      label: [
                        title,
                        ?routine,
                        if (!chapter.completed && chapter.rows.isNotEmpty)
                          LocalPt.availableChapter,
                        if (next && chapter.rows.length > 1)
                          LocalPt.chooseActivity,
                      ].join('. '),
                      child: Wrap(
                        spacing: 9,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (routine != null) Text(routine, style: serif(22)),
                          Text(
                            title,
                            style: const TextStyle(
                              color: green,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!historical && chapter.rows.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text(LocalPt.chapterGap),
                      ),
                    for (final (index, item) in chapter.rows.indexed) ...[
                      if (index > 0) line(),
                      activity(
                        item,
                        index,
                        chapter,
                        routine == null,
                        hasTarget,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget activity(
    Entry item,
    int index,
    JourneyChapter chapter,
    bool showRoutine,
    bool hasTarget,
  ) {
    final count = data.counts[item.id] ?? 0;
    return ActivityTile(
      key: ValueKey(item.id),
      item: item,
      index: index,
      focusNode: hasTarget && restore?.id == item.id ? target : null,
      journey: (
        title: widget.title?.call(item) ?? item.name,
        status: count > 0
            ? LocalPt.frequency(count)
            : chapter.completed
            ? LocalPt.anotherOption
            : null,
        repeated: count > 0,
        showRoutine: showRoutine,
      ),
      onTap: () {
        widget.reading.offset = Scrollable.maybeOf(context)?.position.pixels;
        widget.reading.returnTo = (name: item.journey, id: item.id);
        widget.open(item);
      },
    );
  }
}

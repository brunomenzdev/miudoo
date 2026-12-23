import 'package:material_ui/material_ui.dart';

import 'activity_scene.dart';
import 'assessment.dart';
import 'catalog.dart';
import 'billing_pt.dart';
import 'diary_print.dart';
import 'explore_art.dart';
import 'field.dart';
import 'history_window.dart';
import 'local_pt.dart';
import 'practice.dart';
import 'routine_scene.dart';
import 'weekly.dart';

class DiaryReading {
  static const batch = 24;
  int count = batch;
  final expanded = <String>{};
  String? returnTo;
  double? offset;
  HistorySpan span = HistorySpan.all;
  ExperienceKind kind = ExperienceKind.all;
  String? journey;
  bool filters = false;
}

class DiaryHeader extends StatelessWidget {
  const DiaryHeader({super.key, required this.empty, this.explore});
  final bool empty;
  final VoidCallback? explore;
  @override
  Widget build(BuildContext context) {
    final large = MediaQuery.textScalerOf(context).scale(16) > 21;
    Widget illustration(double width) => ExcludeSemantics(
      child: ClipRect(
        child: CustomPaint(
          size: Size(width, width * .68),
          painter: DiaryPrint(empty),
        ),
      ),
    );
    final intro = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        heading(LocalPt.history, large ? 28 : 36),
        if (!empty) ...[
          const SizedBox(height: 6),
          const Text(LocalPt.diaryIntro),
        ],
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (empty) ...[
          intro,
          space,
          Center(child: illustration(196)),
          space,
          heading(LocalPt.diaryStart, 24),
          gap,
          const Text(LocalPt.emptyHistory),
          if (explore != null) ...[gap, mainAction(LocalPt.explore, explore!)],
        ] else if (large)
          intro
        else
          Row(
            children: [
              Expanded(child: intro),
              const SizedBox(width: 8),
              illustration(104),
            ],
          ),
        gap,
      ],
    );
  }
}

class DiarySummary extends StatelessWidget {
  const DiarySummary(this.progress, {super.key, this.period, this.periodName});
  final ProgressSummary progress;
  final HistoryWindow? period;
  final String? periodName;
  @override
  Widget build(BuildContext context) {
    final g = progress.garden;
    final numbers = [
      period?.rows.length ?? g.practices,
      period?.distinct ?? g.distinct,
      period?.days ?? g.days,
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final stacked =
            box.maxWidth < MediaQuery.textScalerOf(context).scale(294) ||
            numbers.any((n) => n >= 10000);
        Widget metric(int index) {
          final n = numbers[index];
          final number = Text(
            '$n',
            style: serif(26).copyWith(fontWeight: FontWeight.bold),
          );
          final name = Text(
            LocalPt.metric(index, n),
            style: const TextStyle(fontSize: 15, height: 1.25),
          );
          return MergeSemantics(
            child: stacked
                ? Row(
                    children: [
                      if (n < 1000) number else Flexible(child: number),
                      const SizedBox(width: 10),
                      Expanded(flex: 3, child: name),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [number, name],
                  ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            line(),
            const SizedBox(height: 10),
            if (periodName != null) label(periodName!),
            if (stacked)
              for (int i = 0; i < 3; i++) metric(i)
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int i = 0; i < 3; i++)
                    Expanded(flex: i == 1 ? 12 : 10, child: metric(i)),
                ],
              ),
            disclosure(context, LocalPt.fullSummary, [
              if (period case final data?) ...[
                Text(
                  BillingPt.detail(
                    data.rows.length,
                    data.distinct,
                    data.repeats,
                    data.days,
                    data.weeks,
                    data.chapters,
                    data.journeys,
                    data.seeds,
                  ),
                ),
                if (data.awards.isNotEmpty)
                  Text(
                    BillingPt.awards(
                      data.awards.map(LocalPt.award).join(' · '),
                    ),
                  ),
              ] else ...[
                Text(LocalPt.total(g)),
                Text(LocalPt.totals(progress)),
              ],
              gap,
            ]),
            line(),
          ],
        );
      },
    );
  }
}

Widget disclosure(
  BuildContext context,
  String title,
  List<Widget> children, {
  bool open = false,
  ValueChanged<bool>? changed,
}) => ExpansionTile(
  tilePadding: EdgeInsets.zero,
  minTileHeight: 48,
  initiallyExpanded: open,
  onExpansionChanged: changed,
  shape: const Border(),
  collapsedShape: const Border(),
  expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
  expansionAnimationStyle: MediaQuery.disableAnimationsOf(context)
      ? AnimationStyle.noAnimation
      : const AnimationStyle(duration: Duration(milliseconds: 240)),
  title: Text(
    title,
    style: const TextStyle(
      color: green,
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
  ),
  children: children,
);

class DiaryTimeline extends StatefulWidget {
  const DiaryTimeline({
    super.key,
    required this.reading,
    required this.rows,
    required this.now,
    required this.row,
  });
  final DiaryReading reading;
  final List<Practice> rows;
  final DateTime now;
  final Widget Function(Practice) row;
  @override
  State<DiaryTimeline> createState() => _DiaryTimelineState();
}

class _DiaryTimelineState extends State<DiaryTimeline> {
  @override
  Widget build(BuildContext context) {
    final reading = widget.reading;
    final rows = widget.rows;
    final today = civilDay(widget.now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, event) in rows.take(reading.count).indexed) ...[
          if (i == 0 || event.day != rows[i - 1].day)
            Padding(
              padding: const EdgeInsets.only(top: 20, bottom: 4),
              child: Semantics(
                header: true,
                child: Row(
                  children: [
                    const Icon(Icons.bookmark, size: 18, color: rust),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        LocalPt.diaryDay(event.day, today),
                        semanticsLabel: LocalPt.diaryDate(event.day, today),
                        style: serif(21).copyWith(color: rust),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          KeyedSubtree(key: ValueKey(event.intent), child: widget.row(event)),
        ],
        if (rows.length > reading.count)
          control(
            LocalPt.older,
            () => setState(() => reading.count += DiaryReading.batch),
          ),
      ],
    );
  }
}

class DiaryEntry extends StatefulWidget {
  const DiaryEntry({
    super.key,
    required this.event,
    required this.first,
    required this.item,
    required this.reading,
    required this.assessment,
    required this.read,
    required this.assess,
    required this.correct,
    this.author,
    this.locked,
    this.readLabel,
    this.busy = false,
  });
  final Practice event;
  final bool first, busy;
  final Entry? item;
  final DiaryReading reading;
  final Assessment? assessment;
  final String? author, readLabel;
  final VoidCallback? read, assess;
  final ValueChanged<bool>? correct;
  final Widget Function()? locked;
  @override
  State<DiaryEntry> createState() => _DiaryEntryState();
}

class _DiaryEntryState extends State<DiaryEntry> {
  final focus = FocusNode();
  @override
  void initState() {
    super.initState();
    final reading = widget.reading;
    if (reading.returnTo == widget.event.intent) {
      reading.returnTo = null;
      final offset = reading.offset;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        focus.requestFocus();
        final position = Scrollable.of(context).position;
        if (offset != null) {
          position.jumpTo(offset.clamp(0.0, position.maxScrollExtent));
        }
        Scrollable.ensureVisible(
          focus.context!,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        );
        Scrollable.ensureVisible(
          focus.context!,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      });
    }
  }

  @override
  void dispose() {
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event, reading = widget.reading;
    final expanded = reading.expanded.contains(event.intent);
    final item = widget.item;
    final same = item != null && item.version == event.version;
    final name = LocalPt.activity(event, same ? item.name : null);
    final large = MediaQuery.textScalerOf(context).scale(16) > 21;
    final image = SizedBox(
      width: large ? 44 : 58,
      child: ExploreIllustration(
        same ? item.routineScene : RoutineScene.book,
        index: event.activity,
      ),
    );
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name, style: serif(20).copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 3),
        Text(event.journey, style: const TextStyle(fontSize: 15, color: ink)),
        Text(
          LocalPt.memory(event, widget.first, widget.assessment != null),
          style: const TextStyle(fontSize: 15, color: rust),
        ),
        if (widget.author case final who?)
          Text(
            LocalPt.recordedBy(who),
            style: const TextStyle(fontSize: 15, color: ink),
          ),
      ],
    );
    final arrow = Icon(
      expanded ? Icons.expand_less : Icons.expand_more,
      color: green,
    );
    final still = MediaQuery.disableAnimationsOf(context);
    Widget action(
      IconData icon,
      String title,
      VoidCallback callback, {
      bool danger = false,
    }) => TextButton.icon(
      onPressed: widget.busy ? null : callback,
      style: TextButton.styleFrom(
        alignment: Alignment.centerLeft,
        minimumSize: const Size(48, 48),
        foregroundColor: danger ? rust : green,
        animationDuration: still
            ? Duration.zero
            : const Duration(milliseconds: 140),
      ),
      icon: Icon(icon, size: 20),
      label: Text(title, style: const TextStyle(fontSize: 16)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Semantics(
            expanded: expanded,
            child: TextButton(
              focusNode: focus,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                animationDuration: still
                    ? Duration.zero
                    : const Duration(milliseconds: 140),
                textStyle: const TextStyle(
                  fontFamily: 'Roboto',
                  fontWeight: FontWeight.normal,
                  height: 1.35,
                ),
              ),
              onPressed: () => setState(() {
                if (expanded) {
                  reading.expanded.remove(event.intent);
                } else {
                  reading.expanded.add(event.intent);
                }
              }),
              child: large
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [image, arrow],
                        ),
                        info,
                      ],
                    )
                  : Row(
                      children: [
                        image,
                        const SizedBox(width: 12),
                        Expanded(child: info),
                        arrow,
                      ],
                    ),
            ),
          ),
        ),
        if (expanded)
          Reveal(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(LocalPt.memoryDetail(event)),
                if (widget.assessment case final answer?) ...[
                  gap,
                  Text(LocalPt.answer(answer)),
                ],
                if (widget.read case final read?)
                  action(
                    Icons.menu_book_outlined,
                    widget.readLabel ?? LocalPt.reviewActivity,
                    () {
                      reading.returnTo = event.intent;
                      reading.offset = Scrollable.of(context).position.pixels;
                      read();
                    },
                  )
                else if (widget.locked case final locked?)
                  locked()
                else ...[
                  gap,
                  label(LocalPt.diaryUnavailable),
                ],
                if (widget.assess case final assess?)
                  action(
                    Icons.chat_bubble_outline,
                    widget.assessment == null
                        ? LocalPt.evaluate
                        : LocalPt.editAssessment,
                    assess,
                  ),
                if (widget.correct case final correct?) ...[
                  line(),
                  action(
                    Icons.edit_calendar_outlined,
                    LocalPt.changeDate,
                    () => correct(false),
                  ),
                  action(
                    Icons.delete_outline,
                    LocalPt.remove,
                    () => correct(true),
                    danger: true,
                  ),
                ],
                gap,
              ],
            ),
          ),
      ],
    );
  }
}

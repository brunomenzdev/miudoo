import 'package:material_ui/material_ui.dart';

import 'billing_pt.dart';
import 'catalog.dart';
import 'diary.dart';
import 'family.dart';
import 'field.dart';
import 'history_window.dart';
import 'local_pt.dart';
import 'practice.dart';

class FamilyHistory extends StatefulWidget {
  const FamilyHistory({
    required this.child,
    required this.extra,
    required this.now,
    required this.row,
    required this.reading,
    this.explore,
    super.key,
  });
  final Json child;
  final bool extra;
  final DateTime now;
  final DiaryReading reading;
  final VoidCallback? explore;
  final Widget Function(Json, Practice, bool) row;
  @override
  State<FamilyHistory> createState() => _FamilyHistoryState();
}

class _FamilyHistoryState extends State<FamilyHistory> {
  @override
  Widget build(BuildContext context) {
    final history = SharedHistory(widget.child);
    if (history.events.isEmpty) {
      return DiaryHeader(empty: true, explore: widget.explore);
    }
    final r = widget.reading;
    final names = history.events.map((e) => e.journey).toSet().toList();
    final span = widget.extra ? r.span : HistorySpan.all;
    final kind = widget.extra ? r.kind : ExperienceKind.all;
    final selected = widget.extra && names.contains(r.journey)
        ? r.journey
        : null;
    final data = HistoryWindow(history.events, history.plan, widget.now, span);
    final shown = data.filter(kind, selected).toList();
    final original = {
      for (final e in widget.child.list('events')) e['intent']: e,
    };
    final active = [
      if (span != HistorySpan.all) BillingPt.periods[span.index],
      if (kind != ExperienceKind.all) BillingPt.kinds[kind.index],
      ?selected,
    ];
    void select(VoidCallback change) => setState(() {
      change();
      r.count = DiaryReading.batch;
    });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DiaryHeader(empty: false),
        DiarySummary(
          history.progress,
          period: widget.extra ? data : null,
          periodName: widget.extra ? BillingPt.periods[span.index] : null,
        ),
        if (widget.extra) ...[
          disclosure(
            context,
            [BillingPt.filter, ...active].join(' · '),
            [
              label(BillingPt.summary),
              gap,
              choices(
                BillingPt.periods,
                span.index,
                (i) => select(() => r.span = HistorySpan.values[i]),
              ),
              gap,
              choices(
                BillingPt.kinds,
                kind.index,
                (i) => select(() => r.kind = ExperienceKind.values[i]),
              ),
              gap,
              choices(
                [BillingPt.journeys, ...names],
                selected == null ? 0 : names.indexOf(selected) + 1,
                (i) => select(() => r.journey = i == 0 ? null : names[i - 1]),
              ),
              gap,
            ],
            open: r.filters,
            changed: (value) => r.filters = value,
          ),
          if (shown.isEmpty) live(BillingPt.empty),
          if (active.isNotEmpty)
            control(
              LocalPt.clearFilters,
              () => select(() {
                r.span = HistorySpan.all;
                r.kind = ExperienceKind.all;
                r.journey = null;
              }),
            ),
        ],
        DiaryTimeline(
          reading: r,
          now: widget.now,
          rows: shown,
          row: (event) => widget.row(
            original[event.intent]!,
            event,
            data.first.contains(event.intent),
          ),
        ),
      ],
    );
  }
}

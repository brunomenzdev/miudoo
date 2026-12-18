import 'package:material_ui/material_ui.dart';

import 'billing_pt.dart';
import 'catalog.dart';
import 'family.dart';
import 'field.dart';
import 'history_window.dart';
import 'local_pt.dart';

class FamilyHistory extends StatefulWidget {
  const FamilyHistory({
    required this.child,
    required this.extra,
    required this.now,
    required this.row,
    super.key,
  });
  final Json child;
  final bool extra;
  final DateTime now;
  final Widget Function(Json, bool) row;
  @override
  State<FamilyHistory> createState() => _FamilyHistoryState();
}

class _FamilyHistoryState extends State<FamilyHistory> {
  HistorySpan span = HistorySpan.all;
  ExperienceKind kind = ExperienceKind.all;
  String? journey;
  @override
  Widget build(BuildContext context) {
    final history = SharedHistory(widget.child);
    final data = HistoryWindow(
      history.events,
      history.plan,
      widget.now,
      widget.extra ? span : HistorySpan.all,
    );
    final names = history.events.map((e) => e.journey).toSet().toList();
    final selected = widget.extra && names.contains(journey) ? journey : null;
    final shown = data.filter(
      widget.extra ? kind : ExperienceKind.all,
      selected,
    );
    final original = {
      for (final e in widget.child.list('events')) e['intent']: e,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.extra) ...[
          gap,
          heading(BillingPt.summary, 22),
          gap,
          choices(
            BillingPt.periods,
            span.index,
            (i) => setState(() => span = HistorySpan.values[i]),
          ),
          gap,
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
            Text(BillingPt.awards(data.awards.map(LocalPt.award).join(' · '))),
          gap,
          heading(BillingPt.filter, 22),
          gap,
          choices(
            BillingPt.kinds,
            kind.index,
            (i) => setState(() => kind = ExperienceKind.values[i]),
          ),
          gap,
          choices(
            [BillingPt.journeys, ...names],
            selected == null ? 0 : names.indexOf(selected) + 1,
            (i) => setState(() => journey = i == 0 ? null : names[i - 1]),
          ),
          gap,
        ] else if (data.rows.isNotEmpty) ...[
          gap,
          Text(LocalPt.total(history.progress.garden)),
          Text(LocalPt.totals(history.progress)),
        ],
        if (shown.isEmpty) const Text(BillingPt.empty),
        for (final item in shown)
          widget.row(original[item.intent]!, data.first.contains(item.intent)),
      ],
    );
  }
}

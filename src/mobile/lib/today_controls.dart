import 'package:material_ui/material_ui.dart';

import 'catalog.dart';
import 'daily.dart';
import 'field.dart';
import 'local_pt.dart';
import 'preferences.dart';
import 'suggestion.dart';

class TodayControls extends StatefulWidget {
  const TodayControls({
    super.key,
    required this.choice,
    required this.rows,
    required this.access,
    this.homeWithoutMaterials = false,
    this.includeSwap = true,
    required this.change,
    required this.pause,
    required this.direct,
  });
  final Suggestion choice;
  final List<Entry> rows;
  final Daily access;
  final bool homeWithoutMaterials, includeSwap;
  final void Function(Daily) change;
  final VoidCallback pause, direct;
  @override
  State<TodayControls> createState() => _TodayControlsState();
}

class _TodayControlsState extends State<TodayControls> {
  bool expanded = false, explain = false;
  @override
  Widget build(BuildContext context) {
    final choice = widget.choice;
    final item = choice.entry;
    final access = widget.access;
    final moment = access.moment;
    final without =
        moment.noMaterials ||
        widget.homeWithoutMaterials && !moment.hasMaterials;
    void adjust(Moment m) => widget.change(access.adjust(m));
    Widget action(
      IconData icon,
      String text,
      VoidCallback onTap, {
      bool? expanded,
    }) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: green),
      title: Text(text),
      trailing: expanded == null
          ? null
          : Icon(expanded ? Icons.expand_less : Icons.expand_more),
      onTap: onTap,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (item != null) ...[
          action(
            Icons.info_outline,
            LocalPt.whyNow,
            () => setState(() {
              explain = !explain;
            }),
            expanded: explain,
          ),
          if (explain) ...[gap, Text(LocalPt.match(item, moment)), gap],
          if (widget.includeSwap)
            control(LocalPt.swap, () => adjust(moment.dismiss(item.id))),
          action(
            Icons.check_circle_outline,
            LocalPt.directRecord,
            widget.direct,
          ),
        ],
        if (access.undo != null)
          action(
            Icons.undo,
            LocalPt.previous,
            () => widget.change(access.restore()),
          ),
        if (item != null)
          action(
            Icons.tune,
            LocalPt.adjust,
            () => setState(() {
              expanded = !expanded;
            }),
            expanded: expanded,
          ),
        if (expanded || item == null) ...[
          gap,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final limit in [1, ...Preferences.limits])
                control(
                  limit == 1 ? LocalPt.justMinute : LocalPt.limit(limit),
                  () => adjust(moment.adjust(minutes: limit, deferred: false)),
                  selected: moment.minutes == limit,
                ),
            ],
          ),
          gap,
          label(LocalPt.routine),
          gap,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final routine in {'', ...widget.rows.map((e) => e.routine)})
                control(
                  routine.isEmpty ? LocalPt.allRoutines : routine,
                  () =>
                      adjust(moment.adjust(routine: routine, deferred: false)),
                  selected: moment.routine == routine,
                ),
            ],
          ),
          gap,
          control(
            LocalPt.noMaterial,
            () => adjust(moment.adjust(noMaterials: !without)),
            selected: without,
          ),
          control(
            LocalPt.notReady,
            () => adjust(moment.adjust(ready: !moment.ready)),
            selected: !moment.ready,
          ),
          if (item != null) ...[
            action(
              Icons.filter_vintage_outlined,
              LocalPt.simpler,
              () => adjust(moment.adjust(simpler: true)),
            ),
            action(
              Icons.shuffle,
              LocalPt.variety,
              () => adjust(moment.dismiss(item.id).adjust(variety: true)),
            ),
            action(Icons.pause_circle_outline, LocalPt.pause, widget.pause),
          ],
          action(
            Icons.restart_alt,
            LocalPt.resetNow,
            () => adjust(const Moment()),
          ),
        ],
        if (!moment.deferred)
          action(
            Icons.schedule,
            LocalPt.deferred,
            () => adjust(moment.adjust(deferred: true)),
          ),
      ],
    );
  }
}

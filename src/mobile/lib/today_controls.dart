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
    required this.change,
    required this.pause,
    required this.direct,
  });
  final Suggestion choice;
  final List<Entry> rows;
  final Daily access;
  final bool homeWithoutMaterials;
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (item != null) ...[
          control(
            LocalPt.whyNow,
            () => setState(() {
              explain = !explain;
            }),
            selected: explain,
          ),
          if (explain) ...[gap, Text(LocalPt.match(item, moment)), gap],
          control(LocalPt.swap, () => adjust(moment.dismiss(item.id))),
          control(LocalPt.directRecord, widget.direct),
        ],
        if (access.undo != null)
          control(LocalPt.previous, () => widget.change(access.restore())),
        if (item != null)
          control(
            LocalPt.adjust,
            () => setState(() {
              expanded = !expanded;
            }),
            selected: expanded,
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
            control(
              LocalPt.simpler,
              () => adjust(moment.adjust(simpler: true)),
            ),
            control(
              LocalPt.variety,
              () => adjust(moment.dismiss(item.id).adjust(variety: true)),
            ),
            control(LocalPt.pause, widget.pause),
          ],
          control(LocalPt.resetNow, () => adjust(const Moment())),
        ],
        if (!moment.deferred)
          control(
            LocalPt.deferred,
            () => adjust(moment.adjust(deferred: true)),
          ),
      ],
    );
  }
}

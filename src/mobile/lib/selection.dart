import 'package:flutter/widgets.dart';

import 'catalog.dart';
import 'journey.dart';
import 'notebook.dart';
import 'pt.dart';

class Entry extends StatelessWidget {
  const Entry(this.start, {super.key});
  final ValueChanged<String> start;
  @override
  Widget build(BuildContext context) => PageSheet(
    scene: true,
    children: [
      gap,
      const Text(Pt.welcome, style: headline),
      gap,
      const Text(Pt.draft),
      gap,
      const Text(Pt.local),
      gap,
      const Text(Pt.choose, style: section),
      gap,
      for (final phase in Pt.phases.entries)
        Control(phase.key, () => start(phase.key), details: Text(phase.value)),
      gap,
      const Text(Pt.history, style: callout),
    ],
  );
}

class Selection extends StatelessWidget {
  const Selection(
    this.journey, {
    required this.open,
    required this.adjust,
    required this.reload,
    this.controller,
    this.source,
    this.options = catalog,
    this.footer = const [],
    super.key,
  });
  final Journey journey;
  final ScrollController? controller;
  final FocusNode Function(String)? source;
  final ValueChanged<Activity> open;
  final VoidCallback adjust, reload;
  final List<Activity> options;
  final List<Widget> footer;
  @override
  Widget build(BuildContext context) {
    final pick = journey.suggest(options);
    final entries = options.where((a) => a.phase == journey.phase);
    final time = Control(
      Pt.available(journey.minutes),
      adjust,
      semanticLabel: '${Pt.edit}, ${Pt.available(journey.minutes)}',
    );
    return PageSheet(
      controller: controller,
      phase: journey.phase,
      scene: pick != null,
      children: [
        if (pick != null) ...[
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              const Text(Pt.suggested, style: callout),
              time,
            ],
          ),
          Semantics(header: true, child: Text(pick.title, style: headline)),
          const SizedBox(height: 8),
          Metadata(pick.minutes, '${pick.routine}  ·  ${Pt.materials}'),
          if (journey.count(pick.id) > 0)
            Text(Pt.count(journey.count(pick.id))),
          gap,
          Text(pick.care),
          gap,
          Control(
            Pt.open,
            () => open(pick),
            node: source?.call(pick.id),
            primary: true,
            semanticLabel: '${Pt.open}, ${pick.title}',
          ),
          const SizedBox(height: 24),
        ] else ...[
          const Text(Pt.today, style: headline),
          gap,
          if (entries.isEmpty) ...[
            const Notice(Pt.empty),
            Control(Pt.retry, reload),
          ] else ...[
            const Notice(Pt.noMatch),
            gap,
            Control(Pt.edit, adjust, primary: true),
            Text(Pt.available(journey.minutes), style: contextStyle),
            ...footer.take(1),
            gap,
          ],
        ],
        if (entries.any((a) => a != pick)) ...[
          const Text(Pt.others, style: section),
          gap,
          for (final a in entries.where((a) => a != pick))
            Control(
              a.title,
              () => open(a),
              node: source?.call(a.id),
              details: Metadata(
                a.minutes,
                '${a.routine}${journey.count(a.id) > 0 ? '  ·  ${Pt.count(journey.count(a.id))}' : ''}',
              ),
              semanticLabel:
                  '${a.title}, ${Pt.duration(a.minutes)}, ${a.routine}, ${Pt.count(journey.count(a.id))}',
            ),
          const SizedBox(height: 1, child: ColoredBox(color: action)),
        ],
        if (pick != null || entries.isEmpty) ...footer else ...footer.skip(1),
      ],
    );
  }
}

class Availability extends StatefulWidget {
  const Availability(this.current, this.apply, {super.key});
  final Journey current;
  final ValueChanged<Journey> apply;
  @override
  State<Availability> createState() => _AvailabilityState();
}

class _AvailabilityState extends State<Availability> {
  late int minutes = widget.current.minutes;
  late final routines = {...widget.current.routines};
  @override
  Widget build(BuildContext context) => PageSheet(
    phase: widget.current.phase,
    children: [
      const Text(Pt.time, style: section),
      gap,
      Wrap(
        spacing: 16,
        children: [
          for (int i = 1; i <= 5; i++)
            Control(
              Pt.duration(i),
              () => setState(() => minutes = i),
              selected: i == minutes,
            ),
        ],
      ),
      gap,
      const Text(Pt.routines, style: section),
      gap,
      for (final routine
          in catalog
              .where((a) => a.phase == widget.current.phase)
              .map((a) => a.routine)
              .toSet())
        Control(
          routine,
          () => setState(() {
            if (!routines.remove(routine)) routines.add(routine);
          }),
          selected: routines.contains(routine),
          checkbox: true,
        ),
      gap,
      Control(
        Pt.apply,
        () => widget.apply(
          widget.current.plan(
            minutes: minutes,
            routines: routines,
            choice: widget.current.choice,
            origin: widget.current.origin,
          ),
        ),
        primary: true,
      ),
      Control(Pt.back, () => Navigator.pop(context)),
    ],
  );
}

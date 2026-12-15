import 'dart:async';

import 'package:flutter/widgets.dart';

import 'catalog.dart';
import 'journey.dart';
import 'notebook.dart';
import 'platform.dart';
import 'pt.dart';
import 'reading.dart';
import 'selection.dart';

void main() => runApp(const Notebook(Guide()));

class Guide extends StatefulWidget {
  const Guide({this.store = const DeviceStore(), this.loadCatalog, super.key});
  final List<Activity> Function()? loadCatalog;
  final DeviceStore store;
  @override
  State<Guide> createState() => _GuideState();
}

class _GuideState extends State<Guide> {
  late final journal = Journal(widget.store);
  late List<Activity> options = widget.loadCatalog?.call() ?? catalog;
  bool waiting = true, failed = false;
  @override
  void initState() {
    super.initState();
    unawaited(run(journal.load));
  }

  Future<void> run(Future<void> Function() operation) async {
    if (journal.busy) return;
    setState(() {
      waiting = true;
      failed = false;
    });
    try {
      await operation();
    } catch (_) {
      failed = true;
    }
    if (mounted) setState(() => waiting = false);
  }

  void save(Journey next) => unawaited(run(() => journal.save(next)));
  void push(Widget page) {
    unawaited(
      Navigator.push<void>(
        context,
        PageRouteBuilder<void>(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (_, _, _) => page,
        ),
      ),
    );
  }

  void open(Activity item) {
    final current = journal.value!;
    push(
      PageSheet(
        phase: item.phase,
        children: [
          Control(Pt.back, () => Navigator.pop(context)),
          if (item.complete)
            Reading(
              item,
              practiceLabel: Pt.count(current.count(item.id)),
              store: widget.store,
              reason: Pt.reason(
                item.goal,
                item.routine,
                current.minutes,
                item.minutes <= current.minutes,
                current.routines.contains(item.routine),
              ),
            )
          else
            const Notice(Pt.unavailable, error: true),
          gap,
          Control(Pt.back, () => Navigator.pop(context)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = journal.value;
    if (failed)
      return PageSheet(
        children: [
          Notice(journal.conflict ? Pt.conflict : Pt.failure, error: true),
          Control(
            journal.conflict ? Pt.reload : Pt.retry,
            () => run(journal.uncertain ? journal.retry : journal.load),
          ),
        ],
      );
    if (waiting)
      return PageSheet(
        children: [Notice(current == null ? Pt.loading : Pt.saving)],
      );
    if (current == null)
      return Entry((phase) {
        final now = DateTime.now();
        save(
          Journey.start(
            phase,
            historyDay: DateTime(now.year, now.month, now.day - 2),
          ),
        );
      });
    return Selection(
      current,
      open: open,
      options: options,
      reload: () =>
          setState(() => options = widget.loadCatalog?.call() ?? catalog),
      adjust: () => push(
        Availability(current, (next) {
          Navigator.pop(context);
          save(next);
        }),
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/widgets.dart';

import 'catalog.dart';
import 'journey.dart';
import 'notebook.dart';
import 'platform.dart';
import 'pt.dart';
import 'reading.dart';
import 'reading_pt.dart';
import 'selection.dart';

void main() => runApp(const Notebook(Guide()));

class Guide extends StatefulWidget {
  const Guide({this.store = const DeviceStore(), this.loadCatalog, super.key});
  final List<Activity> Function()? loadCatalog;
  final DeviceStore store;
  @override
  State<Guide> createState() => _GuideState();
}

enum _Page {
  today,
  visit,
  read,
  resume,
  deferred,
  pick,
  confirm,
  summary,
  success,
}

class _GuideState extends State<Guide> with WidgetsBindingObserver {
  late final journal = Journal(widget.store);
  late List<Activity> options = widget.loadCatalog?.call() ?? catalog;
  _Page page = _Page.today, returnTo = _Page.today;
  bool waiting = true, failed = false, recording = false;
  void Function()? committed;
  Activity? target;
  DateTime? day;
  final todayScroll = ScrollController(keepScrollOffset: false);
  double offset = 0;
  final sources = <String, FocusNode>{};
  String? focusId;
  FocusNode source(String id) =>
      sources.putIfAbsent(id, () => FocusNode(debugLabel: id));

  Journey get current => journal.value!;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    todayScroll.dispose();
    for (final node in sources.values) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused &&
        page == _Page.read &&
        !waiting &&
        !failed) {
      setState(() => page = _Page.resume);
    }
  }

  void load() {
    committed = () {
      page = journal.value?.choice == null ? _Page.today : _Page.resume;
    };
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
    if (!mounted) return;
    setState(() {
      waiting = false;
      if (!failed) {
        committed?.call();
        committed = null;
        recording = false;
      }
    });
  }

  void save(Journey next, _Page after) {
    if (waiting || journal.busy) return;
    committed = () {
      page = after;
      if (after == _Page.today) restorePosition();
    };
    unawaited(run(() => journal.save(next)));
  }

  void go(_Page next) {
    if (waiting || failed) return;
    if (page == _Page.today && todayScroll.hasClients)
      offset = todayScroll.offset;
    setState(() => page = next);
    if (next == _Page.today) restorePosition();
  }

  void restorePosition() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !todayScroll.hasClients) return;
      final node = sources[focusId];
      if (node?.context != null) node!.requestFocus();
      todayScroll.jumpTo(offset.clamp(0, todayScroll.position.maxScrollExtent));
    });
  }

  void adjust() {
    offset = 0;
    focusId = null;
    final plan = current;
    unawaited(
      Navigator.push<void>(
        context,
        PageRouteBuilder<void>(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (_, _, _) => Availability(plan, (next) {
            Navigator.pop(context);
            save(next, _Page.today);
          }),
        ),
      ),
    );
  }

  Journey plan([String? choice, String? origin]) => current.plan(
    minutes: current.minutes,
    routines: current.routines,
    choice: choice,
    origin: origin,
  );
  void open(Activity a) {
    if (todayScroll.hasClients) {
      offset = todayScroll.offset;
      focusId = a.id;
    }
    final last = current.choice;
    final origin =
        last != null && last != a.id && activity(last).phase == current.phase
        ? last
        : current.origin;
    save(plan(a.id, origin == a.id ? null : origin), _Page.read);
  }

  void leaveVisit() {
    if (current.choice != null &&
        activity(current.choice!).phase != current.phase) {
      save(plan(current.origin), _Page.today);
    } else {
      go(_Page.today);
    }
  }

  void defer() {
    offset = 0;
    focusId = null;
    save(plan(), _Page.deferred);
  }

  void confirm(Activity a) {
    target = a;
    day = dateOnly(DateTime.now());
    returnTo = page;
    go(_Page.confirm);
  }

  void submit() {
    if (waiting || recording || page != _Page.confirm) return;
    final event = (
      id: current.practices.length + 1,
      activity: target!.id,
      day: day!,
    );
    offset = 0;
    focusId = null;
    recording = true;
    save(current.confirm(event), _Page.success);
  }

  void back() {
    switch (page) {
      case _Page.confirm:
        go(returnTo);
      case _Page.visit:
        leaveVisit();
      case _Page.read:
        if (activity(current.choice!).phase != current.phase) {
          go(_Page.visit);
        } else {
          save(plan(current.origin), _Page.today);
        }
      default:
        go(_Page.today);
    }
  }

  String? warning(Activity a) {
    if (a.phase != current.phase)
      return a.phase == 'Trama'
          ? Pt.noInterest
          : Pt.unavailableRoutine(a.routine);
    final reasons = [
      if (!current.routines.contains(a.routine))
        switch (a.routine) {
          'Ao acordar' => Pt.noWake,
          'Despedida' => Pt.noFarewell,
          _ => Pt.unavailableRoutine(a.routine),
        },
      if (a.minutes > current.minutes) Pt.tooLong(current.minutes),
    ];
    return reasons.isEmpty ? null : reasons.join(' ');
  }

  String returnLabel(Activity a) =>
      warning(a) == null ? Pt.resume(a.title) : Pt.consult(a.title);

  List<Widget> get footer => [
    Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 12,
      children: [
        Control(Pt.explore, () {
          focusId = 'visit';
          go(_Page.visit);
        }, node: source('visit')),
        Control(Pt.defer, defer),
      ],
    ),
    if (current.choice != null) ...[
      const SizedBox(height: 1, child: ColoredBox(color: rule)),
      gap,
      Control(returnLabel(activity(current.choice!)), () => go(_Page.read)),
    ],
    Control(Pt.record, () => go(_Page.pick)),
    Control(Pt.summary, () => go(_Page.summary)),
    if (current.choice != null) Control(Pt.cancel, defer),
  ];
  Widget directory(bool visit) {
    final phase = visit
        ? (current.phase == 'Brisa' ? 'Trama' : 'Brisa')
        : current.phase;
    return PageSheet(
      phase: phase,
      children: [
        Control(visit ? Pt.home : Pt.back, back),
        Text(visit ? Pt.visit : Pt.record, style: section),
        gap,
        for (final a in options.where((a) => a.phase == phase))
          Control(
            a.title,
            () => visit ? open(a) : confirm(a),
            details: Metadata(
              a.minutes,
              '${a.routine} · ${Pt.count(current.count(a.id))}',
            ),
          ),
        Control(Pt.defer, defer),
      ],
    );
  }

  Widget reading(Activity a) {
    final issue = warning(a);
    final previous = current.origin;
    final reason = Pt.reason(
      a.goal,
      a.routine,
      current.minutes,
      a.minutes <= current.minutes,
      current.routines.contains(a.routine),
    );
    return PageSheet(
      phase: a.phase,
      children: [
        Control(Pt.back, back),
        if (issue != null) ...[
          const Text(Pt.review, style: contextStyle),
          Notice(issue, error: true),
          gap,
        ],
        if (a.complete)
          Reading(
            a,
            practiceLabel: Pt.count(current.count(a.id)),
            store: widget.store,
            reason:
                issue ??
                '$reason${current.practices.firstOrNull?.activity == a.id ? ' · ${Pt.rated}' : ''}',
          )
        else
          const Notice(Pt.unavailable, error: true),
        if (issue == null && a.complete)
          Control(Pt.record, () => confirm(a), primary: true),
        if (a.phase == current.phase)
          Control(Pt.change, adjust)
        else
          Control(Pt.home, leaveVisit),
        if (previous != null && a.phase == current.phase)
          Control(Pt.previous, () => open(activity(previous))),
        Control(Pt.defer, defer),
        Control(Pt.back, back),
      ],
    );
  }

  Widget confirmation() {
    final now = DateTime.now();
    final today = dateOnly(now),
        yesterday = DateTime(now.year, now.month, now.day - 1);
    return PageSheet(
      phase: current.phase,
      children: [
        Control(Pt.back, back),
        const Text(Pt.record, style: callout),
        gap,
        Text(target!.title, style: headline),
        gap,
        Wrap(
          spacing: 20,
          children: [
            for (final date in [today, yesterday])
              Control(
                date == today ? Pt.today : Pt.yesterday,
                () => setState(() => day = date),
                selected: day == date,
              ),
          ],
        ),
        gap,
        Text(Pt.confirmTitle(target!.title, Pt.day(day!)), style: contextStyle),
        gap,
        const Text(Pt.question, style: section),
        gap,
        const Text(Pt.explanation),
        gap,
        Control(
          Pt.yes,
          day == today || day == yesterday ? submit : null,
          primary: true,
        ),
        Control(Pt.defer, defer),
      ],
    );
  }

  Widget summary(bool success) {
    final chapters = current.chapters;
    final groups = options
        .where((a) => a.phase == current.phase)
        .map((a) => a.routine)
        .toSet();
    return PageSheet(
      phase: current.phase,
      children: [
        if (success) ...[const Text(Pt.success, style: callout), gap],
        Focus(
          autofocus: true,
          child: Semantics(
            header: true,
            liveRegion: success,
            child: Text(Pt.phases[current.phase]!, style: headline),
          ),
        ),
        gap,
        Text(
          Pt.progress(
            current.experienced.length,
            current.repeats,
            chapters.length,
          ),
          style: contextStyle,
        ),
        gap,
        if (chapters.length == 2) const Text(Pt.completed, style: section),
        for (final group in groups) ...[
          gap,
          Text(chapters.contains(group) ? Pt.done : Pt.missing, style: callout),
          Text(group, style: section),
          for (final a in options.where(
            (a) => a.routine == group && a.phase == current.phase,
          ))
            Control(
              a.title,
              () => open(a),
              details: Metadata(a.minutes, Pt.count(current.count(a.id))),
            ),
        ],
        gap,
        Control(Pt.today, () => go(_Page.today), primary: true),
        if (current.experienced.isNotEmpty)
          Control(Pt.repeat, () => confirm(current.experienced.last)),
        Control(Pt.explore, () => go(_Page.visit)),
      ],
    );
  }

  Widget content() {
    switch (page) {
      case _Page.today:
        return Selection(
          current,
          controller: todayScroll,
          source: source,
          open: open,
          options: options,
          footer: footer,
          reload: () =>
              setState(() => options = widget.loadCatalog?.call() ?? catalog),
          adjust: adjust,
        );
      case _Page.visit:
        return directory(true);
      case _Page.pick:
        return directory(false);
      case _Page.read:
        return reading(activity(current.choice!));
      case _Page.confirm:
        return confirmation();
      case _Page.success:
      case _Page.summary:
        return summary(page == _Page.success);
      case _Page.deferred:
        return PageSheet(
          phase: current.phase,
          children: [
            const Text(Pt.deferred, style: section),
            gap,
            Control(Pt.again, () => go(_Page.today), primary: true),
            Control(Pt.summary, () => go(_Page.summary)),
          ],
        );
      case _Page.resume:
        final a = activity(current.choice!);
        return PageSheet(
          phase: a.phase,
          children: [
            const Text(ReadingPt.draft, style: callout),
            gap,
            const Text(Pt.resumeTitle, style: section),
            gap,
            Text(a.title, style: headline),
            gap,
            if (warning(a) case final String issue) ...[
              Notice(issue, error: true),
              gap,
            ],
            if (a.complete) ...[
              Text(a.instruction),
              gap,
              Text(a.care),
            ] else
              const Notice(Pt.unavailable, error: true),
            gap,
            const Text(Pt.unknown),
            gap,
            Control(returnLabel(a), () => go(_Page.read), primary: true),
            Control(Pt.other, () => go(_Page.today)),
            Control(Pt.cancel, defer),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (failed)
      return PageSheet(
        children: [
          Notice(journal.conflict ? Pt.conflict : Pt.failure, error: true),
          Control(journal.conflict ? Pt.reload : Pt.retry, () {
            if (journal.uncertain) {
              unawaited(run(journal.retry));
            } else {
              load();
            }
          }),
        ],
      );
    if (waiting)
      return PageSheet(
        children: [
          Notice(
            recording
                ? Pt.pending
                : journal.value == null
                ? Pt.loading
                : Pt.saving,
          ),
        ],
      );
    if (journal.value == null)
      return Entry((phase) {
        final now = DateTime.now();
        save(
          Journey.start(
            phase,
            historyDay: DateTime(now.year, now.month, now.day - 2),
          ),
          _Page.today,
        );
      });
    return PopScope(
      canPop: page == _Page.today,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) back();
      },
      child: KeyedSubtree(key: ValueKey(page), child: content()),
    );
  }
}
